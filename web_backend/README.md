# 健康记录后端 API

使用 Go + SQLite 实现的跨平台健康记录 REST API。

## 功能

- ✅ 健康记录的 CRUD 操作
- ✅ 按时间区间统计记录数量
- ✅ SQLite 数据库（跨平台支持）
- ✅ CORS 支持（允许跨域请求）

## 快速开始

### 1. 安装依赖

```bash
go mod download
```

### 2. 运行服务器

```bash
go run main.go
```

服务器默认运行在 `http://localhost:8080`

### 3. 环境变量（可选）

- `PORT`: 服务器端口（默认 8080）
- `DB_PATH`: SQLite 数据库文件路径（默认 `./record_app.sqlite`）

示例：

```bash
PORT=3000 DB_PATH=./data/records.db go run main.go
```

## API 接口

### 获取所有记录

```http
GET /api/records
```

响应：

```json
[
  {
    "id": 1,
    "occurredAt": "2025-01-15T10:30:00Z",
    "durationMinutes": 30,
    "note": "晨跑",
    "updatedAt": "2025-01-15T10:30:00Z"
  }
]
```

### 获取单条记录

```http
GET /api/records/:id
```

### 创建记录

```http
POST /api/records
Content-Type: application/json

{
  "occurredAt": "2025-01-15T10:30:00Z",
  "durationMinutes": 30,
  "note": "晨跑"
}
```

### 更新记录

```http
PUT /api/records/:id
Content-Type: application/json

{
  "occurredAt": "2025-01-15T10:30:00Z",
  "durationMinutes": 45,
  "note": "晨跑（更新）"
}
```

### 删除记录

```http
DELETE /api/records/:id
```

### 统计记录数量

```http
GET /api/stats?start=2025-01-01T00:00:00Z&end=2025-12-31T23:59:59Z
```

响应：

```json
{
  "count": 42
}
```

### 健康检查

```http
GET /health
```

## 数据库结构

```sql
CREATE TABLE records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  occurred_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  duration_minutes INTEGER NOT NULL DEFAULT 1,
  note TEXT NOT NULL DEFAULT '',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

## 构建

### 构建当前平台

```bash
go build -o record_backend main.go
```

### 交叉编译

```bash
# Linux
GOOS=linux GOARCH=amd64 go build -o record_backend_linux main.go

# Windows
GOOS=windows GOARCH=amd64 go build -o record_backend.exe main.go

# macOS
GOOS=darwin GOARCH=amd64 go build -o record_backend_macos main.go

# ARM64 (如树莓派)
GOOS=linux GOARCH=arm64 go build -o record_backend_arm64 main.go
```

## 技术栈

- **Go 1.21+**
- **Gin** - HTTP Web 框架
- **modernc.org/sqlite** - 纯 Go 实现的 SQLite 驱动（无需 CGO）

## 注意事项

- SQLite 数据库文件会在首次运行时自动创建
- 使用纯 Go 实现的 SQLite，无需 C 编译器，编译更快，交叉编译更简单
- 生产环境建议使用更强大的数据库（如 PostgreSQL）

