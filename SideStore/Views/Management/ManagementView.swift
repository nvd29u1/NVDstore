//
//  ManagementView.swift
//  SideStore (NVD)
//
//  NVDstore 1.1: tab "Quan ly" — man hinh bat/tat duy nhat cho:
//  (a) Tu bat LocalDevVPN (noi vao co che useLocalVPN san co + mo app
//      LocalDevVPN qua URL scheme nhu man Onboarding, KHONG viet lai VPN);
//  (b) Tu dong gia han hang ngay (DailyRefreshScheduler san co o 1.0);
//  (c) Cho phep gia han qua 4G (CellularRefreshManager san co).
//  Trang thai lan gia han gan nhat doc tu RefreshAttempt (Core Data).
//  KHONG cham logic ky/cai/gia han/Anisette — chi doc UserDefaults va
//  hien thi trang thai.
//

import CoreData
import Minimuxer
import SwiftUI

struct ManagementView: View
{
    @State private var useLocalVPN: Bool = UserDefaults.standard.useLocalVPN
    @State private var vpnOnlyDuringRefresh: Bool = UserDefaults.standard.nvdVPNOnlyDuringRefresh
    @State private var isDailyRefreshEnabled: Bool = UserDefaults.standard.isDailyRefreshEnabled
    @State private var isCellularRefreshEnabled: Bool = UserDefaults.standard.isCellularRefreshEnabled
    @State private var isVPNConnected = false
    @State private var lastAttempt: RefreshAttempt?
    @State private var lastAttemptLoaded = false

    private let vpnSchemeURL = URL(string: "localdevvpn://")!
    private let vpnConnectURL = URL(string: "localdevvpn://enable?scheme=sidestore")!
    private let appStoreURL = URL(string: "https://apps.apple.com/app/localdevvpn/id6755608044")!

    private var isVPNInstalled: Bool
    {
        UIApplication.shared.canOpenURL(vpnSchemeURL)
    }

    private var dateFormatter: DateFormatter
    {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }

