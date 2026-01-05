//
//  PoetryMainViewController.swift
//  SwiftCase
//
//  Created by 伍腾飞 on 2017/5/21.
//  Copyright © 2017年 Shepherd. All rights reserved.
//

import UIKit
import UserNotifications

protocol PoetryKindItemDelegate {
    func delete(kindName: String)
}

class PoetryKindItem: UICollectionViewCell {
    
    var delegate: PoetryKindItemDelegate?
    
    @IBOutlet weak var kindName: UILabel!
    @IBOutlet weak var delete: UIButton!
    
    @IBAction func deleteKind(_ sender: UIButton) {
        if let text = self.kindName.text {
            delegate?.delete(kindName: text)
        }
    }
}

class PoetryMainViewController: UIViewController, UICollectionViewDataSource, PoetryKindItemDelegate {

    @IBOutlet weak var collectionView: UICollectionView!
    var isKindEditing: Bool = false
    
    var poetryKinds: [PoetryKind] = [] {
        didSet {
            collectionView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        
        // 设置本地化标题
        self.title = "nav.title".localized
        self.navigationItem.leftBarButtonItem?.title = "nav.about".localized
        
        // 添加编辑按钮
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .edit, target: self, action: #selector(editKind(_:)))
        
        // 使用原来的背景图片
        view.backgroundColor = UIColor(patternImage: UIImage(named: "poetry_background")!)
        collectionView.backgroundColor = UIColor.clear
        
        // 请求推送通知权限
        requestNotificationPermission()
        
        // 加载数据
        loadPoetryKinds()
    }
    
    // 请求推送通知权限
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            // 如果还没有请求过权限，则请求
            if settings.authorizationStatus == .notDetermined {
                DispatchQueue.main.async {
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                        if let error = error {
                            print("推送通知权限请求失败: \(error.localizedDescription)")
                            return
                        }
                        
                        if granted {
                            print("用户已授权推送通知")
                            // 注册远程通知
                            DispatchQueue.main.async {
                                UIApplication.shared.registerForRemoteNotifications()
                            }
                        } else {
                            print("用户拒绝了推送通知权限")
                        }
                    }
                }
            } else if settings.authorizationStatus == .authorized {
                // 如果已经授权，确保已注册远程通知
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        
        // 在布局时更新item size，适配不同屏幕和安全区域
        let flowLayout = collectionView.collectionViewLayout as! UICollectionViewFlowLayout
        
        // 判断是否为iPad
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let screenWidth = view.bounds.width
        
        // iPad适配：根据屏幕宽度动态计算列数
        var columns: CGFloat = 2 // 默认2列（iPhone）
        let minItemWidth: CGFloat = 200 // 最小item宽度
        
        if isIPad {
            // iPad上根据屏幕宽度计算合适的列数
            if screenWidth > 1000 {
                // 大屏iPad（12.9寸等）
                columns = 4
            } else if screenWidth > 700 {
                // 中等iPad（10.2寸、11寸等）
                columns = 3
            } else {
                // 小屏iPad（mini等）
                columns = 2
            }
        }
        
        // 计算间距和边距
        let sidePadding: CGFloat = isIPad ? 40 : 15
        let itemSpacing: CGFloat = isIPad ? 20 : 15
        let totalSpacing = itemSpacing * (columns - 1) // 列之间的间距
        let availableWidth = screenWidth - (sidePadding * 2) - totalSpacing
        let itemWidth = availableWidth / columns
        
        // 确保item宽度不小于最小值
        let finalItemWidth = max(itemWidth, minItemWidth)
        let finalColumns = floor((screenWidth - sidePadding * 2 + itemSpacing) / (finalItemWidth + itemSpacing))
        
        // 重新计算实际宽度（基于实际列数）
        let actualColumns = max(finalColumns, 2)
        let actualAvailableWidth = screenWidth - (sidePadding * 2) - (itemSpacing * (actualColumns - 1))
        let actualItemWidth = actualAvailableWidth / actualColumns
        
        flowLayout.itemSize = CGSize(width: actualItemWidth, height: actualItemWidth * 0.5)
        flowLayout.minimumInteritemSpacing = itemSpacing
        flowLayout.minimumLineSpacing = itemSpacing
        flowLayout.sectionInset = UIEdgeInsets(top: sidePadding, left: sidePadding, bottom: sidePadding, right: sidePadding)
    }
    
    func loadPoetryKinds() {
        if let kinds = PoetryDBManager.getPoetryKinds() {
            poetryKinds = kinds
        }
    }
    
    func editKind(_ sender: Any) {
        isKindEditing = !isKindEditing
        collectionView.reloadData()
    }
    

    // MARK: - UICollectionViewDelegate, UICollectionViewDataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return poetryKinds.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "poetryKind", for: indexPath) as! PoetryKindItem
        cell.delegate = self
        cell.kindName.text = poetryKinds[indexPath.item].kindName
        cell.delete.alpha = isKindEditing ? 1 : 0
        return cell
    }
    
    // MARK: - PoetryKindItemDelegate
    func delete(kindName: String) {
        // 确认提示
        let alert = UIAlertController(title: "alert.warning".localized, message: "alert.delete.message".localized, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "button.confirm".localized, style: .default, handler: { _ in
            // 删除后不可恢复
            if PoetryDBManager.deletePoetry(byKindName: kindName) {
                self.view.showMessage("alert.delete.success".localized(with: kindName))
                self.isKindEditing = !self.isKindEditing
                // 删除后重新加载commit后的数据
                self.loadPoetryKinds()
            } else {
                self.view.showMessage("alert.operation.failed".localized)
            }
        }))
        alert.addAction(UIAlertAction(title: "button.cancel".localized, style: .cancel, handler: { _ in
            
        }))
        
        // iPad适配：使用popover方式显示
        if let popover = alert.popoverPresentationController {
            popover.sourceView = self.view
            popover.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        self.present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let list = segue.destination as? PoetryListViewController {
            list.kindName = (sender as? PoetryKindItem)?.kindName.text
        }
    }

}
