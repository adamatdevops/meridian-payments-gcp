package health

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

type databaseStub struct {
	err   error
	calls int
}

func (stub *databaseStub) Check(context.Context) error {
	stub.calls++
	return stub.err
}

type secretStub struct {
	err   error
	calls int
}

func (stub *secretStub) Access(context.Context, string) (string, error) {
	stub.calls++
	if stub.err != nil {
		return "", stub.err
	}
	return "synthetic-value", nil
}

func TestHandlerSuccessContract(t *testing.T) {
	database := &databaseStub{}
	secretAccessor := &secretStub{}
	handler := Handler{
		CandidateName:      "Adam Keinan",
		Commit:             "a1b2c3d",
		Region:             "europe-west1",
		Database:           database,
		Secrets:            secretAccessor,
		SecretVersionNames: []string{"db-password", "third-party-token"},
	}

	recorder := httptest.NewRecorder()
	handler.ServeHTTP(recorder, httptest.NewRequest(http.MethodGet, "/health", nil))

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", recorder.Code, http.StatusOK)
	}

	var body map[string]string
	if err := json.Unmarshal(recorder.Body.Bytes(), &body); err != nil {
		t.Fatalf("decode response: %v", err)
	}
	want := map[string]string{
		"candidate": "Adam Keinan",
		"commit":    "a1b2c3d",
		"region":    "europe-west1",
		"db":        "ok",
		"secret":    "ok",
	}
	if len(body) != len(want) {
		t.Fatalf("response keys = %v, want exactly %v", body, want)
	}
	for key, value := range want {
		if body[key] != value {
			t.Errorf("response[%q] = %q, want %q", key, body[key], value)
		}
	}
	if database.calls != 1 {
		t.Fatalf("database calls = %d, want 1", database.calls)
	}
	if secretAccessor.calls != 2 {
		t.Fatalf("secret calls = %d, want 2", secretAccessor.calls)
	}
}

func TestHandlerDependencyFailure(t *testing.T) {
	handler := Handler{
		CandidateName:      "Adam Keinan",
		Commit:             "a1b2c3d",
		Region:             "europe-west1",
		Database:           &databaseStub{err: errors.New("database unavailable")},
		Secrets:            &secretStub{err: errors.New("secret unavailable")},
		SecretVersionNames: []string{"db-password", "third-party-token"},
	}

	recorder := httptest.NewRecorder()
	handler.ServeHTTP(recorder, httptest.NewRequest(http.MethodGet, "/health", nil))

	if recorder.Code != http.StatusServiceUnavailable {
		t.Fatalf("status = %d, want %d", recorder.Code, http.StatusServiceUnavailable)
	}

	var body map[string]string
	if err := json.Unmarshal(recorder.Body.Bytes(), &body); err != nil {
		t.Fatalf("decode response: %v", err)
	}
	if body["db"] != "error" || body["secret"] != "error" {
		t.Fatalf("dependency states = db:%q secret:%q, want error/error", body["db"], body["secret"])
	}
}

func TestHandlerRejectsOtherMethods(t *testing.T) {
	handler := Handler{}
	recorder := httptest.NewRecorder()
	handler.ServeHTTP(recorder, httptest.NewRequest(http.MethodPost, "/health", nil))

	if recorder.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", recorder.Code, http.StatusMethodNotAllowed)
	}
}
