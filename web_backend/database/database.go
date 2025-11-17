package database

import (
	"database/sql"
	"time"

	_ "modernc.org/sqlite"
)

type Record struct {
	ID             int       `json:"id"`
	OccurredAt     time.Time `json:"occurredAt"`
	DurationMinutes int      `json:"durationMinutes"`
	Note           string    `json:"note"`
	UpdatedAt      time.Time `json:"updatedAt"`
}

type DB struct {
	*sql.DB
}

func NewDB(dbPath string) (*DB, error) {
	db, err := sql.Open("sqlite", dbPath+"?_pragma=foreign_keys(1)")
	if err != nil {
		return nil, err
	}

	if err := db.Ping(); err != nil {
		return nil, err
	}

	// 创建表
	if err := createTables(db); err != nil {
		return nil, err
	}

	return &DB{db}, nil
}

func createTables(db *sql.DB) error {
	query := `
	CREATE TABLE IF NOT EXISTS records (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		occurred_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
		duration_minutes INTEGER NOT NULL DEFAULT 1,
		note TEXT NOT NULL DEFAULT '',
		updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
	);
	
	CREATE INDEX IF NOT EXISTS idx_occurred_at ON records(occurred_at);
	CREATE INDEX IF NOT EXISTS idx_updated_at ON records(updated_at);
	`
	_, err := db.Exec(query)
	return err
}

func (db *DB) InsertRecord(r *Record) (int64, error) {
	query := `
	INSERT INTO records (occurred_at, duration_minutes, note, updated_at)
	VALUES (?, ?, ?, ?)
	`
	result, err := db.Exec(query, r.OccurredAt, r.DurationMinutes, r.Note, r.UpdatedAt)
	if err != nil {
		return 0, err
	}
	return result.LastInsertId()
}

func (db *DB) ListRecords() ([]Record, error) {
	query := `
	SELECT id, occurred_at, duration_minutes, note, updated_at
	FROM records
	ORDER BY updated_at DESC
	`
	rows, err := db.Query(query)
	if err != nil {
		return []Record{}, err
	}
	defer rows.Close()

	// 初始化为空切片，确保返回 [] 而不是 nil
	records := make([]Record, 0)
	for rows.Next() {
		var r Record
		if err := rows.Scan(&r.ID, &r.OccurredAt, &r.DurationMinutes, &r.Note, &r.UpdatedAt); err != nil {
			return []Record{}, err
		}
		records = append(records, r)
	}
	return records, rows.Err()
}

func (db *DB) GetRecordByID(id int) (*Record, error) {
	query := `
	SELECT id, occurred_at, duration_minutes, note, updated_at
	FROM records
	WHERE id = ?
	`
	var r Record
	err := db.QueryRow(query, id).Scan(&r.ID, &r.OccurredAt, &r.DurationMinutes, &r.Note, &r.UpdatedAt)
	if err != nil {
		return nil, err
	}
	return &r, nil
}

func (db *DB) UpdateRecord(r *Record) error {
	query := `
	UPDATE records
	SET occurred_at = ?, duration_minutes = ?, note = ?, updated_at = ?
	WHERE id = ?
	`
	_, err := db.Exec(query, r.OccurredAt, r.DurationMinutes, r.Note, r.UpdatedAt, r.ID)
	return err
}

func (db *DB) DeleteRecordByID(id int) error {
	query := `DELETE FROM records WHERE id = ?`
	_, err := db.Exec(query, id)
	return err
}

func (db *DB) CountRecordsBetween(start, end time.Time) (int, error) {
	query := `
	SELECT COUNT(*) FROM records
	WHERE occurred_at >= ? AND occurred_at <= ?
	`
	var count int
	err := db.QueryRow(query, start, end).Scan(&count)
	return count, err
}

