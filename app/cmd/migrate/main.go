package main

import (
	"context"
	_ "embed"
	"fmt"
	"log/slog"
	"os"
	"os/signal"
	"syscall"

	"github.com/adamatdevops/meridian-payments-gcp/app/internal/config"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/database"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/secrets"
)

//go:embed migration.sql
var migrationSQL string

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	if err := run(ctx); err != nil {
		slog.Error("migration failed", "error", err)
		os.Exit(1)
	}
	stdout := slog.New(slog.NewTextHandler(os.Stdout, nil))
	stdout.Info("migration completed")
}

func run(ctx context.Context) error {
	appConfig, err := config.Load()
	if err != nil {
		return err
	}

	secretClient, err := secrets.NewClient(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = secretClient.Close() }()

	databasePassword, err := secretClient.Access(ctx, secrets.VersionName(appConfig.ProjectID, appConfig.DatabasePasswordSecret))
	if err != nil {
		return fmt.Errorf("load database password: %w", err)
	}

	connection, dialer, err := database.Connect(
		ctx,
		appConfig.InstanceConnectionName,
		appConfig.DatabaseName,
		appConfig.DatabaseUser,
		databasePassword,
	)
	if err != nil {
		return err
	}
	defer func() { _ = dialer.Close() }()
	defer func() { _ = connection.Close(context.Background()) }()

	if _, err := connection.Exec(ctx, migrationSQL); err != nil {
		return fmt.Errorf("execute migration: %w", err)
	}
	return nil
}
