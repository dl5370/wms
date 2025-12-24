# WMS 仓库管理系统 - 快速启动指南

## 🚀 一键启动（推荐）

### Windows 用户

```bash
# 双击运行或在命令行执行
start.bat
```

### Linux/Mac 用户

```bash
# 添加执行权限（首次）
chmod +x start.sh

# 运行启动脚本
./start.sh
```

### 启动后

- **后端服务**: http://localhost:8080
- **前端界面**: http://localhost:5173

会自动打开两个命令行窗口显示服务日志。

---

## 🛑 停止服务

### Windows

```bash
# 双击运行
stop.bat
```

### Linux/Mac

在启动的命令行窗口中按 `Ctrl + C`

---

## 📋 手动启动（分步）

### 前提条件

1. MySQL 服务已启动
2. Node.js 已安装 (推荐 16+)
3. Java 已安装 (JDK 17)

### 启动后端

```bash
mvnw.cmd spring-boot:run
```

### 启动前端

```bash
cd src/main/resources/static
npm install  # 首次需要
npm run dev
```

访问 http://localhost:5173

---

## 🎯 使用流程

1. 运行 `start.bat` 启动系统
2. 打开浏览器访问 http://localhost:5173
3. 开始使用（已有5个测试商品）

**祝您使用愉快！** 🎊
