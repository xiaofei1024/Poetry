import React from 'react';
import '../styles/Footer.css';

function Footer() {
  return (
    <footer className="footer">
      <div className="footer-container">
        <div className="footer-content">
          <div className="footer-section">
            <h3>联系我们</h3>
            <p>邮箱：<a href="mailto:wood1024@qq.com">wood1024@qq.com</a></p>
            <p>官网：<a href="https://poetry.callwire.online" target="_blank" rel="noopener noreferrer">poetry.callwire.online</a></p>
          </div>
          <div className="footer-section">
            <h3>相关链接</h3>
            <p><a href="/user-agreement">用户协议</a></p>
            <p><a href="/privacy-policy">隐私政策</a></p>
          </div>
          <div className="footer-section">
            <h3>关于我们</h3>
            <p>传承中华诗词文化</p>
            <p>品味古典诗词之美</p>
          </div>
        </div>
        <div className="footer-bottom">
          <p>&copy; 2024 诗词鉴赏. 保留所有权利.</p>
          <p className="icp">
            <a 
              href="https://beian.miit.gov.cn/" 
              target="_blank" 
              rel="noopener noreferrer"
              className="icp-link"
            >
              鄂ICP备2025105368号
            </a>
          </p>
        </div>
      </div>
    </footer>
  );
}

export default Footer;

