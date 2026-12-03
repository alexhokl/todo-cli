package database

import (
	"errors"
	"fmt"
	"net/url"
	"strings"

	"gorm.io/gorm"
)

// ErrCalendarEventURLInvalid is returned when a calendar event link is not an
// https URL of Google Calendar.
var ErrCalendarEventURLInvalid = errors.New("calendar event url must be a Google Calendar https link")

// NormaliseCalendarEventURL trims surrounding whitespace from raw and checks
// that the result is empty or an absolute https URL of Google Calendar:
// calendar.google.com, (www.)google.com/calendar/..., or a calendar.app.google
// short link. The trimmed value is returned on success.
func NormaliseCalendarEventURL(raw string) (string, error) {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return "", nil
	}
	parsed, err := url.Parse(trimmed)
	if err != nil {
		return "", fmt.Errorf("%w: %v", ErrCalendarEventURLInvalid, err)
	}
	if parsed.Scheme != "https" {
		return "", ErrCalendarEventURLInvalid
	}
	switch strings.ToLower(parsed.Hostname()) {
	case "calendar.google.com", "calendar.app.google":
		return trimmed, nil
	case "google.com", "www.google.com":
		if strings.HasPrefix(parsed.Path, "/calendar/") {
			return trimmed, nil
		}
	}
	return "", ErrCalendarEventURLInvalid
}

// UpdateItemCalendarEvent sets the link to an item's Google Calendar event, or
// clears it when rawURL is empty.
func UpdateItemCalendarEvent(db *gorm.DB, userID uint, itemID uint, rawURL string) (*Item, error) {
	eventURL, err := NormaliseCalendarEventURL(rawURL)
	if err != nil {
		return nil, err
	}
	var item Item
	err = db.Transaction(func(tx *gorm.DB) error {
		if err := findItem(tx, userID, itemID, &item); err != nil {
			return err
		}
		if err := tx.Model(&item).Updates(map[string]any{"calendar_event_url": eventURL}).Error; err != nil {
			return fmt.Errorf("failed to update the calendar event of the item: %w", err)
		}
		return findItem(tx, userID, itemID, &item)
	})
	if err != nil {
		return nil, err
	}
	return &item, nil
}
