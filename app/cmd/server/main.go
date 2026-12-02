package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/adamatdevops/meridian-payments-gcp/app/internal/config"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/database"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/health"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/secrets"
)

func main() {
	if err := run(); err != nil {
		slog.Error("server stopped", "error", err)
		os.Exit(1)
	}
}

func run() error {
	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	appConfig, err := config.Load()
	if err != nil {
		return err
	}

	secretClient, err := secrets.NewClient(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = secretClient.Close() }()

	databasePasswordVersion := secrets.VersionName(appConfig.ProjectID, appConfig.DatabasePasswordSecret)
	databasePassword, err := secretClient.Access(ctx, databasePasswordVersion)
	if err != nil {
		return fmt.Errorf("load database password: %w", err)
	}

	databasePool, err := database.NewPool(
		ctx,
		appConfig.InstanceConnectionName,
		appConfig.DatabaseName,
		appConfig.DatabaseUser,
		databasePassword,
	)
	if err != nil {
		return err
	}
	defer func() { _ = databasePool.Close() }()

	mux := http.NewServeMux()
	mux.Handle("GET /health", health.Handler{
		CandidateName: appConfig.CandidateName,
		Commit:        appConfig.Commit,
		Region:        appConfig.Region,
		Database:      databasePool,
		Secrets:       secretClient,
		SecretVersionNames: []string{
			databasePasswordVersion,
			secrets.VersionName(appConfig.ProjectID, appConfig.ThirdPartyTokenSecret),
		},
	})

	server := &http.Server{
		Addr:              ":" + appConfig.Port,
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	serveError := make(chan error, 1)
	go func() {
		slog.Info("server listening", "port", appConfig.Port)
		serveError <- server.ListenAndServe()
	}()

	select {
	case <-ctx.Done():
		shutdownContext, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		return server.Shutdown(shutdownContext)
	case err := <-serveError:
		if errors.Is(err, http.ErrServerClosed) {
			return nil
		}
		return err
	}
}
