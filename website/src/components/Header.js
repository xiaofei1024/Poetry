import React from 'react';
import { Link } from 'react-router-dom';
import '../styles/Header.css';

function Header() {
  return (
    <header className="header">
      <div className="header-container">
        <Link to="/" className="logo">
          <h1>诗词鉴赏</h1>
          <p className="subtitle">传承中华诗词文化</p>
        </Link>
        <nav className="nav">
          <Link to="/" className="nav-link">首页</Link>
          <Link to="/user-agreement" className="nav-link">用户协议</Link>
          <Link to="/privacy-policy" className="nav-link">隐私政策</Link>
        </nav>
      </div>
    </header>
  );
}

export default Header;

