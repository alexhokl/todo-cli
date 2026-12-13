package internal

import (
	"testing"

	"github.com/alexhokl/todo-cli/proto"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

const testGithubIssueURL = "https://github.com/alexhokl/todo-cli/issues/12"

func TestCreateItemWithGithubIssue(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()

	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{
		Title:          "bug",
		GithubIssueUrl: "  " + testGithubIssueURL + "  ",
	})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}
	if item.GetGithubIssueUrl() != testGithubIssueURL {
		t.Errorf("expected github issue url %q but got %q", testGithubIssueURL, item.GetGithubIssueUrl())
	}

	fetched, err := server.GetItem(ctx, &proto.GetItemRequest{Id: item.GetId()})
	if err != nil {
		t.Fatalf("failed to get the item: %v", err)
	}
	if fetched.GetGithubIssueUrl() != testGithubIssueURL {
		t.Errorf("expected github issue url %q but got %q", testGithubIssueURL, fetched.GetGithubIssueUrl())
	}
}

func TestCreateItemRejectsInvalidGithubIssue(t *testing.T) {
	server := setupItemServer(t)

	_, err := server.CreateItem(authenticatedContext(), &proto.CreateItemRequest{
		Title:          "bug",
		GithubIssueUrl: "https://github.com/alexhokl/todo-cli/pull/12",
	})
	if got := status.Code(err); got != codes.InvalidArgument {
		t.Errorf("expected %v but got %v (%v)", codes.InvalidArgument, got, err)
	}
}

func TestUpdateItemGithubIssue(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "bug"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	updated, err := server.UpdateItemGithubIssue(ctx, &proto.UpdateItemGithubIssueRequest{
		Id:             item.GetId(),
		GithubIssueUrl: testGithubIssueURL,
	})
	if err != nil {
		t.Fatalf("failed to set the github issue: %v", err)
	}
	if updated.GetGithubIssueUrl() != testGithubIssueURL {
		t.Errorf("expected github issue url %q but got %q", testGithubIssueURL, updated.GetGithubIssueUrl())
	}

	cleared, err := server.UpdateItemGithubIssue(ctx, &proto.UpdateItemGithubIssueRequest{Id: item.GetId()})
	if err != nil {
		t.Fatalf("failed to clear the github issue: %v", err)
	}
	if cleared.GetGithubIssueUrl() != "" {
		t.Errorf("expected github issue url to be cleared but got %q", cleared.GetGithubIssueUrl())
	}
}

func TestUpdateItemGithubIssueErrors(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "bug"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	tests := []struct {
		name     string
		request  *proto.UpdateItemGithubIssueRequest
		expected codes.Code
	}{
		{"missing id", &proto.UpdateItemGithubIssueRequest{GithubIssueUrl: testGithubIssueURL}, codes.InvalidArgument},
		{"invalid url", &proto.UpdateItemGithubIssueRequest{Id: item.GetId(), GithubIssueUrl: "http://github.com/alexhokl/todo-cli/issues/12"}, codes.InvalidArgument},
		{"unknown item", &proto.UpdateItemGithubIssueRequest{Id: item.GetId() + 100, GithubIssueUrl: testGithubIssueURL}, codes.NotFound},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			_, err := server.UpdateItemGithubIssue(ctx, test.request)
			if got := status.Code(err); got != test.expected {
				t.Errorf("expected %v but got %v (%v)", test.expected, got, err)
			}
		})
	}
}
