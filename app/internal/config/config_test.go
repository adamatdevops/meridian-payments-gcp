package config

import "testing"

func TestLoad(t *testing.T) {
	values := map[string]string{
		"CANDIDATE_NAME":           "Adam Keinan",
		"GIT_COMMIT":               "a1b2c3d",
		"REGION":                   "europe-west1",
		"GOOGLE_CLOUD_PROJECT":     "example-project",
		"DB_NAME":                  "meridian",
		"DB_USER":                  "meridian_app",
		"INSTANCE_CONNECTION_NAME": "example-project:europe-west1:meridian",
		"DB_PASSWORD_SECRET":       "meridian-db-password",
		"THIRD_PARTY_TOKEN_SECRET": "meridian-third-party-token",
	}

	for name, value := range values {
		t.Setenv(name, value)
	}
	t.Setenv("PORT", "")

	config, err := Load()
	if err != nil {
		t.Fatalf("Load() error = %v", err)
	}
	if config.Port != "8080" {
		t.Fatalf("Port = %q, want 8080", config.Port)
	}
}

func TestLoadRejectsMissingValue(t *testing.T) {
	for _, name := range []string{
		"CANDIDATE_NAME",
		"GIT_COMMIT",
		"REGION",
		"GOOGLE_CLOUD_PROJECT",
		"DB_NAME",
		"DB_USER",
		"INSTANCE_CONNECTION_NAME",
		"DB_PASSWORD_SECRET",
		"THIRD_PARTY_TOKEN_SECRET",
	} {
		t.Setenv(name, "")
	}

	if _, err := Load(); err == nil {
		t.Fatal("Load() error = nil, want missing environment error")
	}
}
