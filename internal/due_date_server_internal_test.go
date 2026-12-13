package internal

import (
	"context"
	"testing"
	"time"

	"github.com/alexhokl/todo-cli/proto"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
	"google.golang.org/protobuf/types/known/timestamppb"
)

func TestUpdateItemDueDate(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "pay rent"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	dueDate := time.Date(2030, time.March, 4, 0, 0, 0, 0, time.UTC)
	updated, err := server.UpdateItemDueDate(ctx, &proto.UpdateItemDueDateRequest{
		Id:      item.GetId(),
		DueDate: timestamppb.New(dueDate),
	})
	if err != nil {
		t.Fatalf("failed to set the due date: %v", err)
	}
	if updated.DueDate == nil || !updated.GetDueDate().AsTime().Equal(dueDate) {
		t.Errorf("expected due date %v but got %v", dueDate, updated.GetDueDate())
	}

	cleared, err := server.UpdateItemDueDate(ctx, &proto.UpdateItemDueDateRequest{Id: item.GetId()})
	if err != nil {
		t.Fatalf("failed to clear the due date: %v", err)
	}
	if cleared.DueDate != nil {
		t.Errorf("expected the due date to be cleared but got %v", cleared.GetDueDate())
	}
}

func TestUpdateItemDueDateErrors(t *testing.T) {
	server := setupItemServer(t)
	ctx := authenticatedContext()
	item, err := server.CreateItem(ctx, &proto.CreateItemRequest{Title: "pay rent"})
	if err != nil {
		t.Fatalf("failed to create the item: %v", err)
	}

	tests := []struct {
		name     string
		ctx      context.Context
		request  *proto.UpdateItemDueDateRequest
		expected codes.Code
	}{
		{"missing id", ctx, &proto.UpdateItemDueDateRequest{}, codes.InvalidArgument},
		{"unauthenticated", context.Background(), &proto.UpdateItemDueDateRequest{Id: item.GetId()}, codes.Unauthenticated},
		{"unknown item", ctx, &proto.UpdateItemDueDateRequest{Id: item.GetId() + 100}, codes.NotFound},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			_, err := server.UpdateItemDueDate(test.ctx, test.request)
			if got := status.Code(err); got != test.expected {
				t.Errorf("expected %v but got %v (%v)", test.expected, got, err)
			}
		})
	}
}
