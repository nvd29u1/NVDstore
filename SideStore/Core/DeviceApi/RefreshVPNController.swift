
//
//  RefreshVPNController.swift
//  SideStore
//
//  NVD 1.2 build 1: "chi bat VPN khi gia han" (co che port tu
//  BigBahar/silo-store, pham vi 1 — gia han thu cong/foreground).
//  Bat LocalDevVPN qua URL scheme truoc khi gia han roi tat ngay sau
//  do; chi tat VPN do chinh controller nay bat len (co so huu
//  nvdVPNEnabledByRefresh). Mac dinh TAT (nvdVPNOnlyDuringRefresh).
//  Gia han nen (DailyRefreshScheduler) KHONG dung co che nay — khong
//  mo duoc app khac tu background — nen giu nguyen hanh vi cu (can
//  VPN bat san hoac EMProxy). Khong cham ensureMinimuxerReady,
//  fallback 10.7.0.1, EMProxy/WireGuard hay CellularRefreshManager.
//

import Foundation
import UIKit

final class RefreshVPNController {
    static let shared = RefreshVPNController()

    // URL scheme LocalDevVPN (da co trong LSApplicationQueriesSchemes;
    // sidestore da dang ky lam scheme goi lai — khong them scheme moi).
    private let vpnEnableURL = URL(string: "localdevvpn://enable?scheme=sidestore")!
    private let vpnDisableURL = URL(string: "localdevvpn://disable?scheme=sidestore")!
    private let vpnSchemeURL = URL(string: "localdevvpn://")!

    private let lock = NSLock()
    private var _isBusy = false

    private var isBusy: Bool {
        get { lock.withLock { _isBusy } }
        set { lock.withLock { _isBusy = newValue } }
    }

    // Co so huu: chi tat VPN khi chinh wrapper nay da bat no.
    private var vpnEnabledByRefresh: Bool {
        get { UserDefaults.standard.nvdVPNEnabledByRefresh }
        set { UserDefaults.standard.nvdVPNEnabledByRefresh = newValue }
    }

    private init() {}

    /// Chay `work` (gia han) trong cua so VPN: bat VPN neu can, chay xong
    /// thi tat lai (ca khi gia han that bai). Moi guard that bai deu chay
    /// `work` y nhu cu — wrapper khong bao gio chan gia han vi ly do cua
    /// rieng no, tru khi chinh no vua bat VPN ma khong ket noi duoc.
    func withVPNIfNeeded(_ work: @escaping () async throws -> Void) async throws {
        guard UserDefaults.standard.nvdVPNOnlyDuringRefresh else {
            try await work()
            return
        }
        // Gia han chay nen khong mo duoc app khac — chay y nhu cu.
        let appState = await MainActor.run { UIApplication.shared.applicationState }
        guard appState == .active else {
            try await work()
            return
        }
        // EMProxy/WireGuard la transport thay the — khong dung LocalDevVPN.
        guard !UserDefaults.standard.enableEMPforWireguard else {
            try await work()
            return
        }
        // Che do may chu remote khong dung VPN local.
        guard ConnectionConfig.shared.useLocalVPN else {
            try await work()
            return
        }
        // Chua cai LocalDevVPN — chay y nhu cu (loi noVPN hien co se bao).
        let canOpenVPN = await MainActor.run { UIApplication.shared.canOpenURL(vpnSchemeURL) }
        guard canOpenVPN else {
            try await work()
            return
        }
        // VPN da bat san va san sang — khong cham gi den no.
        if case .success(true) = await isMinimuxerReady() {
            try await work()
            return
        }
        // Mot refresh khac dang giu VPN — khong mo enable lan 2; chay y
        // nhu cu (AppManager da chan refresh dong thoi o cua tren).
        guard !isBusy else {
            try await work()
            return
        }

        isBusy = true
        defer { isBusy = false }

        vpnEnabledByRefresh = true
        // open(_:) ban async tra Bool; goi truc tiep (tu hop sang MainActor)
        // thay vi MainActor.run — closure async khong ghep duoc voi
        // overload dong bo cua MainActor.run tren toolchain nay.
        let opened = await UIApplication.shared.open(self.vpnEnableURL)
        guard opened else {
            vpnEnabledByRefresh = false
            throw OperationError.refreshVPNFailed(reason: "Không mở được LocalDevVPN.")
        }

        // Cho tunnel len: poll readiness 1 lan/giay, toi da 30 giay.
        // Task.sleep tam dung khi app o background nen 30 luot nay tuong
        // duong voi viec cho app quay lai foreground roi moi poll.
        var ready = false
        for _ in 0..<30 {
            if Task.isCancelled { break }
            if case .success(true) = await isMinimuxerReady() {
                ready = true
                break
            }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
        }
        guard ready else {
            await switchVPNOffIfEnabledByRefresh()
            throw OperationError.refreshVPNFailed(reason: "LocalDevVPN không kết nối được.")
        }

        var workError: Error?
        do {
            try await work()
        } catch {
            workError = error
        }
        await switchVPNOffIfEnabledByRefresh()
        if let workError {
            throw workError
        }
    }

    /// Tat VPN chi khi chinh wrapper nay da bat no. Goi sau moi lan gia
    /// han (thanh cong hay that bai) va khi app khoi dong lai.
    private func switchVPNOffIfEnabledByRefresh() async {
        guard vpnEnabledByRefresh else { return }
        vpnEnabledByRefresh = false
        _ = await MainActor.run { UIApplication.shared.open(self.vpnDisableURL) }
    }

    /// Goi tu AppBootManager.performBootSequence(): neu app bi tat giua
    /// chung khi VPN dang bat (co nvdVPNEnabledByRefresh con true), tat
    /// VPN sau 8 giay.
    func cleanupVPNOnLaunchIfNeeded() {
        guard vpnEnabledByRefresh, !isBusy else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            Task { await self?.switchVPNOffIfEnabledByRefresh() }
        }
    }
}
