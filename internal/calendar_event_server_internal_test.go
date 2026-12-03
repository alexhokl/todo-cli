package internal

import (
	"testing"

	"github.com/alexhokl/todo-cli/proto"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

const testCalendarEventURL = "https://calendar.google.com/calendar/event?eid=abc"

func TestCreateItemWithCalendarEvent(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()

	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{
		Title:            "meeting",
		CalendarEventUrl: "  " + testCalendarEventURL + "  ",
	})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}
	if item.GetCalendarEventUrl() != testCalendarEventURL {
		t.Errorf("expected calendar event url %q but got %q", testCalendarEventURL, item.GetCalendarEventUrl())
	}

	fetched, err := server.GetItem(ctx, &proto.GetItemRequest{Id: item.GetId()})
	if err != nil {
		t.Fatalf("failed to get the item: %v", err)
	}
	if fetched.GetCalendarEventUrl() != testCalendarEventURL {
		t.Errorf("expected calendar event url %q but got %q", testCalendarEventURL, fetched.GetCalendarEventUrl())
	}
}

func TestCreateItemRejectsInvalidCalendarEvent(t *testing.T) {
	server := setupItemServer(t)

	_, err := server.CreateItem(authenticatedContext(), &proto.CreateItemRequest{
		Title:            "meeting",
		CalendarEventUrl: "https://example.com/event",
	})
	if got := status.Code(err); got != codes.InvalidArgument {
		t.Errorf("expected %v but got %v (%v)", codes.InvalidArgument, got, err)
	}
}

func TestUpdateItemCalendarEvent(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "meeting"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	updated, err := server.UpdateItemCalendarEvent(ctx, &proto.UpdateItemCalendarEventRequest{
		Id:               item.GetId(),
		CalendarEventUrl: testCalendarEventURL,
	})
	if err != nil {
		t.Fatalf("failed to set the calendar event: %v", err)
	}
	if updated.GetCalendarEventUrl() != testCalendarEventURL {
		t.Errorf("expected calendar event url %q but got %q", testCalendarEventURL, updated.GetCalendarEventUrl())
	}

	cleared, err := server.UpdateItemCalendarEvent(ctx, &proto.UpdateItemCalendarEventRequest{Id: item.GetId()})
	if err != nil {
		t.Fatalf("failed to clear the calendar event: %v", err)
	}
	if cleared.GetCalendarEventUrl() != "" {
		t.Errorf("expected calendar event url to be cleared but got %q", cleared.GetCalendarEventUrl())
	}
}

func TestUpdateItemCalendarEventErrors(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "meeting"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	tests := []struct {
		name     string
		request  *proto.UpdateItemCalendarEventRequest
		expected codes.Code
	}{
		{"missing id", &proto.UpdateItemCalendarEventRequest{CalendarEventUrl: testCalendarEventURL}, codes.InvalidArgument},
		{"invalid url", &proto.UpdateItemCalendarEventRequest{Id: item.GetId(), CalendarEventUrl: "http://calendar.google.com/x"}, codes.InvalidArgument},
		{"unknown item", &proto.UpdateItemCalendarEventRequest{Id: item.GetId() + 100, CalendarEventUrl: testCalendarEventURL}, codes.NotFound},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			_, err := server.UpdateItemCalendarEvent(ctx, test.request)
			if got := status.Code(err); got != test.expected {
				t.Errorf("expected %v but got %v (%v)", test.expected, got, err)
			}
		})
	}
}
