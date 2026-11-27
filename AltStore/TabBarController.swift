//
//  TabBarController.swift
//  AltStore
//
//  Created by Riley Testut on 9/19/19.
//  Copyright © 2019 Riley Testut. All rights reserved.
//

//  NVDstore 1.1: chi con 3 tab — Quan ly, App da cai, Cai dat.
//  Tab News / Sources / Trang chu (Browse) da go khoi thanh tab VA go han
//  moi diem vao con lai: ham presentSources (mo Sources dang modal) da xoa,
//  cac toast loi nguon/cap nhat khong con bam mo Sources, deep link
//  sidestore://source cung khong con xu ly (URLHandler tra ve false).
//  Class/file Sources, News, Browse van nam trong repo (khong xoa loi),
//  chi khong toi duoc tu UI nao con lai.
//  - Duong cai IPA qua share sheet / nut them app KHONG doi: deep link
//    importApp van duoc MyAppsViewController xu ly (importApp(_:)).
//  - Tab Quan ly la SwiftUI ManagementView, chi noi cong tac vao co che
//    san co (useLocalVPN, DailyRefreshScheduler, CellularRefreshManager).

@preconcurrency import UIKit
import SwiftUI

extension TabBarController
{
    private enum Tab: Int, CaseIterable
    {
        case manage
        case myApps
        case settings
    }
}

final class TabBarController: UITabBarController
{
    private var initialSegue: (identifier: String, sender: Any?)?
    
    private var _viewDidAppear = false
    
    required init?(coder aDecoder: NSCoder)
    {
        super.init(coder: aDecoder)
        
        NotificationCenter.default.addObserver(self, selector: #selector(TabBarController.importApp(_:)), name: AppDelegate.importAppDeepLinkNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TabBarController.openErrorLog(_:)), name: ToastView.openErrorLogNotification, object: nil)
    }
    
    override func viewDidLoad() 
    {
        super.viewDidLoad()
        debugLog("[TabBarController] viewDidLoad()")
        
        // Storyboard van dinh nghia 5 tab theo thu tu goc (news, sources,
        // browse, myApps, settings). Chi giu lai My Apps + Settings, chen
        // tab Quan ly len dau. Khong sua storyboard de tranh vo segue.
        guard let allViewControllers = self.viewControllers, allViewControllers.count == 5,
              let myAppsNavigationController = allViewControllers[3] as? UINavigationController,
              let settingsNavigationController = allViewControllers[4] as? UINavigationController
        else {
            debugLog("[TabBarController] Unexpected storyboard tabs, keeping as-is")
            return
        }
        
        let manageViewController = UIHostingController(rootView: ManagementView())
        manageViewController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("Manage", comment: ""),
            image: UIImage(systemName: "slider.horizontal.3"),
            tag: Tab.manage.rawValue
        )
        
        myAppsNavigationController.tabBarItem.title = NSLocalizedString("My Apps", comment: "")
        settingsNavigationController.tabBarItem.title = NSLocalizedString("Settings", comment: "")
        
        self.viewControllers = [manageViewController, myAppsNavigationController, settingsNavigationController]
        self.selectedIndex = Tab.manage.rawValue
    }
    
    override func viewDidAppear(_ animated: Bool)
    {
        super.viewDidAppear(animated)
        debugLog("[TabBarController] viewDidAppear() — TabBarController is now visible")
        
        _viewDidAppear = true
        
        if let (identifier, sender) = self.initialSegue
        {
            self.initialSegue = nil
            self.performSegue(withIdentifier: identifier, sender: sender)
        }
    }
    
    override func performSegue(withIdentifier identifier: String, sender: Any?)
    {
        guard _viewDidAppear else {
            self.initialSegue = (identifier, sender)
            return
        }
        
        super.performSegue(withIdentifier: identifier, sender: sender)
    }
}

private extension TabBarController
{
    @objc func importApp(_ notification: Notification)
    {
        self.selectedIndex = Tab.myApps.rawValue
    }

    @objc func openErrorLog(_ notification: Notification)
    {
        self.selectedIndex = Tab.settings.rawValue
    }
}
