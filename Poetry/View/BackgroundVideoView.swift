//
//  BackgroundVideoView.swift
//  Poetry
//
//  Created for background video animation.
//

import UIKit
import AVFoundation

class BackgroundVideoView: UIView {
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?
    private var savedTime: CMTime = CMTime.zero
    private var isPaused: Bool = false
    private var playerItem: AVPlayerItem?
    private var timeObserver: Any?
    
    // 视频资源名称
    private var portraitVideoName: String
    private var landscapeVideoName: String
    
    // 蒙版视图
    private var overlayView: UIView!
    
    // 初始化
    init(portraitVideoName: String = "poetry_media_portrait", landscapeVideoName: String = "poetry_media_landscape") {
        self.portraitVideoName = portraitVideoName
        self.landscapeVideoName = landscapeVideoName
        super.init(frame: .zero)
        setupOverlay()
    }
    
    required init?(coder: NSCoder) {
        self.portraitVideoName = "poetry_media_portrait"
        self.landscapeVideoName = "poetry_media_landscape"
        super.init(coder: coder)
        setupOverlay()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupOverlay()
    }
    
    private func setupOverlay() {
        // 创建渐变蒙版（顶部和底部稍暗，中间更亮，让视频更突出）
        overlayView = UIView()
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(overlayView)
        
        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        // 使用渐变图层代替纯色蒙版（更淡，突出诗词内容）
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.35).cgColor,  // 顶部稍暗（保护导航栏）
            UIColor.black.withAlphaComponent(0.25).cgColor,  // 中间较亮（诗词区域，但仍需足够暗以突出文字）
            UIColor.black.withAlphaComponent(0.30).cgColor   // 底部稍暗
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        gradientLayer.name = "gradientOverlay" // 添加标识，方便后续查找
        
        // 在layoutSubviews中设置frame
        overlayView.layer.insertSublayer(gradientLayer, at: 0)
        
        // 监听bounds变化，更新渐变图层大小
        overlayView.addObserver(self, forKeyPath: "bounds", options: [.new], context: nil)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 确保图层大小与视图一致，防止黑屏
        if let layer = playerLayer {
            layer.frame = bounds
            // 如果图层不可见，重新显示
            if layer.isHidden {
                layer.isHidden = false
            }
        }
        
        // 更新渐变蒙版图层大小
        if let gradientLayer = overlayView.layer.sublayers?.first(where: { $0.name == "gradientOverlay" }) as? CAGradientLayer {
            gradientLayer.frame = overlayView.bounds
        }
        
