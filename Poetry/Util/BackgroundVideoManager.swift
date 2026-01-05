//
//  BackgroundVideoManager.swift
//  Poetry
//
//  Created for shared background video management.
//

import UIKit
import AVFoundation

class BackgroundVideoManager {
    static let shared = BackgroundVideoManager()
    
    private var videoView: BackgroundVideoView?
    private var isPlaying: Bool = false
    
    private init() {}
    
    // 获取或创建背景视频视图
    func getVideoView() -> BackgroundVideoView {
        if videoView == nil {
            videoView = BackgroundVideoView()
        }
        return videoView!
    }
    
    // 将视频视图添加到指定视图
    func addToView(_ parentView: UIView) {
        let videoView = getVideoView()
        
        // 如果已经在其他视图中，先移除（不暂停，保持播放状态）
        if let oldSuperview = videoView.superview, oldSuperview != parentView {
            videoView.removeFromSuperview()
        }
        
        // 如果已经在当前视图中，不需要重复添加
        if videoView.superview == parentView {
            return
        }
        
        // 添加到新视图
        videoView.translatesAutoresizingMaskIntoConstraints = false
        parentView.insertSubview(videoView, at: 0)
        
        NSLayoutConstraint.activate([
            videoView.topAnchor.constraint(equalTo: parentView.topAnchor),
            videoView.leadingAnchor.constraint(equalTo: parentView.leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: parentView.trailingAnchor),
            videoView.bottomAnchor.constraint(equalTo: parentView.bottomAnchor)
        ])
        
        // 确保视频视图可见
        videoView.isHidden = false
    }
    
    // 从视图中移除视频（可选，用于完全清理）
    func removeFromView() {
        videoView?.removeFromSuperview()
        pause()
    }
    
    // 开始播放
    func play() {
        if !isPlaying {
            videoView?.play()
            isPlaying = true
        }
    }
    
    // 暂停播放（记住位置）
    func pause() {
        videoView?.pause()
        isPlaying = false
    }
    
    // 恢复播放
    func resume() {
        // 确保视频视图可见
        videoView?.isHidden = false
        videoView?.resume()
        isPlaying = true
    }
    
    // 停止播放
    func stop() {
        videoView?.stop()
        isPlaying = false
    }
}

