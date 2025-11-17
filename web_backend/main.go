package main

import (
	"log"
	"os"

	"web_backend/database"
	"web_backend/handlers"

	"github.com/gin-gonic/gin"
)

func main() {
	// 数据库路径（可配置）
	dbPath := os.Getenv("DB_PATH")
	if dbPath == "" {
		dbPath = "./record_app.sqlite"
	}

	// 初始化数据库
	db, err := database.NewDB(dbPath)
	if err != nil {
		log.Fatal("Failed to initialize database:", err)
	}
	defer db.Close()

	// 初始化处理器
	h := handlers.NewHandler(db)

	// 设置路由
	r := gin.Default()

	// CORS 中间件（允许跨域）
	r.Use(func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Content-Length, Accept-Encoding, X-CSRF-Token, Authorization, accept, origin, Cache-Control, X-Requested-With")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	})

	// API 路由
	api := r.Group("/api")
	{
		api.GET("/records", h.ListRecords)
		api.GET("/records/:id", h.GetRecord)
		api.POST("/records", h.CreateRecord)
		api.PUT("/records/:id", h.UpdateRecord)
		api.DELETE("/records/:id", h.DeleteRecord)
		api.GET("/stats", h.GetStats)
	}

	// 健康检查
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// 启动服务器
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("Server starting on port %s", port)
	log.Printf("Database: %s", dbPath)
	if err := r.Run(":" + port); err != nil {
		log.Fatal("Failed to start server:", err)
	}
}

