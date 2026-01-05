//
//  AppDelegate.swift
//  Poetry
//
//  Created by 伍腾飞 on 2017/5/23.
//  Copyright © 2017年 wtf. All rights reserved.
//

import UIKit
import UserNotifications

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    var window: UIWindow?


    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        // 注册推送通知
        registerForPushNotifications(application: application)
        
        return true
    }
    
    // 注册推送通知权限
    func registerForPushNotifications(application: UIApplication) {
        // 设置通知中心代理
        UNUserNotificationCenter.current().delegate = self
        
        // 请求推送通知权限
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("推送通知权限请求失败: \(error.localizedDescription)")
                return
            }
            
            if granted {
                print("用户已授权推送通知")
                // 注册远程通知（即使不实际推送，也先注册）
                DispatchQueue.main.async {
                    application.registerForRemoteNotifications()
                }
            } else {
                print("用户拒绝了推送通知权限")
            }
        }
    }
    
    // MARK: - 推送通知相关方法
    
    // 注册远程通知成功
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("设备Token: \(token)")
        // 这里可以保存token，但暂时不发送到服务器
    }
    
    // 注册远程通知失败
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("注册远程通知失败: \(error.localizedDescription)")
    }
    
    // MARK: - Universal Links (App Links) 处理
    
    // 处理 Universal Links
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        // 检查是否是 Universal Link
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else {
            return false
        }
        
        print("收到 Universal Link: \(url.absoluteString)")
        
        // 处理 URL
        handleUniversalLink(url: url)
        
        return true
    }
    
    // 处理 Universal Link URL
    private func handleUniversalLink(url: URL) {
        // 确保在主线程处理
        DispatchQueue.main.async {
            guard let window = self.window,
                  let rootViewController = window.rootViewController else {
                print("无法获取根视图控制器")
                return
            }
            
            // 获取导航控制器（通常是 UINavigationController）
            var navigationController: UINavigationController?
            
            if let navController = rootViewController as? UINavigationController {
                navigationController = navController
            } else if let tabBarController = rootViewController as? UITabBarController,
                      let selectedNav = tabBarController.selectedViewController as? UINavigationController {
                navigationController = selectedNav
            } else if let presentedNav = rootViewController.presentedViewController as? UINavigationController {
                navigationController = presentedNav
            }
            
            guard let navController = navigationController else {
                print("无法找到导航控制器")
                // 如果找不到导航控制器，尝试在 WebView 中打开
                self.openURLInWebView(url: url, from: rootViewController)
                return
            }
            
            // 根据路径处理不同的链接
            let path = url.path.lowercased()
            
            if path == "/" || path.isEmpty {
                // 首页 - 返回到根视图控制器
                navController.popToRootViewController(animated: true)
            } else if path.contains("user-agreement") {
                // 用户协议页面
                self.openURLInWebView(url: url, from: navController)
            } else if path.contains("privacy-policy") {
                // 隐私政策页面
                self.openURLInWebView(url: url, from: navController)
            } else {
                // 其他路径，在 WebView 中打开
                self.openURLInWebView(url: url, from: navController)
            }
        }
    }
    
    // 在 WebView 中打开 URL
    private func openURLInWebView(url: URL, from viewController: UIViewController) {
        let webViewController = WebViewController()
        webViewController.urlString = url.absoluteString
        
        // 如果是从导航控制器打开
        if let navController = viewController as? UINavigationController {
            navController.pushViewController(webViewController, animated: true)
        } else if let navController = viewController.navigationController {
            navController.pushViewController(webViewController, animated: true)
        } else {
            // 如果没有导航控制器，创建一个模态展示
            let navController = UINavigationController(rootViewController: webViewController)
            viewController.present(navController, animated: true, completion: nil)
        }
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    // 应用在前台时收到通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // 即使在前台也显示通知（可选）
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }
    
    // 用户点击通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // 处理通知点击事件
        let userInfo = response.notification.request.content.userInfo
        print("用户点击了通知: \(userInfo)")
        completionHandler()
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }


}

