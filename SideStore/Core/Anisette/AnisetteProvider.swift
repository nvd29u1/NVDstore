//
//  AnisetteProvider.swift
//  SideStore
//
//  Created by Magesh K on 8/9/26.
//  Copyright © 2026 SideStore. All rights reserved.
//

import Foundation
import SideSign

enum AnisetteProvider {
    static func fetch(handler: AnisetteServerHandler? = nil) async throws -> ALTAnisetteData {
        if UserDefaults.standard.useOnDeviceAnisette {
            debugLog("[AnisetteProvider] Fetching anisette via On-Device Anisette (ODA)...")
            do {
                return try await OnDeviceAnisetteManager.shared.fetchAnisetteData()
            } catch {
                // NVD 1.2 build 2 (port lekhanh9): ODA that bai thi
                // fallback sang may chu remote thay vi nem thang. Di
                // dung duong remote san co (fetchRemote ->
                // fetchAnisetteDataWithFailover cua SideSign), khong
                // tao vong failover thu hai. Ngoai tru loi ADI local
                // (-45063 "Pending ADI session"): phien ADI ket chi
                // het sau khi khoi dong lai may — nem nguyen de
                // getAnisetteData() (build 6) xu ly rieng, tranh thu
                // lai ODA vo ich va tranh xoa adi.pb o duong nay.
                // odaAlreadyAttempted: true de fetchRemote khong
                // quay lai ODA nua trong cung lan goi.
                if SignInOperation.AnisetteProvisioningError.isLocalADIError(error) {
                    throw error
                }
                debugLog("[AnisetteProvider] On-Device Anisette failed (\(error.localizedDescription)). Falling back to remote server...")
                return try await fetchRemote(handler: handler, odaAlreadyAttempted: true)
            }
        } else {
            debugLog("[AnisetteProvider] Fetching anisette via remote server...")
            return try await fetchRemote(handler: handler)
        }
    }

