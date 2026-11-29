//
//  STDemoAppDelegate.swift
//  Example
//
//  Created by chenxing.cx on 15/10/29.
//  Copyright © 2015年 Startry. All rights reserved.
//

import UIKit

@UIApplicationMain
class STDemoAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?) -> Bool {
        if #available(iOS 13.0, *) {
            return true
        }
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        STDemoAppDelegate.showMenu(in: window)
        return true
    }

    static func showMenu(in window: UIWindow) {
        let navigation = UINavigationController(rootViewController: STMenuDemoViewController())
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        DemoSmokeTest.run(in: navigation)
    }
}

@available(iOS 13.0, *)
class STDemoSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        self.window = window
        STDemoAppDelegate.showMenu(in: window)
    }
}
