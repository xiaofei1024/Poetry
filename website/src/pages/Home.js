import React from 'react';
import '../styles/Home.css';

function Home() {
  return (
    <div className="home">
      <section className="hero">
        <div className="hero-content">
          <h1 className="hero-title">诗词鉴赏</h1>
          <p className="hero-subtitle">传承中华诗词文化，品味古典诗词之美</p>
          <div className="hero-description">
            <p>收录课本中所有古诗词，附有详细注释，</p>
            <p>让您在欣赏诗词的同时，深入理解其文化内涵。</p>
          </div>
        </div>
      </section>

      <section className="features">
        <div className="feature-card">
          <div className="feature-icon">📚</div>
          <h3>内容丰富</h3>
          <p>包含所有课本中的古诗词，涵盖各个朝代经典作品</p>
        </div>
        <div className="feature-card">
          <div className="feature-icon">📖</div>
          <h3>详细注释</h3>
          <p>每首诗词都配有详细注释，帮助理解诗词含义</p>
        </div>
        <div className="feature-card">
          <div className="feature-icon">🎤</div>
          <h3>朗诵功能</h3>
          <p>支持诗词朗诵，让您感受诗词的音韵之美</p>
        </div>
        <div className="feature-card">
          <div className="feature-icon">🎨</div>
          <h3>古风设计</h3>
          <p>精美的古风界面设计，营造沉浸式阅读体验</p>
        </div>
      </section>

      <section className="poetry-showcase">
        <h2 className="section-title">经典诗词</h2>
        <div className="poetry-grid">
          <div className="poetry-item">
            <h3>静夜思</h3>
            <p className="author">李白</p>
            <p className="content">床前明月光，疑是地上霜。<br />举头望明月，低头思故乡。</p>
          </div>
          <div className="poetry-item">
            <h3>春晓</h3>
            <p className="author">孟浩然</p>
            <p className="content">春眠不觉晓，处处闻啼鸟。<br />夜来风雨声，花落知多少。</p>
          </div>
          <div className="poetry-item">
            <h3>登鹳雀楼</h3>
            <p className="author">王之涣</p>
            <p className="content">白日依山尽，黄河入海流。<br />欲穷千里目，更上一层楼。</p>
          </div>
        </div>
      </section>

      <section className="download">
        <div className="download-content">
          <h2>立即下载体验</h2>
          <p>在App Store下载诗词鉴赏应用，随时随地欣赏古典诗词</p>
          <div className="download-buttons">
            <a href="https://apps.apple.com/cn/app/id1200172267" className="download-btn" target="_blank" rel="noopener noreferrer">
              App Store 下载
            </a>
          </div>
        </div>
      </section>
    </div>
  );
}

export default Home;