    // NOTE (NVD 1.1 build 4, P2): fetchRemote cố ý để internal (không private)
    // để SignInOperation fallback sang máy chủ remote đúng 1 lần khi ODA gặp
    // lỗi 401 cấp chứng chỉ máy. Không đổi server hay mặc định nào ở đây.
    //
    // NVD 1.2 build 1 (port y tuong SuperStore, giu nguyen cuoc goi SideSign
    // fetchAnisetteDataWithFailover — KHONG copy vong lap app-layer cua
    // SuperStore de khoi failover kep):
    // - Luot 2: chi khi loi thuoc dang may chu chet (.serverUnavailable /
    //   .endpointUnavailable), lam moi danh sach (syncOnFailureIfNeeded,
    //   gioi han 15 phut san co) roi quet lai dung 1 lan. Khong chay sau
    //   401 hay loi ADI local.
    // - Fallback remote -> ODA: chi khi ODA chua duoc thu trong lan goi
    //   nay, ODA san sang, va loi thuoc dang may chu chet.
    // - Loi cuoi: doi loi may chu chet thanh OperationError tieng Viet
    //   "da thu het may chu"; loi khac (401, ADI local...) nem nguyen dang
    //   de getAnisetteData xu ly theo build 4/6.
    // - Ngan sach: moi lan goi fetchRemote toi da 2 luot quet; vong thu lai
    //   dang nhap (SignInOperation.signIn) chi lay tu may chu thanh cong
    //   gan nhat qua fetchFromServer, khong quet lai ca danh sach — tong
    //   cong toi da 2 luot quet moi lan dang nhap.
    static func fetchRemote(handler: AnisetteServerHandler? = nil, odaAlreadyAttempted: Bool = false) async throws -> ALTAnisetteData {
        try Task.checkCancellation()

        let serverUrlStrings = await AnisetteServersManager.shared.getActiveServerURLs()
        let servers = serverUrlStrings.compactMap { URL(string: $0) }
        guard !servers.isEmpty else {
            throw AnisetteError.noServersConfigured
        }

        let lastServer = UserDefaults.standard.menuAnisetteURL
        let startIndex = servers.firstIndex(where: { $0.absoluteString == lastServer }) ?? 0

        let provider = SideSign.AnisetteDataManager.shared
        let existingBlob = AnisetteConfigManager.shared.anisetteAdiBlob.flatMap { Data(base64Encoded: $0) }
        let identifier = await AnisetteConfigManager.shared.resolveDeviceIdentifier()
        let headers = await AnisetteConfigManager.shared.makeRequestHeaders()

        // Dem so may chu that bai de hien trang thai "dang thu may chu
        // khac" tu may chu thu 2 tro di (onError cua SideSign duoc goi
        // moi lan mot may chu that bai).
        final class FailedServerCounter: @unchecked Sendable {
            private var count = 0
            private let lock = NSLock()
            func increment() -> Int {
                lock.lock()
                defer { lock.unlock() }
                count += 1
                return count
            }
        }
        let failedCounter = FailedServerCounter()

        let onError: (@Sendable (Error) async throws -> Bool) = { error in
            if failedCounter.increment() > 1 {
                await handler?.anisetteStatus("Máy chủ Anisette không phản hồi. Đang thử máy chủ khác…")
            }
            if let anisetteError = error as? SideSign.AnisetteError,
               case .outdatedV1Server(let serverURL, _) = anisetteError {
                if UserDefaults.standard.defaultServerURL == serverURL.absoluteString {
                    return true
                }
                if let handler = handler {
                    let shouldContinue = try await handler.warnOutdatedAnisetteServer()
                    if shouldContinue {
                        UserDefaults.standard.defaultServerURL = serverURL.absoluteString
                    }
                    return shouldContinue
                }
            }
            return false
        }
        let onSuccess: (@Sendable (URL) -> Void) = { successfulServer in
            UserDefaults.standard.menuAnisetteURL = successfulServer.absoluteString
            debugLog("[AnisetteProvider] Successfully fetched Anisette data from \(successfulServer.absoluteString)")
        }

        // Luot 1: quet toan bo danh sach (failover san co cua SideSign).
        var lastError: Error?
        var passesRun = 0
        var attempted = 0
        let firstPassServers = UserDefaults.standard.disableAnisetteRotation ? [servers[startIndex]] : servers
        do {
            let (anisetteData, newAdiBlob) = try await provider.fetchAnisetteDataWithFailover(
                servers: firstPassServers,
                startIndex: startIndex,
                identifier: identifier,
                existingAdiBlob: existingBlob,
                headers: headers,
                onError: onError,
                onSuccess: onSuccess
            )
            passesRun = 1
            attempted += firstPassServers.count
            if let freshBlob = newAdiBlob {
                AnisetteConfigManager.shared.anisetteAdiBlob = freshBlob.base64EncodedString()
            }
            // NVD 1.2 build 2 (port lekhanh9): luu header may chu
            // tra ve de AnisetteConfigManager dung lam nguon du
            // phong khi khong co cau hinh nguoi dung.
            if !anisetteData.clientInfo.isEmpty {
                await AnisetteConfigManager.shared.saveServerHeaders([
                    "client_info": anisetteData.clientInfo,
                    "user_agent": anisetteData.userAgent,
                    "X-Apple-I-MD-RINFO": anisetteData.routingInfo
                ])
            }
            return anisetteData
        } catch {
            lastError = error
            passesRun = 1
            attempted += firstPassServers.count
        }

        // Luot 2: chi khi loi thuoc dang may chu chet — lam moi danh sach
        // roi quet lai dung 1 lan. Khong chay sau 401 hay loi ADI local.
        if let failedError = lastError,
           let classification = SignInFailure.classify(failedError),
           classification.isServerSide {
            try Task.checkCancellation()
            await handler?.anisetteStatus("Không có máy chủ Anisette nào phản hồi. Đang làm mới danh sách máy chủ và thử lại…")
            await AnisetteServersManager.shared.syncOnFailureIfNeeded()
            try await Task.sleep(nanoseconds: 1_500_000_000)
            try Task.checkCancellation()

            let refreshedUrlStrings = await AnisetteServersManager.shared.getActiveServerURLs()
            let refreshedServers = refreshedUrlStrings.compactMap { URL(string: $0) }
            if !refreshedServers.isEmpty {
                let refreshedStartIndex = refreshedServers.firstIndex(where: { $0.absoluteString == lastServer }) ?? 0
                let secondPassServers = UserDefaults.standard.disableAnisetteRotation ? [refreshedServers[refreshedStartIndex]] : refreshedServers
                do {
                    let (anisetteData, newAdiBlob) = try await provider.fetchAnisetteDataWithFailover(
                        servers: secondPassServers,
                        startIndex: refreshedStartIndex,
                        identifier: identifier,
                        existingAdiBlob: existingBlob,
                        headers: headers,
                        onError: onError,
                        onSuccess: onSuccess
                    )
                    passesRun = 2
                    attempted += secondPassServers.count
                    if let freshBlob = newAdiBlob {
                        AnisetteConfigManager.shared.anisetteAdiBlob = freshBlob.base64EncodedString()
                    }
                    // NVD 1.2 build 2 (port lekhanh9): luu header may
                    // chu tra ve (xem luot 1).
                    if !anisetteData.clientInfo.isEmpty {
                        await AnisetteConfigManager.shared.saveServerHeaders([
                            "client_info": anisetteData.clientInfo,
                            "user_agent": anisetteData.userAgent,
                            "X-Apple-I-MD-RINFO": anisetteData.routingInfo
                        ])
                    }
                    return anisetteData
                } catch {
                    lastError = error
                    passesRun = 2
                    attempted += secondPassServers.count
                }
            }
        }

        // Fallback cuoi: remote -> On-Device Anisette, chi khi ODA chua
        // duoc thu trong lan goi nay, ODA san sang, va loi thuoc dang may
        // chu chet. Khong chay sau loi ADI local hay 401.
        if !odaAlreadyAttempted,
           let failedError = lastError,
           let classification = SignInFailure.classify(failedError),
           classification.isServerSide,
           await OnDeviceAnisetteManager.shared.isReady() {
            await handler?.anisetteStatus("Máy chủ Anisette đang gặp sự cố. Đang chuyển sang On-Device Anisette…")
            do {
                return try await OnDeviceAnisetteManager.shared.fetchAnisetteData()
            } catch {
                debugLog("[AnisetteProvider] On-Device Anisette fallback failed: \(error.localizedDescription)")
                lastError = error
            }
        }

        // Loi cuoi: chi doi loi may chu chet thanh loi tieng Viet
        // "da thu het may chu"; loi khac nem nguyen dang de
        // getAnisetteData xu ly theo build 4/6.
        if let failedError = lastError,
           let classification = SignInFailure.classify(failedError),
           classification.isServerSide {
            debugLog("[AnisetteProvider] All Anisette servers failed (\(attempted) attempts over \(passesRun) pass(es)). Last error: \(SignInFailure.logSummary(failedError))")
            throw OperationError.anisetteServerUnavailable(attempted: attempted, lastStatusCode: classification.statusCode)
        }
        throw lastError ?? AnisetteError.allServersFailed
    }

