package database

import (
	"errors"
	"testing"
)

func TestNormaliseCalendarEventURL(t *testing.T) {
	tests := []struct {
		name     string
		input    string
		expected string
		valid    bool
	}{
		{"empty", "", "", true},
		{"blank", "   ", "", true},
		{"event link", "https://calendar.google.com/calendar/event?eid=abc", "https://calendar.google.com/calendar/event?eid=abc", true},
		{"trimmed", "  https://calendar.google.com/calendar/u/0/r/eventedit/abc  ", "https://calendar.google.com/calendar/u/0/r/eventedit/abc", true},
		{"upper case host", "https://Calendar.Google.com/calendar/event?eid=abc", "https://Calendar.Google.com/calendar/event?eid=abc", true},
		{"www google", "https://www.google.com/calendar/event?eid=abc", "https://www.google.com/calendar/event?eid=abc", true},
		{"google", "https://google.com/calendar/event?eid=abc", "https://google.com/calendar/event?eid=abc", true},
		{"short link", "https://calendar.app.google/abc123", "https://calendar.app.google/abc123", true},
		{"http scheme", "http://calendar.google.com/calendar/event?eid=abc", "", false},
		{"google search", "https://www.google.com/search?q=calendar", "", false},
		{"other host", "https://example.com/calendar/event", "", false},
		{"lookalike host", "https://calendar.google.com.example.com/event", "", false},
		{"relative", "/calendar/event?eid=abc", "", false},
		{"garbage", "://not a url", "", false},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result, err := NormaliseCalendarEventURL(test.input)
			if test.valid {
				if err != nil {
					t.Fatalf("expected no error but got %v", err)
				}
				if result != test.expected {
					t.Errorf("expected %q but got %q", test.expected, result)
				}
				return
			}
			if !errors.Is(err, ErrCalendarEventURLInvalid) {
				t.Errorf("expected ErrCalendarEventURLInvalid but got %v", err)
			}
		})
	}
}

func TestUpdateItemCalendarEventSetsAndClears(t *testing.T) {
	db := setupTestDB(t)
	item := Item{Title: "item", UserID: testUserID}
	if err := db.Create(&item).Error; err != nil {
		t.Fatalf("failed to create item: %v", err)
	}

	const eventURL = "https://calendar.google.com/calendar/event?eid=abc"
	updated, err := UpdateItemCalendarEvent(db, testUserID, item.ID, " "+eventURL+" ")
	if err != nil {
		t.Fatalf("failed to set calendar event: %v", err)
	}
	if updated.CalendarEventURL != eventURL {
		t.Errorf("expected calendar event url %q but got %q", eventURL, updated.CalendarEventURL)
	}

	updated, err = UpdateItemCalendarEvent(db, testUserID, item.ID, "")
	if err != nil {
		t.Fatalf("failed to clear calendar event: %v", err)
	}
	if updated.CalendarEventURL != "" {
		t.Errorf("expected calendar event url to be cleared but got %q", updated.CalendarEventURL)
	}
}

func TestUpdateItemCalendarEventRejectsInvalidURL(t *testing.T) {
	db := setupTestDB(t)
	item := Item{Title: "item", UserID: testUserID, CalendarEventURL: "https://calendar.app.google/keep"}
	if err := db.Create(&item).Error; err != nil {
		t.Fatalf("failed to create item: %v", err)
	}

	if _, err := UpdateItemCalendarEvent(db, testUserID, item.ID, "https://example.com"); !errors.Is(err, ErrCalendarEventURLInvalid) {
		t.Fatalf("expected ErrCalendarEventURLInvalid but got %v", err)
	}
	var stored Item
	if err := db.First(&stored, item.ID).Error; err != nil {
		t.Fatalf("failed to reload item: %v", err)
	}
	if stored.CalendarEventURL != "https://calendar.app.google/keep" {
		t.Errorf("expected calendar event url to be unchanged but got %q", stored.CalendarEventURL)
	}
}

func TestUpdateItemCalendarEventNotFound(t *testing.T) {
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
			_, err := UpdateItemCalendarEvent(db, test.userID, test.itemID, "https://calendar.app.google/abc")
			if !errors.Is(err, ErrItemNotFound) {
				t.Errorf("expected ErrItemNotFound but got %v", err)
			}
		})
	}
}
