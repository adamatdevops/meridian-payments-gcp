package health

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"time"

	"github.com/adamatdevops/meridian-payments-gcp/app/internal/database"
	"github.com/adamatdevops/meridian-payments-gcp/app/internal/secrets"
)

type Handler struct {
	CandidateName      string
	Commit             string
	Region             string
	Database           database.Checker
	Secrets            secrets.Accessor
	SecretVersionNames []string
	Timeout            time.Duration
}

type response struct {
	Candidate string `json:"candidate"`
	Commit    string `json:"commit"`
	Region    string `json:"region"`
	Database  string `json:"db"`
	Secret    string `json:"secret"`
}

func (handler Handler) ServeHTTP(writer http.ResponseWriter, request *http.Request) {
	if request.Method != http.MethodGet {
		writer.Header().Set("Allow", http.MethodGet)
		http.Error(writer, "method not allowed", http.StatusMethodNotAllowed)
		return
	}

	timeout := handler.Timeout
	if timeout == 0 {
		timeout = 5 * time.Second
	}
	ctx, cancel := context.WithTimeout(request.Context(), timeout)
	defer cancel()

	databaseStatus := "ok"
	if err := handler.Database.Check(ctx); err != nil {
		databaseStatus = "error"
		slog.ErrorContext(ctx, "database health check failed", "error", err)
	}

	secretStatus := "ok"
	for _, versionName := range handler.SecretVersionNames {
		if _, err := handler.Secrets.Access(ctx, versionName); err != nil {
			secretStatus = "error"
			slog.ErrorContext(ctx, "secret health check failed", "error", err)
			break
		}
	}

	statusCode := http.StatusOK
	if databaseStatus != "ok" || secretStatus != "ok" {
		statusCode = http.StatusServiceUnavailable
	}

	writer.Header().Set("Content-Type", "application/json")
	writer.WriteHeader(statusCode)
	if err := json.NewEncoder(writer).Encode(response{
		Candidate: handler.CandidateName,
		Commit:    handler.Commit,
		Region:    handler.Region,
		Database:  databaseStatus,
		Secret:    secretStatus,
	}); err != nil {
		slog.ErrorContext(ctx, "encode health response", "error", err)
	}
}
