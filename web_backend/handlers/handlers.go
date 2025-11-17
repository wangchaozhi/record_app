package handlers

import (
	"fmt"
	"net/http"
	"strconv"
	"time"

	"web_backend/database"

	"github.com/gin-gonic/gin"
)

type Handler struct {
	DB *database.DB
}

func NewHandler(db *database.DB) *Handler {
	return &Handler{DB: db}
}

type CreateRecordRequest struct {
	OccurredAt     string `json:"occurredAt" binding:"required"`
	DurationMinutes int      `json:"durationMinutes" binding:"required,min=1"`
	Note           string    `json:"note"`
}

type UpdateRecordRequest struct {
	OccurredAt     string `json:"occurredAt" binding:"required"`
	DurationMinutes int      `json:"durationMinutes" binding:"required,min=1"`
	Note           string    `json:"note"`
}

// parseTime 解析时间字符串，支持多种格式
func parseTime(timeStr string) (time.Time, error) {
	// 尝试 RFC3339 格式（带时区）
	if t, err := time.Parse(time.RFC3339, timeStr); err == nil {
		return t, nil
	}
	// 尝试 RFC3339Nano 格式
	if t, err := time.Parse(time.RFC3339Nano, timeStr); err == nil {
		return t, nil
	}
	// 尝试 ISO8601 格式（不带时区，假设为 UTC）
	if t, err := time.Parse("2006-01-02T15:04:05.999", timeStr); err == nil {
		return t.UTC(), nil
	}
	// 尝试不带毫秒的格式
	if t, err := time.Parse("2006-01-02T15:04:05", timeStr); err == nil {
		return t.UTC(), nil
	}
	return time.Time{}, fmt.Errorf("unable to parse time: %s", timeStr)
}

// GET /api/records
func (h *Handler) ListRecords(c *gin.Context) {
	records, err := h.DB.ListRecords()
	if err != nil {
		internalError(c, err.Error())
		return
	}
	// 确保返回空数组而不是 null
	if records == nil {
		records = []database.Record{}
	}
	success(c, records)
}

// GET /api/records/:id
func (h *Handler) GetRecord(c *gin.Context) {
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		badRequest(c, "invalid id")
		return
	}

	record, err := h.DB.GetRecordByID(id)
	if err != nil {
		notFound(c, "record not found")
		return
	}
	success(c, record)
}

// POST /api/records
func (h *Handler) CreateRecord(c *gin.Context) {
	var req CreateRecordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		badRequest(c, err.Error())
		return
	}

	occurredAt, err := parseTime(req.OccurredAt)
	if err != nil {
		badRequest(c, err.Error())
		return
	}

	record := &database.Record{
		OccurredAt:     occurredAt,
		DurationMinutes: req.DurationMinutes,
		Note:           req.Note,
		UpdatedAt:      time.Now(),
	}

	id, err := h.DB.InsertRecord(record)
	if err != nil {
		internalError(c, err.Error())
		return
	}

	record.ID = int(id)
	c.JSON(http.StatusCreated, ApiResponse{
		Code: 201,
		Msg:  "created",
		Data: record,
	})
}

// PUT /api/records/:id
func (h *Handler) UpdateRecord(c *gin.Context) {
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		badRequest(c, "invalid id")
		return
	}

	var req UpdateRecordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		badRequest(c, err.Error())
		return
	}

	occurredAt, err := parseTime(req.OccurredAt)
	if err != nil {
		badRequest(c, err.Error())
		return
	}

	record := &database.Record{
		ID:             id,
		OccurredAt:     occurredAt,
		DurationMinutes: req.DurationMinutes,
		Note:           req.Note,
		UpdatedAt:      time.Now(),
	}

	if err := h.DB.UpdateRecord(record); err != nil {
		internalError(c, err.Error())
		return
	}

	success(c, record)
}

// DELETE /api/records/:id
func (h *Handler) DeleteRecord(c *gin.Context) {
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		badRequest(c, "invalid id")
		return
	}

	if err := h.DB.DeleteRecordByID(id); err != nil {
		internalError(c, err.Error())
		return
	}

	successMsg(c, "deleted")
}

// GET /api/stats?start=2025-01-01T00:00:00Z&end=2025-12-31T23:59:59Z
func (h *Handler) GetStats(c *gin.Context) {
	startStr := c.Query("start")
	endStr := c.Query("end")

	if startStr == "" || endStr == "" {
		badRequest(c, "start and end parameters are required")
		return
	}

	start, err := time.Parse(time.RFC3339, startStr)
	if err != nil {
		badRequest(c, "invalid start time format (use RFC3339)")
		return
	}

	end, err := time.Parse(time.RFC3339, endStr)
	if err != nil {
		badRequest(c, "invalid end time format (use RFC3339)")
		return
	}

	count, err := h.DB.CountRecordsBetween(start, end)
	if err != nil {
		internalError(c, err.Error())
		return
	}

	success(c, gin.H{"count": count})
}

