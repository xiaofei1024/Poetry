//
//  WebViewController.swift
//  Poetry
//
//  Created for web content display.
//

import UIKit
import WebKit

class WebViewController: UIViewController {
    
    var urlString: String?
    private var webView: WKWebView!
    private var backButton: UIBarButtonItem!
    private var closeButton: UIBarButtonItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupWebView()
        setupNavigationBar()
        loadURL()
    }
    
    func setupWebView() {
        let configuration = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        view.backgroundColor = UIColor(patternImage: UIImage(named: "poetry_background")!)
    }
    
    func setupNavigationBar() {
        // 返回按钮
        backButton = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(goBack)
        )
        
        // 关闭按钮
        closeButton = UIBarButtonItem(
            title: "button.close".localized,
            style: .plain,
            target: self,
            action: #selector(close)
        )
        
        navigationItem.leftBarButtonItems = [backButton, closeButton]
    }
    
    func loadURL() {
        guard let urlString = urlString else {
            return
        }
        
        // 处理邮件链接
        if urlString.hasPrefix("mailto:") {
            if let url = URL(string: urlString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
            navigationController?.popViewController(animated: true)
            return
        }
        
        guard let url = URL(string: urlString) else {
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
        
        // 显示加载指示器
        showLoadingIndicator()
    }
    
    @objc func goBack() {
        if webView.canGoBack {
            webView.goBack()
        } else {
            close()
        }
    }
    
    @objc func close() {
        navigationController?.popViewController(animated: true)
    }
    
    func showLoadingIndicator() {
        // 可以在这里添加加载指示器
    }
    
    func hideLoadingIndicator() {
        // 隐藏加载指示器
    }
}

extension WebViewController: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        // 页面开始加载
        print("webView:didStartProvisionalNavigation")
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // 页面加载完成
        print("webView:didFinish")
        
        hideLoadingIndicator()
        
        // 更新标题
        if let title = webView.title, !title.isEmpty {
            self.title = title
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        // 页面加载失败
        hideLoadingIndicator()
        
        // 显示错误提示
        let alert = UIAlertController(
            title: "alert.warning".localized,
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "button.confirm".localized, style: .default))
        present(alert, animated: true)
    }
    
}