    // NVD 1.2 build 1: lay lai Anisette chi tu mot may chu (may chu thanh
    // cong gan nhat) de vong thu lai dang nhap khong quet lai ca danh sach.
    // Dung cho SignInOperation.signIn lan thu 2-3.
    static func fetchFromServer(_ server: URL, handler: AnisetteServerHandler? = nil) async throws -> ALTAnisetteData {
        let provider = SideSign.AnisetteDataManager.shared
        let existingBlob = AnisetteConfigManager.shared.anisetteAdiBlob.flatMap { Data(base64Encoded: $0) }
        let identifier = await AnisetteConfigManager.shared.resolveDeviceIdentifier()
        let headers = await AnisetteConfigManager.shared.makeRequestHeaders()

        let (anisetteData, newAdiBlob) = try await provider.fetchAnisetteData(
            mode: .remote(server: server),
            identifier: identifier,
            existingAdiBlob: existingBlob,
            headers: headers,
            onError: { error in
                if let anisetteError = error as? SideSign.AnisetteError,
                   case .outdatedV1Server(let serverURL, _) = anisetteError {
                    if UserDefaults.standard.defaultServerURL == serverURL.absoluteString {
                        return true
                    }
                    if let handler = handler {
                        let shouldContinue = try await handler.warnOutdatedAnisetteServer()
                        if shouldContinue {
                            UserDefaults.standard.defaultServerURL = serverURL.absoluteString
                        }
                        return shouldContinue
                    }
                }
                return false
            }
        )

        if let freshBlob = newAdiBlob {
            AnisetteConfigManager.shared.anisetteAdiBlob = freshBlob.base64EncodedString()
        }
        // NVD 1.2 build 2: luu header may chu tra ve (nhu
        // fetchRemote) de nguon header may chu luon moi khi dang
        // nhap thu lai tu may chu thanh cong gan nhat.
        if !anisetteData.clientInfo.isEmpty {
            await AnisetteConfigManager.shared.saveServerHeaders([
                "client_info": anisetteData.clientInfo,
                "user_agent": anisetteData.userAgent,
                "X-Apple-I-MD-RINFO": anisetteData.routingInfo
            ])
        }
        UserDefaults.standard.menuAnisetteURL = server.absoluteString
        return anisetteData
    }
}
