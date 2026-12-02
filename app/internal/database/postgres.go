package database

import (
	"context"
	"fmt"
	"net"

	"cloud.google.com/go/cloudsqlconn"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type Checker interface {
	Check(context.Context) error
}

type Pool struct {
	pool   *pgxpool.Pool
	dialer *cloudsqlconn.Dialer
}

func NewPool(ctx context.Context, instanceConnectionName, databaseName, databaseUser, password string) (*Pool, error) {
	dialer, err := cloudsqlconn.NewDialer(ctx)
	if err != nil {
		return nil, fmt.Errorf("create Cloud SQL dialer: %w", err)
	}

	poolConfig, err := pgxpool.ParseConfig("host=localhost sslmode=disable")
	if err != nil {
		_ = dialer.Close()
		return nil, fmt.Errorf("parse database config: %w", err)
	}
	poolConfig.ConnConfig.User = databaseUser
	poolConfig.ConnConfig.Password = password
	poolConfig.ConnConfig.Database = databaseName

	poolConfig.ConnConfig.DialFunc = func(ctx context.Context, _, _ string) (net.Conn, error) {
		return dialer.Dial(ctx, instanceConnectionName, cloudsqlconn.WithPrivateIP())
	}
	poolConfig.MaxConns = 4
	poolConfig.MinConns = 0

	pool, err := pgxpool.NewWithConfig(ctx, poolConfig)
	if err != nil {
		_ = dialer.Close()
		return nil, fmt.Errorf("create database pool: %w", err)
	}

	return &Pool{pool: pool, dialer: dialer}, nil
}

func (pool *Pool) Check(ctx context.Context) error {
	var value int
	if err := pool.pool.QueryRow(ctx, "SELECT 1").Scan(&value); err != nil {
		return fmt.Errorf("execute health query: %w", err)
	}
	if value != 1 {
		return fmt.Errorf("unexpected health query result")
	}
	return nil
}

func (pool *Pool) Close() error {
	pool.pool.Close()
	return pool.dialer.Close()
}

func Connect(ctx context.Context, instanceConnectionName, databaseName, databaseUser, password string) (*pgx.Conn, *cloudsqlconn.Dialer, error) {
	dialer, err := cloudsqlconn.NewDialer(ctx)
	if err != nil {
		return nil, nil, fmt.Errorf("create Cloud SQL dialer: %w", err)
	}

	connectionConfig, err := pgx.ParseConfig("host=localhost sslmode=disable")
	if err != nil {
		_ = dialer.Close()
		return nil, nil, fmt.Errorf("parse database config: %w", err)
	}
	connectionConfig.User = databaseUser
	connectionConfig.Password = password
	connectionConfig.Database = databaseName
	connectionConfig.DialFunc = func(ctx context.Context, _, _ string) (net.Conn, error) {
		return dialer.Dial(ctx, instanceConnectionName, cloudsqlconn.WithPrivateIP())
	}

	connection, err := pgx.ConnectConfig(ctx, connectionConfig)
	if err != nil {
		_ = dialer.Close()
		return nil, nil, fmt.Errorf("connect to database: %w", err)
	}

	return connection, dialer, nil
}
