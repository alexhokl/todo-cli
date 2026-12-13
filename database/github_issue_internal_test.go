package database

import (
	"errors"
	"testing"
)

func TestNormaliseGithubIssueURL(t *testing.T) {
	tests := []struct {
		name     string
		input    string
		expected string
		valid    bool
	}{
		{"empty", "", "", true},
		{"blank", "   ", "", true},
		{"issue link", "https://github.com/alexhokl/todo-cli/issues/12", "https://github.com/alexhokl/todo-cli/issues/12", true},
		{"trimmed", "  https://github.com/alexhokl/todo-cli/issues/12  ", "https://github.com/alexhokl/todo-cli/issues/12", true},
		{"trailing slash", "https://github.com/alexhokl/todo-cli/issues/12/", "https://github.com/alexhokl/todo-cli/issues/12/", true},
		{"fragment", "https://github.com/alexhokl/todo-cli/issues/12#issuecomment-1", "https://github.com/alexhokl/todo-cli/issues/12#issuecomment-1", true},
		{"query", "https://github.com/alexhokl/todo-cli/issues/12?q=x", "https://github.com/alexhokl/todo-cli/issues/12?q=x", true},
		{"upper case host", "https://GitHub.com/alexhokl/todo-cli/issues/12", "https://GitHub.com/alexhokl/todo-cli/issues/12", true},
		{"www host", "https://www.github.com/alexhokl/todo-cli/issues/12", "https://www.github.com/alexhokl/todo-cli/issues/12", true},
		{"http scheme", "http://github.com/alexhokl/todo-cli/issues/12", "", false},
		{"pull request", "https://github.com/alexhokl/todo-cli/pull/12", "", false},
		{"issue list", "https://github.com/alexhokl/todo-cli/issues", "", false},
		{"repository", "https://github.com/alexhokl/todo-cli", "", false},
		{"non-numeric", "https://github.com/alexhokl/todo-cli/issues/new", "", false},
		{"zero", "https://github.com/alexhokl/todo-cli/issues/0", "", false},
		{"negative", "https://github.com/alexhokl/todo-cli/issues/-1", "", false},
		{"extra segment", "https://github.com/alexhokl/todo-cli/issues/12/events", "", false},
		{"missing owner", "https://github.com//todo-cli/issues/12", "", false},
		{"port", "https://github.com:8443/alexhokl/todo-cli/issues/12", "", false},
		{"other host", "https://gitlab.com/alexhokl/todo-cli/issues/12", "", false},
		{"lookalike host", "https://github.com.example.com/alexhokl/todo-cli/issues/12", "", false},
		{"relative", "/alexhokl/todo-cli/issues/12", "", false},
		{"garbage", "://not a url", "", false},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result, err := NormaliseGithubIssueURL(test.input)
			if test.valid {
				if err != nil {
					t.Fatalf("expected no error but got %v", err)
				}
				if result != test.expected {
					t.Errorf("expected %q but got %q", test.expected, result)
				}
				return
			}
			if !errors.Is(err, ErrGithubIssueURLInvalid) {
				t.Errorf("expected ErrGithubIssueURLInvalid but got %v", err)
			}
		})
	}
}

func TestUpdateItemGithubIssueSetsAndClears(t *testing.T) {
	db := setupTestDB(t)
	item := Item{Title: "item", UserID: testUserID}
	if err := db.Create(&item).Error; err != nil {
		t.Fatalf("failed to create item: %v", err)
	}

	const issueURL = "https://github.com/alexhokl/todo-cli/issues/12"
	updated, err := UpdateItemGithubIssue(db, testUserID, item.ID, " "+issueURL+" ")
	if err != nil {
		t.Fatalf("failed to set github issue: %v", err)
	}
	if updated.GithubIssueURL != issueURL {
		t.Errorf("expected github issue url %q but got %q", issueURL, updated.GithubIssueURL)
	}

	updated, err = UpdateItemGithubIssue(db, testUserID, item.ID, "")
	if err != nil {
		t.Fatalf("failed to clear github issue: %v", err)
	}
	if updated.GithubIssueURL != "" {
		t.Errorf("expected github issue url to be cleared but got %q", updated.GithubIssueURL)
	}
}

func TestUpdateItemGithubIssueRejectsInvalidURL(t *testing.T) {
	const keep = "https://github.com/alexhokl/todo-cli/issues/1"
	db := setupTestDB(t)
	item := Item{Title: "item", UserID: testUserID, GithubIssueURL: keep}
	if err := db.Create(&item).Error; err != nil {
		t.Fatalf("failed to create item: %v", err)
	}

	if _, err := UpdateItemGithubIssue(db, testUserID, item.ID, "https://github.com/alexhokl/todo-cli/pull/2"); !errors.Is(err, ErrGithubIssueURLInvalid) {
		t.Fatalf("expected ErrGithubIssueURLInvalid but got %v", err)
	}
	var stored Item
	if err := db.First(&stored, item.ID).Error; err != nil {
		t.Fatalf("failed to reload item: %v", err)
	}
	if stored.GithubIssueURL != keep {
		t.Errorf("expected github issue url to be unchanged but got %q", stored.GithubIssueURL)
	}
}

func TestUpdateItemGithubIssueNotFound(t *testing.T) {
	db := setupTestDB(t)
	item := Item{Title: "item", UserID: testUserID}
	if err := db.Create(&item).Error; err != nil {
		t.Fatalf("failed to create item: %v", err)
	}

	tests := []struct {
		name   string
		userID uint
		itemID uint
	}{
		{"unknown item", testUserID, item.ID + 100},
		{"other user", 999, item.ID},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			_, err := UpdateItemGithubIssue(db, test.userID, test.itemID, "https://github.com/alexhokl/todo-cli/issues/12")
			if !errors.Is(err, ErrItemNotFound) {
				t.Errorf("expected ErrItemNotFound but got %v", err)
			}
		})
	}
}
