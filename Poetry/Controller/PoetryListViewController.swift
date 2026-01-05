//
//  PoetryListViewController.swift
//  SwiftCase
//
//  Created by 伍腾飞 on 2017/5/21.
//  Copyright © 2017年 Shepherd. All rights reserved.
//

import UIKit

class PoetryListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    var kindName: String?
    
    // 背景视频视图
    private var backgroundVideoView: BackgroundVideoView?
    
    var poetries: [Poetry] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置背景视频
        setupBackgroundVideo()
        
        view.backgroundColor = UIColor.clear
        tableView.backgroundColor = UIColor.clear
        tableView.rowHeight = 54
        self.title = kindName
        
        // 加载数据
        loadPoeries()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 确保视频视图在视图层级中
        if backgroundVideoView?.superview != view {
            setupBackgroundVideo()
        }
        // 页面出现时恢复视频
        BackgroundVideoManager.shared.resume()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 页面消失时暂停视频（记住位置）
        BackgroundVideoManager.shared.pause()
    }
    
    private func setupBackgroundVideo() {
        // 使用共享的视频视图并添加到当前视图
        BackgroundVideoManager.shared.addToView(view)
        backgroundVideoView = BackgroundVideoManager.shared.getVideoView()
        
        // 恢复播放
        BackgroundVideoManager.shared.resume()
    }
    
    func loadPoeries() {
        if let kindName = kindName, let poetries = PoetryDBManager.getPoetries(by: kindName) {
            self.poetries = poetries
        }
    }
    
    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return poetries.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "poetry") ?? UITableViewCell(style: .default, reuseIdentifier: "poetry")
        cell.backgroundColor = UIColor.clear
        cell.textLabel!.text = poetries[indexPath.row].title
        cell.textLabel!.textColor = UIColor.darkGray
        
        // 设置选中时的背景为半透明灰白色
        let selectedBackgroundView = UIView()
        selectedBackgroundView.backgroundColor = UIColor(white: 0.9, alpha: 0.5) // 50%透明度的灰白色
        cell.selectedBackgroundView = selectedBackgroundView
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        let poetry = poetries[indexPath.row]
        if editingStyle == .delete {
            let alert = UIAlertController(title: "alert.warning".localized, message: "alert.delete.message".localized, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "button.confirm".localized, style: .default, handler: { _ in
                // 删除后不可恢复
                if PoetryDBManager.deletePoetry(byID: poetry.ID) {
                    self.view.showMessage("alert.delete.success".localized(with: poetry.title))
                    // 删除后重新加载commit后的数据
                    self.loadPoeries()
                } else {
                    self.view.showMessage("alert.operation.failed".localized)
                }
            }))
            alert.addAction(UIAlertAction(title: "button.cancel".localized, style: .cancel, handler: { _ in
                
            }))
            
            // iPad适配：使用popover方式显示
            if let popover = alert.popoverPresentationController {
                let cell = tableView.cellForRow(at: indexPath)
                popover.sourceView = cell ?? self.view
                popover.sourceRect = cell?.bounds ?? CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 点击可查看完整诗词信息
        let poetry = poetries[indexPath.row]
        if let detailC = storyboard?.instantiateViewController(withIdentifier: "detail") {
            (detailC as! PoetryDetailViewController).poetry = poetry
            self.show(detailC, sender: nil)
        }
    }

}
