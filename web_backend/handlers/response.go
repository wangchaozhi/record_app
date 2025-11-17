package handlers

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

// 统一 API 响应格式
type ApiResponse struct {
	Code int         `json:"code"`
	Msg  string      `json:"msg"`
	Data interface{} `json:"data,omitempty"`
}

// 成功响应
func success(c *gin.Context, data interface{}) {
	c.JSON(http.StatusOK, ApiResponse{
		Code: 200,
		Msg:  "success",
		Data: data,
	})
}

// 成功响应（无数据）
func successMsg(c *gin.Context, msg string) {
	c.JSON(http.StatusOK, ApiResponse{
		Code: 200,
		Msg:  msg,
	})
}

// 错误响应
func errorResponse(c *gin.Context, code int, msg string) {
	c.JSON(code, ApiResponse{
		Code: code,
		Msg:  msg,
	})
}

// 400 错误
func badRequest(c *gin.Context, msg string) {
	errorResponse(c, http.StatusBadRequest, msg)
}

// 404 错误
func notFound(c *gin.Context, msg string) {
	errorResponse(c, http.StatusNotFound, msg)
}

// 500 错误
func internalError(c *gin.Context, msg string) {
	errorResponse(c, http.StatusInternalServerError, msg)
}