        // 确保视图本身可见
        if isHidden {
            isHidden = false
        }
    }
    
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        // 如果从父视图移除，暂停播放但保留资源（以便后续复用）
        // 注意：不要在这里暂停，让Manager统一管理
    }
    
    // 开始播放
    func play() {
        guard player == nil else {
            // 如果已经创建，恢复播放
            if isPaused {
                resume()
            }
            return
        }
        
        setupPlayer()
        player?.play()
        isPaused = false
    }
    
    // 暂停播放（记住位置）
    func pause() {
        guard let player = player else { return }
        savedTime = player.currentTime()
        player.pause()
        isPaused = true
    }
    
    // 恢复播放
    func resume() {
        guard let player = player else {
            // 如果还没有创建，创建并播放
            play()
            return
        }
        
        if isPaused {
            player.seek(to: savedTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
                self?.player?.play()
                self?.isPaused = false
            }
        } else {
            player.play()
        }
    }
    
    // 停止播放
    func stop() {
        cleanupPlayer()
        savedTime = CMTime.zero
        isPaused = false
    }
    
    // 设置播放器
    private func setupPlayer() {
        // 先清理旧的播放器资源
        cleanupPlayer()
        
        // 判断设备类型和方向
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let videoName = isIPad ? landscapeVideoName : portraitVideoName
        
        // 获取视频文件路径
        var videoPath: String?
        
        // 先尝试从Resource目录查找
        if let path = Bundle.main.path(forResource: videoName, ofType: "mp4", inDirectory: "Resource") {
            videoPath = path
        } else if let path = Bundle.main.path(forResource: videoName, ofType: "mp4") {
            // 如果找不到，尝试从主bundle查找
            videoPath = path
        }
        
        guard let path = videoPath else {
            print("BackgroundVideoView: 找不到视频文件 \(videoName).mp4")
            return
        }
        
        let videoURL = URL(fileURLWithPath: path)
        
        // 创建播放项
        let item = AVPlayerItem(url: videoURL)
        playerItem = item
        
        // 监听播放项状态
        item.addObserver(self, forKeyPath: "status", options: [.new], context: nil)
        
        // 监听播放完成（作为备用，AVPlayerLooper应该会自动循环）
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemDidReachEnd),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
        
        // 创建播放器队列（用于循环播放）
        let queuePlayer = AVQueuePlayer(playerItem: item)
        
        // 创建循环播放器（自动循环）
        playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: item)
        
        player = queuePlayer
        
        // 创建播放器图层
        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill // 填充整个视图，保持比例
        layer.frame = bounds
        playerLayer = layer
        
        // 将图层添加到视图最底层
        self.layer.insertSublayer(layer, at: 0)
        
        // 如果有保存的播放位置，跳转到该位置
        if savedTime != CMTime.zero {
            queuePlayer.seek(to: savedTime, toleranceBefore: .zero, toleranceAfter: .zero)
        }
        
        // 监听应用状态变化
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        
        // 监听播放状态，防止黑屏
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = queuePlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            // 确保播放器在播放，防止黑屏
            if let player = self?.player, player.rate == 0 && !(self?.isPaused ?? false) {
                player.play()
            }
        }
    }
    
    // 清理播放器资源
    private func cleanupPlayer() {
        // 移除时间观察者
        if let observer = timeObserver, let player = player {
            player.removeTimeObserver(observer)
            timeObserver = nil
        }
        
        // 移除播放项观察者
        playerItem?.removeObserver(self, forKeyPath: "status")
        
        // 移除蒙版bounds观察者
        overlayView?.removeObserver(self, forKeyPath: "bounds")
        
        // 移除通知观察者
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
        
        // 停止播放
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        
        // 释放循环播放器
        playerLooper?.disableLooping()
        playerLooper = nil
        
        // 移除图层
        playerLayer?.removeFromSuperlayer()
        playerLayer = nil
        
        // 清空引用
        player = nil
        playerItem = nil
    }
    
    // 播放完成回调（备用循环机制）
    @objc private func playerItemDidReachEnd(_ notification: Notification) {
        // AVPlayerLooper应该已经处理了循环，但这里作为备用
        guard let player = player else { return }
        player.seek(to: .zero)
        if !isPaused {
            player.play()
        }
    }
    
    // 观察播放项状态和蒙版bounds
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "status" {
            if let item = object as? AVPlayerItem {
                switch item.status {
                case .readyToPlay:
                    print("BackgroundVideoView: 视频准备就绪")
                    // 确保开始播放
                    if !isPaused {
                        player?.play()
                    }
                case .failed:
                    print("BackgroundVideoView: 视频加载失败: \(item.error?.localizedDescription ?? "未知错误")")
                case .unknown:
                    print("BackgroundVideoView: 视频状态未知")
                @unknown default:
                    break
                }
            }
        } else if keyPath == "bounds" {
            // 更新渐变图层大小
            if let overlay = object as? UIView {
                if let gradientLayer = overlay.layer.sublayers?.first(where: { $0.name == "gradientOverlay" }) as? CAGradientLayer {
                    gradientLayer.frame = overlay.bounds
                }
            }
        } else {
            // 调用父类方法处理其他观察
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    @objc private func applicationWillResignActive() {
        pause()
    }
    
    @objc private func applicationDidBecomeActive() {
        resume()
    }
    
    deinit {
        // 移除所有通知观察者
        NotificationCenter.default.removeObserver(self)
        // 清理播放器资源
        cleanupPlayer()
    }
    
    // 设置蒙版透明度（可选，如果使用渐变则更新渐变颜色）
    func setOverlayAlpha(_ alpha: CGFloat) {
        if let gradientLayer = overlayView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.colors = [
                UIColor.black.withAlphaComponent(alpha * 1.3).cgColor,
                UIColor.black.withAlphaComponent(alpha * 0.7).cgColor,
                UIColor.black.withAlphaComponent(alpha * 1.1).cgColor
            ]
        } else {
            overlayView.backgroundColor = UIColor.black.withAlphaComponent(alpha)
        }
    }
}

