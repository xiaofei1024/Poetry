#!/bin/bash

# 诗词鉴赏网站部署脚本
# 部署到: root@8.138.44.149:/www/wwwroot/poetry.callwire.online

set -e  # 遇到错误立即退出

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置信息
SERVER_USER="root"
SERVER_HOST="8.138.44.149"
SERVER_PATH="/www/wwwroot/poetry.callwire.online"
LOCAL_BUILD_DIR="build"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  诗词鉴赏网站部署脚本${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 检查是否在项目根目录
if [ ! -f "package.json" ]; then
    echo -e "${RED}错误: 请在项目根目录运行此脚本${NC}"
    exit 1
fi

# 检查node_modules是否存在
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}警告: node_modules 不存在，正在安装依赖...${NC}"
    npm install
fi

# 构建项目
echo -e "${GREEN}[1/4] 正在构建项目...${NC}"
npm run build

if [ ! -d "$LOCAL_BUILD_DIR" ]; then
    echo -e "${RED}错误: 构建失败，build 目录不存在${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 构建完成${NC}"
echo ""

# 提示输入密码
echo -e "${YELLOW}[2/4] 请输入服务器密码:${NC}"
read -s SERVER_PASSWORD
echo ""

# 检查是否安装了sshpass
if ! command -v sshpass &> /dev/null; then
    echo -e "${YELLOW}检测到未安装 sshpass，将使用交互式密码输入${NC}"
    echo -e "${YELLOW}提示: 可以安装 sshpass 以实现非交互式部署${NC}"
    echo -e "${YELLOW}      macOS: brew install hudochenkov/sshpass/sshpass${NC}"
    echo ""
    USE_SSHPASS=false
else
    USE_SSHPASS=true
fi

# 测试SSH连接
echo -e "${GREEN}[3/4] 正在测试服务器连接...${NC}"
if [ "$USE_SSHPASS" = true ]; then
    if sshpass -p "$SERVER_PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 "$SERVER_USER@$SERVER_HOST" "echo '连接成功'" &> /dev/null; then
        echo -e "${GREEN}✓ 服务器连接成功${NC}"
    else
        echo -e "${RED}错误: 无法连接到服务器，请检查:${NC}"
        echo -e "${RED}  1. 服务器地址是否正确${NC}"
        echo -e "${RED}  2. 密码是否正确${NC}"
        echo -e "${RED}  3. 网络连接是否正常${NC}"
        exit 1
    fi
else
    # 使用交互式SSH
    if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 "$SERVER_USER@$SERVER_HOST" "echo '连接成功'" &> /dev/null; then
        echo -e "${GREEN}✓ 服务器连接成功${NC}"
    else
        echo -e "${YELLOW}提示: 如果连接失败，请手动输入密码${NC}"
    fi
fi
echo ""

# 创建服务器目录（如果不存在）
echo -e "${GREEN}[4/4] 正在上传文件到服务器...${NC}"
if [ "$USE_SSHPASS" = true ]; then
    # 使用sshpass上传
    sshpass -p "$SERVER_PASSWORD" ssh "$SERVER_USER@$SERVER_HOST" "mkdir -p $SERVER_PATH" 2>/dev/null || true
    
    # 使用rsync上传（如果可用）
    if command -v rsync &> /dev/null; then
        echo -e "${GREEN}使用 rsync 上传文件...${NC}"
        sshpass -p "$SERVER_PASSWORD" rsync -avz --delete \
            --exclude='.DS_Store' \
            --exclude='*.map' \
            "$LOCAL_BUILD_DIR/" "$SERVER_USER@$SERVER_HOST:$SERVER_PATH/"
    else
        # 使用scp上传
        echo -e "${GREEN}使用 scp 上传文件...${NC}"
        sshpass -p "$SERVER_PASSWORD" scp -r "$LOCAL_BUILD_DIR"/* "$SERVER_USER@$SERVER_HOST:$SERVER_PATH/"
    fi
else
    # 交互式上传
    echo -e "${YELLOW}请手动输入服务器密码进行上传${NC}"
    ssh "$SERVER_USER@$SERVER_HOST" "mkdir -p $SERVER_PATH" 2>/dev/null || true
    
    if command -v rsync &> /dev/null; then
        echo -e "${GREEN}使用 rsync 上传文件...${NC}"
        rsync -avz --delete \
            --exclude='.DS_Store' \
            --exclude='*.map' \
            "$LOCAL_BUILD_DIR/" "$SERVER_USER@$SERVER_HOST:$SERVER_PATH/"
    else
        echo -e "${GREEN}使用 scp 上传文件...${NC}"
        scp -r "$LOCAL_BUILD_DIR"/* "$SERVER_USER@$SERVER_HOST:$SERVER_PATH/"
    fi
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  部署完成！${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "网站地址: ${GREEN}https://poetry.callwire.online${NC}"
echo -e "服务器路径: ${GREEN}$SERVER_PATH${NC}"
echo ""
echo -e "${YELLOW}提示: 如果网站无法访问，请检查:${NC}"
echo -e "  1. Nginx/Apache 配置是否正确"
echo -e "  2. 服务器目录权限是否正确"
echo -e "  3. 防火墙端口是否开放"
echo ""

