//
//  AboutViewController.swift
//  Poetry
//
//  Created by 伍腾飞 on 2017/6/20.
//  Copyright © 2017年 wtf. All rights reserved.
//

import UIKit

class AboutViewController: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // 设置本地化标题
        self.title = "nav.about".localized
        
        // 设置背景
        view.backgroundColor = UIColor(patternImage: UIImage(named: "poetry_background")!)
        scrollView.backgroundColor = UIColor.clear
        contentView.backgroundColor = UIColor.clear
        
        // 创建UI
        setupUI()
    }
    
    func setupUI() {
        var lastView: UIView?
        
        // iPad适配：根据设备类型调整间距
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let padding: CGFloat = isIPad ? 60 : 20
        let cardSpacing: CGFloat = isIPad ? 24 : 16
        
        // 顶部间距
        let topSpacer = UIView()
        topSpacer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(topSpacer)
        NSLayoutConstraint.activate([
            topSpacer.topAnchor.constraint(equalTo: contentView.topAnchor),
            topSpacer.heightAnchor.constraint(equalToConstant: 20)
        ])
        lastView = topSpacer
        
        // 应用信息卡片
        let appCard = createAppInfoCard()
        contentView.addSubview(appCard)
        NSLayoutConstraint.activate([
            appCard.topAnchor.constraint(equalTo: lastView!.bottomAnchor, constant: cardSpacing),
            appCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            appCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding)
        ])
        lastView = appCard
        
        // 联系信息卡片
        let contactCard = createContactCard()
        contentView.addSubview(contactCard)
        NSLayoutConstraint.activate([
            contactCard.topAnchor.constraint(equalTo: lastView!.bottomAnchor, constant: cardSpacing),
            contactCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            contactCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding)
        ])
        lastView = contactCard
        
        // 法律信息卡片
        let legalCard = createLegalCard()
        contentView.addSubview(legalCard)
        NSLayoutConstraint.activate([
            legalCard.topAnchor.constraint(equalTo: lastView!.bottomAnchor, constant: cardSpacing),
            legalCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            legalCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding)
        ])
        lastView = legalCard
        
        // 备案信息
        let icpView = createICPView()
        contentView.addSubview(icpView)
        NSLayoutConstraint.activate([
            icpView.topAnchor.constraint(equalTo: lastView!.bottomAnchor, constant: cardSpacing),
            icpView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            icpView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding)
        ])
        lastView = icpView
        
        // 版权信息
        let copyrightLabel = UILabel()
        copyrightLabel.text = "about.copyright".localized
        copyrightLabel.font = UIFont.systemFont(ofSize: 12)
        copyrightLabel.textColor = UIColor.darkGray
        copyrightLabel.textAlignment = .center
        copyrightLabel.numberOfLines = 0
        copyrightLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(copyrightLabel)
        NSLayoutConstraint.activate([
            copyrightLabel.topAnchor.constraint(equalTo: lastView!.bottomAnchor, constant: 24),
            copyrightLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            copyrightLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            copyrightLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
        
        // 延迟更新ContentView高度，确保布局完成
        DispatchQueue.main.async {
            self.view.layoutIfNeeded()
            let contentHeight = copyrightLabel.frame.maxY + 20
            if let heightConstraint = self.contentView.constraints.first(where: { $0.identifier == "CNT-HEIGHT" }) {
                heightConstraint.constant = max(contentHeight, self.scrollView.frame.height)
            }
        }
    }
    
    func createAppInfoCard() -> UIView {
        let card = createCardView()
        
        // iPad适配：字体大小
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        // 应用名称
        let nameLabel = UILabel()
        nameLabel.text = "about.app.name".localized
        nameLabel.font = UIFont.boldSystemFont(ofSize: isIPad ? 28 : 24)
        nameLabel.textColor = UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0)
        nameLabel.textAlignment = .center
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(nameLabel)
        
        // 应用描述
        let descLabel = UILabel()
        descLabel.text = "about.app.description".localized
        descLabel.font = UIFont.systemFont(ofSize: isIPad ? 16 : 14)
        descLabel.textColor = UIColor.darkGray
        descLabel.textAlignment = .center
        descLabel.numberOfLines = 0
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(descLabel)
        
        // 版本信息
        let versionLabel = UILabel()
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            versionLabel.text = "\( "about.version".localized ) \(version) (\(build))"
        } else {
            versionLabel.text = "about.version".localized
        }
        versionLabel.font = UIFont.systemFont(ofSize: 12)
        versionLabel.textColor = UIColor.gray
        versionLabel.textAlignment = .center
        versionLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(versionLabel)
        
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            nameLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            
            descLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 12),
            descLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            descLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            
            versionLabel.topAnchor.constraint(equalTo: descLabel.bottomAnchor, constant: 16),
            versionLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            versionLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            versionLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24)
        ])
        
        return card
    }
    
    func createContactCard() -> UIView {
        let card = createCardView()
        
        // iPad适配：字体大小
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        // 标题
        let titleLabel = UILabel()
        titleLabel.text = "about.contact".localized
        titleLabel.font = UIFont.boldSystemFont(ofSize: isIPad ? 20 : 18)
        titleLabel.textColor = UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        // 邮箱
        let emailURL = "mailto:wood1024@qq.com"
        let emailContainer = createInfoRow(icon: "✉️", title: "about.email".localized, value: "about.contact.email".localized, isLink: true, url: emailURL)
        card.addSubview(emailContainer)
        
        // 官网
        let websiteURL = "https://poetry.callwire.online"
        let websiteContainer = createInfoRow(icon: "🌐", title: "about.website".localized, value: "about.contact.website".localized, isLink: true, url: websiteURL)
        card.addSubview(websiteContainer)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            
            emailContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            emailContainer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            emailContainer.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            
            websiteContainer.topAnchor.constraint(equalTo: emailContainer.bottomAnchor, constant: 12),
            websiteContainer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            websiteContainer.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            websiteContainer.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    func createLegalCard() -> UIView {
        let card = createCardView()
        
        // iPad适配：字体大小
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        // 标题
        let titleLabel = UILabel()
        titleLabel.text = "about.legal".localized
        titleLabel.font = UIFont.boldSystemFont(ofSize: isIPad ? 20 : 18)
        titleLabel.textColor = UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        // 用户协议
        let agreementURL = "https://poetry.callwire.online/user-agreement"
        let agreementRow = createLinkRow(title: "about.user.agreement".localized, url: agreementURL)
        card.addSubview(agreementRow)
        
        // 隐私政策
        let privacyURL = "https://poetry.callwire.online/privacy-policy"
        let privacyRow = createLinkRow(title: "about.privacy.policy".localized, url: privacyURL)
        card.addSubview(privacyRow)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            
            agreementRow.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            agreementRow.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            agreementRow.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            agreementRow.heightAnchor.constraint(equalToConstant: 44),
            
            privacyRow.topAnchor.constraint(equalTo: agreementRow.bottomAnchor, constant: 8),
            privacyRow.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            privacyRow.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            privacyRow.heightAnchor.constraint(equalToConstant: 44),
            privacyRow.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    func createICPView() -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor.clear
        
        let icpLabel = UILabel()
        icpLabel.text = "about.icp".localized + "："
        icpLabel.font = UIFont.systemFont(ofSize: 12)
        icpLabel.textColor = UIColor.darkGray
        icpLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(icpLabel)
        
        let icpLink = UIButton(type: .system)
        icpLink.setTitle("about.icp.number".localized, for: .normal)
        icpLink.titleLabel?.font = UIFont.systemFont(ofSize: 12)
        icpLink.setTitleColor(UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0), for: .normal)
        icpLink.addTarget(self, action: #selector(openICP), for: .touchUpInside)
        icpLink.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(icpLink)
        
        NSLayoutConstraint.activate([
            icpLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            icpLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            icpLink.leadingAnchor.constraint(equalTo: icpLabel.trailingAnchor, constant: 4),
            icpLink.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            icpLink.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor),
            
            container.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        return container
    }
    
    func createCardView() -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 0.35)
        
        // iPad适配：更大的圆角
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        card.layer.cornerRadius = isIPad ? 16 : 12
        card.layer.masksToBounds = true
        card.translatesAutoresizingMaskIntoConstraints = false
        return card
    }
    
    func createInfoRow(icon: String, title: String, value: String, isLink: Bool, url: String?) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 20)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(iconLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 14)
        titleLabel.textColor = UIColor.darkGray
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)
        
        if isLink, let urlString = url {
            let valueButton = UIButton(type: .system)
            valueButton.setTitle(value, for: .normal)
            valueButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
            valueButton.setTitleColor(UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0), for: .normal)
            valueButton.contentHorizontalAlignment = .right
            valueButton.addTarget(self, action: #selector(openURL(_:)), for: .touchUpInside)
            let tag = abs(urlString.hash)
            valueButton.tag = tag
            urlMap[tag] = urlString
            valueButton.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(valueButton)
            
            NSLayoutConstraint.activate([
                iconLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                iconLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                iconLabel.widthAnchor.constraint(equalToConstant: 30),
                
                titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
                titleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                
                valueButton.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                valueButton.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                valueButton.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
                
                container.heightAnchor.constraint(equalToConstant: 44)
            ])
        } else {
            let valueLabel = UILabel()
            valueLabel.text = value
            valueLabel.font = UIFont.systemFont(ofSize: 14)
            valueLabel.textColor = UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0)
            valueLabel.textAlignment = .right
            valueLabel.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(valueLabel)
            
            NSLayoutConstraint.activate([
                iconLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                iconLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                iconLabel.widthAnchor.constraint(equalToConstant: 30),
                
                titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
                titleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                
                valueLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                valueLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
                
                container.heightAnchor.constraint(equalToConstant: 44)
            ])
        }
        
        return container
    }
    
    func createLinkRow(title: String, url: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor.clear
        
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        button.setTitleColor(UIColor(red: 0.31, green: 0.34, blue: 0.34, alpha: 1.0), for: .normal)
        button.contentHorizontalAlignment = .left
        button.addTarget(self, action: #selector(openURL(_:)), for: .touchUpInside)
        let tag = abs(url.hash)
        button.tag = tag
        urlMap[tag] = url
        button.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(button)
        
        let arrowLabel = UILabel()
        arrowLabel.text = "›"
        arrowLabel.font = UIFont.systemFont(ofSize: 20)
        arrowLabel.textColor = UIColor.gray
        arrowLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(arrowLabel)
        
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            button.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            button.trailingAnchor.constraint(equalTo: arrowLabel.leadingAnchor, constant: -8),
            
            arrowLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            arrowLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            arrowLabel.widthAnchor.constraint(equalToConstant: 20)
        ])
        
        return container
    }
    
    // 存储URL映射
    private var urlMap: [Int: String] = [:]
    
    @objc func openURL(_ sender: UIButton) {
        if let urlString = urlMap[sender.tag] {
            openURLInWebView(urlString: urlString)
        }
    }
    
    @objc func openICP() {
        openURLInWebView(urlString: "https://beian.miit.gov.cn/")
    }
    
    func openURLInWebView(urlString: String) {
        let webViewController = WebViewController()
        webViewController.urlString = urlString
        
        // 使用push方式导航
        navigationController?.pushViewController(webViewController, animated: true)
    }
}
