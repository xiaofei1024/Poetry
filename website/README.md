# 诗词鉴赏官方网站

这是"诗词鉴赏"应用的官方网站，采用React构建，具有古风设计风格。

## 功能特性

- 🏠 精美的首页展示
- 📄 用户协议页面
- 🔒 隐私政策页面
- 📱 响应式设计，支持移动端和桌面端
- 🎨 古风设计风格，符合诗词主题

## 技术栈

- React 18
- React Router 6
- CSS3

## 安装和运行

### 安装依赖

```bash
npm install
```

### 开发模式

```bash
npm start
```

应用将在 http://localhost:3000 启动

### 构建生产版本

```bash
npm run build
```

构建文件将生成在 `build` 目录中

## 项目结构

```
poetry-website/
├── public/
│   └── index.html
├── src/
│   ├── components/      # 组件
│   │   ├── Header.js
│   │   └── Footer.js
│   ├── pages/          # 页面
│   │   ├── Home.js
│   │   ├── UserAgreement.js
│   │   └── PrivacyPolicy.js
│   ├── styles/         # 样式文件
│   │   ├── App.css
│   │   ├── Header.css
│   │   ├── Footer.css
│   │   ├── Home.css
│   │   └── ContentPage.css
│   ├── App.js
│   └── index.js
└── package.json
```

## 部署

网站已配置为部署到 https://poetry.callwire.online

### 使用部署脚本（推荐）

项目提供了自动化部署脚本 `deploy.sh`：

```bash
./deploy.sh
```

**服务器信息：**
- 服务器地址：root@ip
- 部署路径：/www/wwwroot/poetry.callwire.online

### 服务器配置建议

**Nginx 配置示例：**
```nginx
server {
    listen 80;
    server_name poetry.callwire.online;
    
    root /www/wwwroot/poetry.callwire.online;
    index index.html;
    
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```


## 联系方式

- 邮箱：wood1024@qq.com
- 官网：https://poetry.callwire.online
- 备案号：鄂ICP备2025105368号

