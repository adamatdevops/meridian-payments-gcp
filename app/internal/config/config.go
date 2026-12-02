package config

import (
	"fmt"
	"os"
)

type Config struct {
	CandidateName          string
	Commit                 string
	Region                 string
	ProjectID              string
	DatabaseName           string
	DatabaseUser           string
	InstanceConnectionName string
	DatabasePasswordSecret string
	ThirdPartyTokenSecret  string
	Port                   string
}

func Load() (Config, error) {
	config := Config{
		CandidateName:          os.Getenv("CANDIDATE_NAME"),
		Commit:                 os.Getenv("GIT_COMMIT"),
		Region:                 os.Getenv("REGION"),
		ProjectID:              os.Getenv("GOOGLE_CLOUD_PROJECT"),
		DatabaseName:           os.Getenv("DB_NAME"),
		DatabaseUser:           os.Getenv("DB_USER"),
		InstanceConnectionName: os.Getenv("INSTANCE_CONNECTION_NAME"),
		DatabasePasswordSecret: os.Getenv("DB_PASSWORD_SECRET"),
		ThirdPartyTokenSecret:  os.Getenv("THIRD_PARTY_TOKEN_SECRET"),
		Port:                   os.Getenv("PORT"),
	}

	if config.Port == "" {
		config.Port = "8080"
	}

	required := map[string]string{
		"CANDIDATE_NAME":           config.CandidateName,
		"GIT_COMMIT":               config.Commit,
		"REGION":                   config.Region,
		"GOOGLE_CLOUD_PROJECT":     config.ProjectID,
		"DB_NAME":                  config.DatabaseName,
		"DB_USER":                  config.DatabaseUser,
		"INSTANCE_CONNECTION_NAME": config.InstanceConnectionName,
		"DB_PASSWORD_SECRET":       config.DatabasePasswordSecret,
		"THIRD_PARTY_TOKEN_SECRET": config.ThirdPartyTokenSecret,
	}

	for name, value := range required {
		if value == "" {
			return Config{}, fmt.Errorf("required environment variable %s is empty", name)
		}
	}

	return config, nil
}
