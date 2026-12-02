package secrets

import (
	"context"
	"fmt"

	secretmanager "cloud.google.com/go/secretmanager/apiv1"
	secretmanagerpb "cloud.google.com/go/secretmanager/apiv1/secretmanagerpb"
)

type Accessor interface {
	Access(context.Context, string) (string, error)
}

type Client struct {
	client *secretmanager.Client
}

func NewClient(ctx context.Context) (*Client, error) {
	client, err := secretmanager.NewClient(ctx)
	if err != nil {
		return nil, fmt.Errorf("create Secret Manager client: %w", err)
	}
	return &Client{client: client}, nil
}

func (client *Client) Access(ctx context.Context, versionName string) (string, error) {
	result, err := client.client.AccessSecretVersion(ctx, &secretmanagerpb.AccessSecretVersionRequest{Name: versionName})
	if err != nil {
		return "", fmt.Errorf("access secret version: %w", err)
	}
	if len(result.Payload.GetData()) == 0 {
		return "", fmt.Errorf("secret payload is empty")
	}
	return string(result.Payload.GetData()), nil
}

func (client *Client) Close() error {
	return client.client.Close()
}

func VersionName(projectID, secretID string) string {
	return fmt.Sprintf("projects/%s/secrets/%s/versions/latest", projectID, secretID)
}
