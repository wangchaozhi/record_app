# 健康记录应用

一个使用 Flutter + Go 开发的健康记录应用，支持移动端和桌面端。

## 项目结构

- `lib/` - Flutter 前端代码
- `web_backend/` - Go 后端 API 服务

## 快速开始

### 1. 启动后端服务

```bash
cd web_backend
go run main.go
```

后端服务默认运行在 `http://localhost:8080`

### 2. 配置 Flutter 应用

根据你的运行环境设置 API 地址：

**Android 模拟器：**
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

**iOS 模拟器：**
```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

**真机（需要替换为你的电脑 IP）：**
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8080
```

### 3. 运行 Flutter 应用

```bash
flutter pub get
flutter run
```

## 功能特性

- ✅ 健康记录的增删改查
- ✅ 按年/月/周统计运动次数
- ✅ 左滑删除记录
- ✅ 支持自定义日期、时间、持续时长和备注
- ✅ 跨平台支持（Android、iOS、macOS、Windows、Linux）

## 技术栈

### 前端
- Flutter - 跨平台 UI 框架
- HTTP - REST API 客户端

### 后端
- Go - 后端语言
- Gin - HTTP Web 框架
- SQLite (纯 Go 实现) - 数据库

## 开发说明

### 修改 API 地址

编辑 `lib/config/api_config.dart` 文件，或通过编译时环境变量设置：

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

### 后端 API 文档

详见 `web_backend/README.md`

## 打包部署

### 打包 Web 版本

1. **构建 Web 应用**：
```bash
# 开发版本（包含调试信息，体积较大）
flutter build web

# 发布版本（优化后，体积较小，推荐）
flutter build web --release

# 指定 API 地址
flutter build web --release --dart-define=API_BASE_URL=https://api.example.com
```

2. **构建产物位置**：
构建完成后，文件在 `build/web/` 目录下

3. **本地测试构建产物**：
```bash
cd build/web
# 使用 Python
python3 -m http.server 8000

# 或使用 Node.js
npx serve

# 或使用其他静态文件服务器
```

4. **部署到服务器**：
将 `build/web/` 目录下的所有文件上传到你的 Web 服务器（如 Nginx、Apache、CDN 等）

### 打包 Android APK

```bash
# 调试版本
flutter build apk --debug

# 发布版本
flutter build apk --release

# 指定 API 地址
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
```

### 打包 iOS

```bash
# 需要 macOS 和 Xcode
flutter build ios --release
```

### 打包桌面应用

```bash
# macOS
flutter build macos --release

# Windows
flutter build windows --release

# Linux
flutter build linux --release
```
