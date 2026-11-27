//
//  DailyRefreshScheduler.swift
//  SideStore (NVD)
//
//  NVD SideStore: tu dong gia han hang ngay bang BGAppRefreshTask.
//  GIOI HAN iOS: BGAppRefreshTask khong bao dam chay dung gio moi ngay —
//  iOS tu quyet thoi diem chay dua tren thoi quen mo app, muc pin, mang.
//  Tac vu nay chi "xin" iOS chay lai sau ~24h; background fetch + dich vu
//  giu app song san co van la duong chay chinh. Khong hua hen qua muc.
//  Thong bao local duoc gui khi gia han xong/that bai (ke ca loi mat mang,
//  von bi BackgroundRefreshAppsOperation nuot im lang).
//

import BackgroundTasks
import UIKit
import UserNotifications

enum DailyRefreshScheduler {
    static let taskIdentifier = "com.NVD.sidestore.dailyrefresh"
    static let interval: TimeInterval = 24 * 60 * 60

    static func registerIfNeeded() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskIdentifier, using: nil) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }
            handle(refreshTask)
        }
        scheduleNext()
    }

    static func scheduleNext() {
        guard UserDefaults.standard.isDailyRefreshEnabled else { return }
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: interval)
        do {
            try BGTaskScheduler.shared.submit(request)
            debugLog("[DailyRefreshScheduler] Da len lich gia han hang ngay (som nhat sau 24h).")
        } catch {
            debugLog("[DailyRefreshScheduler] Khong len lich duoc gia han hang ngay: \(error)")
        }
    }

    static func cancel() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: taskIdentifier)
    }

    private static func handle(_ task: BGAppRefreshTask) {
        // Len lich luot tiep theo ngay, ke ca luot nay that bai.
        scheduleNext()

        var finished = false
        func finish(success: Bool) {
            guard !finished else { return }
            finished = true
            task.setTaskCompleted(success: success)
        }
        task.expirationHandler = { finish(success: false) }

        Task {
            _ = BackgroundServiceManager.ensureBackgroundServicesStarted()
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                finish(success: false)
                return
            }
            do {
                try await DatabaseManager.shared.start()
            } catch {
                postResultNotification(success: false, detail: error.localizedDescription)
                finish(success: false)
                return
            }
            appDelegate.performBackgroundFetch(backgroundFetchCompletionHandler: { _ in }) { result in
                switch result {
                case .success(let results):
                    let failures = results.values.compactMap { r -> Error? in
                        if case let .failure(e) = r { return e } else { return nil }
                    }
                    if failures.isEmpty {
                        postResultNotification(success: true, detail: nil)
                        finish(success: true)
                    } else {
                        postResultNotification(success: false, detail: failures.first?.localizedDescription)
                        finish(success: false)
                    }
                case .failure(let error):
                    // Bao ca loi mat mang / khong co VPN (op goc nuot im lang cac loi nay).
                    postResultNotification(success: false, detail: error.localizedDescription)
                    finish(success: false)
                }
            }
        }
    }

    private static func postResultNotification(success: Bool, detail: String?) {
        let content = UNMutableNotificationContent()
        if success {
            content.title = NSLocalizedString("Daily Refresh Finished", comment: "")
            content.body = NSLocalizedString("All apps have been refreshed.", comment: "")
        } else {
            content.title = NSLocalizedString("Daily Refresh Failed", comment: "")
            if let detail, !detail.isEmpty {
                content.body = detail
            } else {
                content.body = NSLocalizedString("Daily refresh could not run: no network connection. It will be tried again tomorrow.", comment: "")
            }
        }
        let request = UNNotificationRequest(identifier: "nvd-daily-refresh-result", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