    var body: some View
    {
        NavigationView {
            List {
                Section {
                    Toggle(NSLocalizedString("Auto-enable LocalDevVPN", comment: ""), isOn: Binding(
                        get: { useLocalVPN },
                        set: { newValue in
                            useLocalVPN = newValue
                            UserDefaults.standard.useLocalVPN = newValue
                        }
                    ))
                    HStack {
                        Text(NSLocalizedString("VPN Status", comment: ""))
                        Spacer()
                        Text(isVPNConnected ? NSLocalizedString("Connected", comment: "") : NSLocalizedString("Not Connected", comment: ""))
                            .foregroundColor(isVPNConnected ? .green : .secondary)
                    }
                    if isVPNInstalled
                    {
                        SwiftUI.Button(action: {
                            UIApplication.shared.open(vpnConnectURL)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { checkVPNStatus() }
                        }) {
                            Text(NSLocalizedString("Enable LocalDevVPN", comment: ""))
                        }
                    }
                    else
                    {
                        SwiftUI.Button(action: {
                            UIApplication.shared.open(appStoreURL)
                        }) {
                            Text(NSLocalizedString("Get LocalDevVPN on App Store", comment: ""))
                        }
                    }
                    Toggle(NSLocalizedString("Only enable VPN during refresh", comment: ""), isOn: Binding(
                        get: { vpnOnlyDuringRefresh },
                        set: { newValue in
                            vpnOnlyDuringRefresh = newValue
                            UserDefaults.standard.nvdVPNOnlyDuringRefresh = newValue
                        }
                    ))
                } header: {
                    Text(NSLocalizedString("LocalDevVPN", comment: ""))
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(NSLocalizedString("NVDstore connects to the device through a local loopback VPN. When this is off, the app uses a remote server instead.", comment: ""))
                        Text(NSLocalizedString("When \"Only enable VPN during refresh\" is on, the VPN is switched on for the refresh and off again afterwards. It only applies when the connection mode is LocalDevVPN (not EMProxy/WireGuard, not a remote server). The background daily refresh still needs the VPN left on (or EMProxy).", comment: ""))
                    }
                }

                Section {
                    Toggle(NSLocalizedString("Daily Refresh", comment: ""), isOn: Binding(
                        get: { isDailyRefreshEnabled },
                        set: { newValue in
                            isDailyRefreshEnabled = newValue
                            UserDefaults.standard.isDailyRefreshEnabled = newValue
                            if newValue
                            {
                                DailyRefreshScheduler.scheduleNext()
                            }
                            else
                            {
                                DailyRefreshScheduler.cancel()
                            }
                        }
                    ))
                    Toggle(NSLocalizedString("Allow refresh over cellular data", comment: ""), isOn: Binding(
                        get: { isCellularRefreshEnabled },
                        set: { newValue in
                            isCellularRefreshEnabled = newValue
                            CellularRefreshManager.shared.setEnabled(newValue)
                        }
                    ))
                } header: {
                    Text(NSLocalizedString("Automatic Refresh", comment: ""))
                } footer: {
                    Text(NSLocalizedString("Wi-Fi is always allowed for refresh. Refresh only reinstalls provisioning profiles, so it uses very little cellular data. Cellular refresh needs two Shortcuts named TurnOffData and TurnOnData, and does not work together with WireGuard EMP. iOS decides when the background refresh runs, so it may not run at the exact same time every day.", comment: ""))
                }

                Section {
                    if !lastAttemptLoaded
                    {
                        Text(NSLocalizedString("Loading…", comment: ""))
                            .foregroundColor(.secondary)
                    }
                    else if let attempt = lastAttempt
                    {
                        HStack {
                            Text(NSLocalizedString("Last refresh", comment: ""))
                            Spacer()
                            Text(dateFormatter.string(from: attempt.date))
                                .foregroundColor(.secondary)
                        }
                        HStack {
                            Text(NSLocalizedString("Result", comment: ""))
                            Spacer()
                            Text(attempt.isSuccess ? NSLocalizedString("Success", comment: "") : NSLocalizedString("Failure", comment: ""))
                                .foregroundColor(attempt.isSuccess ? .green : .red)
                        }
                        if let error = attempt.errorDescription, !error.isEmpty
                        {
                            Text(error)
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    else
                    {
                        Text(NSLocalizedString("No refresh attempts yet", comment: ""))
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text(NSLocalizedString("Next refresh", comment: ""))
                        Spacer()
                        Text(isDailyRefreshEnabled ? NSLocalizedString("Within the next 24 hours (decided by iOS)", comment: "") : NSLocalizedString("Daily refresh is off", comment: ""))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text(NSLocalizedString("Refresh Status", comment: ""))
                }
            }
            .navigationTitle(NSLocalizedString("Manage", comment: ""))
            .onAppear {
                checkVPNStatus()
                loadLastAttempt()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                checkVPNStatus()
                loadLastAttempt()
            }
        }
    }

    // Giong het cach kiem tra o OnboardingView.LocalDevVPNStep — tai su dung, khong viet lai.
    private func checkVPNStatus()
    {
        let interfaces = Minimuxer.shared.network.activeInterfaces
        if interfaces.contains(where: { $0.name.lowercased().hasPrefix("utun") && $0.ip.hasPrefix("10.7.") })
        {
            isVPNConnected = true
            return
        }
        let targetIp = ConnectionConfig.shared.tunnelPeerIp ?? "10.7.0.1"
        isVPNConnected = !targetIp.isEmpty && Minimuxer.shared.core.testDeviceConnection(ifaddr: targetIp, timeout: 200)
    }

    private func loadLastAttempt()
    {
        let request = RefreshAttempt.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \RefreshAttempt.date, ascending: false)]
        request.fetchLimit = 1
        lastAttempt = try? DatabaseManager.shared.viewContext.fetch(request).first
        lastAttemptLoaded = true
    }
}
