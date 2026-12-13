package database

import (
	"errors"
	"fmt"
	"net/url"
	"strconv"
	"strings"

	"gorm.io/gorm"
)

// ErrGithubIssueURLInvalid is returned when a GitHub issue link is not an
// https URL of the form https://github.com/<owner>/<repo>/issues/<number>.
var ErrGithubIssueURLInvalid = errors.New("github issue url must be an https link of the form https://github.com/<owner>/<repo>/issues/<number>")

// NormaliseGithubIssueURL trims surrounding whitespace from raw and checks
// that the result is empty or an absolute https URL of a GitHub issue:
// (www.)github.com/<owner>/<repo>/issues/<number>, optionally with a trailing
// slash, a query or a fragment (e.g. #issuecomment-1). The trimmed value is
// returned on success.
func NormaliseGithubIssueURL(raw string) (string, error) {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return "", nil
	}
	parsed, err := url.Parse(trimmed)
	if err != nil {
		return "", fmt.Errorf("%w: %v", ErrGithubIssueURLInvalid, err)
	}
	if parsed.Scheme != "https" {
		return "", ErrGithubIssueURLInvalid
	}
	switch strings.ToLower(parsed.Hostname()) {
	case "github.com", "www.github.com":
	default:
		return "", ErrGithubIssueURLInvalid
	}
	if parsed.Port() != "" {
		return "", ErrGithubIssueURLInvalid
	}
	segments := strings.Split(strings.TrimSuffix(strings.TrimPrefix(parsed.Path, "/"), "/"), "/")
	if len(segments) != 4 || segments[0] == "" || segments[1] == "" || segments[2] != "issues" {
		return "", ErrGithubIssueURLInvalid
	}
	number, err := strconv.ParseUint(segments[3], 10, 64)
	if err != nil || number == 0 {
		return "", ErrGithubIssueURLInvalid
	}
	return trimmed, nil
}

// UpdateItemGithubIssue sets the link to an item's GitHub issue, or clears it
// when rawURL is empty.
func UpdateItemGithubIssue(db *gorm.DB, userID uint, itemID uint, rawURL string) (*Item, error) {
	issueURL, err := NormaliseGithubIssueURL(rawURL)
	if err != nil {
		return nil, err
	}
	var item Item
	err = db.Transaction(func(tx *gorm.DB) error {
		if err := findItem(tx, userID, itemID, &item); err != nil {
			return err
		}
		if err := tx.Model(&item).Updates(map[string]any{"github_issue_url": issueURL}).Error; err != nil {
			return fmt.Errorf("failed to update the github issue of the item: %w", err)
		}
		return findItem(tx, userID, itemID, &item)
	})
	if err != nil {
		return nil, err
	}
	return &item, nil
}
