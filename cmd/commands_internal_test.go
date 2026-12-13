package cmd

import (
	"os"
	"os/exec"
	"strings"
	"testing"
)

// assertContains fails the test unless out contains every expected substring.
func assertContains(t *testing.T, out string, expected ...string) {
	t.Helper()
	for _, e := range expected {
		if !strings.Contains(out, e) {
			t.Errorf("expected output to contain %q but got:\n%s", e, out)
		}
	}
}

// TestCommands runs each client command against a real server. The steps
// share one database, so they run in order and build on each other.
func TestCommands(t *testing.T) {
	c := newCLI(t)

	steps := []struct {
		name     string
		args     []string
		expected []string
	}{
		{"list labels when empty", []string{"list", "labels"}, []string{"(none)"}},
		{"list efforts when empty", []string{"list", "efforts"}, []string{"(none)"}},
		{"create label", []string{"create", "label", "home", "--colour", "#00ff00"}, []string{"home (id 1)"}},
		{"create effort", []string{"create", "effort", "small"}, []string{"small (id 1)"}},
		{"create effort to delete", []string{"create", "effort", "huge"}, []string{"huge (id 2)"}},
		{"create item", []string{"create", "item", "buy milk", "-d", "two litres", "--label", "home", "--effort", "small", "--due", "2030-01-02"}, []string{"buy milk", "id 1", "labels home", "effort small"}},
		{"create linked item", []string{"create", "item", "buy bread", "--link", "1", "--calendar-event", "https://calendar.google.com/calendar/event?eid=abc", "--github-issue", "https://github.com/alexhokl/todo-cli/issues/1"}, []string{"buy bread", "id 2"}},
		{"create blocker", []string{"create", "blocker", "1", "--description", "shop closed"}, []string{"blocker 1 on item 1"}},
		{"create comment", []string{"create", "comment", "1", "--body", "semi-skimmed"}, []string{"comment 1 on item 1"}},
		{"list labels", []string{"list", "labels"}, []string{"ID", "NAME", "home"}},
		{"list efforts", []string{"list", "efforts"}, []string{"small", "huge"}},
		{"list blockers", []string{"list", "blockers", "1"}, []string{"DESCRIPTION", "shop closed"}},
		{"list comments", []string{"list", "comments", "1"}, []string{"BODY", "semi-skimmed"}},
		{"list blockers when empty", []string{"list", "blockers", "2"}, []string{"(none)"}},
		{"list comments when empty", []string{"list", "comments", "2"}, []string{"(none)"}},
		{"get item", []string{"get", "item", "1"}, []string{"buy milk", "two litres", "home", "shop closed", "semi-skimmed"}},
		{"list untriaged items", []string{"list", "items", "--untriaged"}, []string{"buy milk", "buy bread"}},
		{"move item to top", []string{"update", "priority", "1", "--top"}, []string{"buy milk", "id 1"}},
		{"move item after", []string{"update", "priority", "2", "--after", "1"}, []string{"buy bread", "id 2"}},
		{"list items", []string{"list", "items"}, []string{"buy milk", "buy bread"}},
		{"list items by label", []string{"list", "items", "--label", "home"}, []string{"buy milk"}},
		{"search items", []string{"list", "items", "--search", "BREAD"}, []string{"buy bread"}},
		{"list time-sensitive items", []string{"list", "items", "--time-sensitive"}, []string{"buy milk"}},
		{"update blocker", []string{"update", "blocker", "1", "--description", "shop open at 9"}, []string{"blocker 1 updated"}},
		{"update comment", []string{"update", "comment", "1", "--body", "whole milk"}, []string{"comment 1 updated"}},
		{"rename label", []string{"update", "label", "1", "--name", "house"}, []string{"house (id 1)"}},
		{"recolour label", []string{"update", "label", "1", "--colour", "#0000ff"}, []string{"house (id 1)"}},
		{"rename effort", []string{"update", "effort", "1", "--name", "tiny"}, []string{"tiny (id 1)"}},
		{"set item effort", []string{"update", "todo", "2", "--effort", "tiny"}, []string{"effort tiny"}},
		{"clear item effort", []string{"update", "todo", "2", "--clear-effort"}, []string{"id 2"}},
		{"update item title", []string{"update", "item", "1", "--title", "buy oat milk"}, []string{"buy oat milk"}},
		{"update item description", []string{"update", "item", "1", "--description", "one carton"}, []string{"buy oat milk"}},
		{"update item labels", []string{"update", "item", "1", "--add-label", "urgent", "--remove-label", "house"}, []string{"labels urgent"}},
		{"update item links", []string{"update", "item", "1", "--remove-link", "2"}, []string{"id 1"}},
		{"update item due date", []string{"update", "item", "1", "--due-date", "2031-05-06"}, []string{"id 1"}},
		{"clear item due date", []string{"update", "item", "1", "--clear-due-date"}, []string{"id 1"}},
		{"update item calendar event", []string{"update", "item", "1", "--calendar-event", "https://calendar.google.com/calendar/event?eid=xyz"}, []string{"id 1"}},
		{"clear item calendar event", []string{"update", "item", "1", "--clear-calendar-event"}, []string{"id 1"}},
		{"update item github issue", []string{"update", "item", "1", "--github-issue", "https://github.com/alexhokl/todo-cli/issues/2"}, []string{"id 1"}},
		{"clear item github issue", []string{"update", "item", "1", "--clear-github-issue"}, []string{"id 1"}},
		{"complete item", []string{"update", "done", "2"}, []string{"buy bread"}},
		{"list done items", []string{"list", "items", "--done"}, []string{"buy bread"}},
		{"reopen item", []string{"update", "done", "2", "--undo"}, []string{"buy bread"}},
		{"delete comment", []string{"delete", "comment", "1"}, []string{"deleted comment 1"}},
		{"delete blocker", []string{"delete", "blocker", "1"}, []string{"deleted blocker 1"}},
		{"delete effort", []string{"delete", "effort", "2"}, []string{"deleted effort 2"}},
		{"delete label", []string{"delete", "label", "1"}, []string{"deleted label 1"}},
		{"delete item", []string{"delete", "item", "2"}, []string{"deleted item 2"}},
	}
	for _, step := range steps {
		t.Run(step.name, func(t *testing.T) {
			out, err := c.run(step.args...)
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			assertContains(t, out, step.expected...)
		})
	}

	out := c.mustRun("get", "item", "1")
	assertContains(t, out, "buy oat milk", "one carton", "urgent")
	if strings.Contains(out, "2031-05-06") {
		t.Errorf("expected the due date to be cleared but got:\n%s", out)
	}
}

// TestCommands_ServerErrors checks that each command reports a failed call.
// Every identifier refers to a record that does not exist.
func TestCommands_ServerErrors(t *testing.T) {
	c := newCLI(t)

	tests := []struct {
		args     []string
		expected string
	}{
		{[]string{"get", "item", "99"}, "failed to get the item"},
		{[]string{"create", "item", "x", "--effort", "missing"}, "failed to create the item"},
		{[]string{"create", "blocker", "99", "--description", "x"}, "failed to create the blocker"},
		{[]string{"create", "comment", "99", "--body", "x"}, "failed to create the comment"},
		{[]string{"create", "label", "bad", "--colour", "green"}, "failed to create the label"},
		{[]string{"create", "effort", ""}, "failed to create the effort"},
		{[]string{"delete", "item", "99"}, "failed to delete the item"},
		{[]string{"delete", "label", "99"}, "failed to delete the label"},
		{[]string{"delete", "effort", "99"}, "failed to delete the effort"},
		{[]string{"delete", "blocker", "99"}, "failed to delete the blocker"},
		{[]string{"delete", "comment", "99"}, "failed to delete the comment"},
		{[]string{"list", "blockers", "99"}, "failed to list the blockers"},
		{[]string{"list", "comments", "99"}, "failed to list the comments"},
		{[]string{"update", "done", "99"}, "failed to update the item"},
		{[]string{"update", "priority", "99", "--top"}, "failed to move the item"},
		{[]string{"update", "todo", "99", "--effort", "x"}, "failed to set the effort"},
		{[]string{"update", "label", "99", "--name", "x"}, "failed to rename the label"},
		{[]string{"update", "effort", "99", "--name", "x"}, "failed to rename the effort"},
		{[]string{"update", "blocker", "99", "--description", "x"}, "failed to update the blocker"},
		{[]string{"update", "comment", "99", "--body", "x"}, "failed to update the comment"},
		{[]string{"update", "item", "99", "--title", "x"}, "failed to read the item before updating"},
		{[]string{"update", "item", "99", "--title", "x", "--description", "y"}, "failed to update the item"},
		{[]string{"update", "item", "99", "--due-date", "2030-01-01"}, "failed to update the item due date"},
		{[]string{"update", "item", "99", "--clear-due-date"}, "failed to clear the item due date"},
		{[]string{"update", "item", "99", "--calendar-event", "https://calendar.google.com/x"}, "failed to update the item calendar event"},
		{[]string{"update", "item", "99", "--github-issue", "https://github.com/a/b/issues/1"}, "failed to update the item github issue"},
		{[]string{"update", "item", "99", "--add-label", "x"}, "failed to update the item labels"},
		{[]string{"update", "item", "99", "--add-link", "1"}, "failed to update the item links"},
	}
	for _, test := range tests {
		t.Run(strings.Join(test.args, " "), func(t *testing.T) {
			_, err := c.run(test.args...)
			if err == nil || !strings.Contains(err.Error(), test.expected) {
				t.Errorf("expected error containing %q but got: %v", test.expected, err)
			}
		})
	}
}

// TestCommands_InvalidArguments checks errors raised before any call is made.
func TestCommands_InvalidArguments(t *testing.T) {
	c := newCLI(t)

	tests := [][]string{
		{"get", "item", "abc"},
		{"delete", "item", "-1x"},
		{"update", "item", "1", "--due-date", "02/01/2030"},
		{"create", "item", "x", "--due", "tomorrow"},
		{"list", "items", "--done", "--untriaged"},
	}
	for _, args := range tests {
		t.Run(strings.Join(args, " "), func(t *testing.T) {
			if _, err := c.run(args...); err == nil {
				t.Errorf("expected an error")
			}
		})
	}
}

// TestCommands_UnreachableService checks that commands fail cleanly when the
// service address cannot be parsed.
func TestCommands_UnreachableService(t *testing.T) {
	c := newCLI(t)
	c.address = "%%invalid"

	commands := [][]string{
		{"create", "item", "x"},
		{"create", "label", "x"},
		{"create", "effort", "x"},
		{"create", "blocker", "1", "--description", "x"},
		{"create", "comment", "1", "--body", "x"},
		{"delete", "item", "1"},
		{"delete", "label", "1"},
		{"delete", "effort", "1"},
		{"delete", "blocker", "1"},
		{"delete", "comment", "1"},
		{"get", "item", "1"},
		{"list", "items"},
		{"list", "labels"},
		{"list", "efforts"},
		{"list", "blockers", "1"},
		{"list", "comments", "1"},
		{"update", "done", "1"},
		{"update", "priority", "1", "--top"},
		{"update", "todo", "1", "--effort", "x"},
		{"update", "label", "1", "--name", "x"},
		{"update", "effort", "1", "--name", "x"},
		{"update", "blocker", "1", "--description", "x"},
		{"update", "comment", "1", "--body", "x"},
		{"update", "item", "1", "--title", "x"},
	}
	for _, args := range commands {
		t.Run(strings.Join(args, " "), func(t *testing.T) {
			if _, err := c.run(args...); err == nil || !strings.Contains(err.Error(), "failed to connect to service") {
				t.Errorf("expected a connection error but got: %v", err)
			}
		})
	}
}

// TestUpdateItem_EditDescription replaces the editor with a function that
// writes the new description into the file it is given.
func TestUpdateItem_EditDescription(t *testing.T) {
	c := newCLI(t)
	c.mustRun("create", "item", "write report", "-d", "draft")

	original := runEditor
	t.Cleanup(func() { runEditor = original })

	edit := func(text string) func(*exec.Cmd) error {
		return func(cmd *exec.Cmd) error {
			return os.WriteFile(cmd.Args[len(cmd.Args)-1], []byte(text), 0o600)
		}
	}

	t.Run("changed description", func(t *testing.T) {
		runEditor = edit("final")
		c.mustRun("update", "item", "1", "-e")
		assertContains(t, c.mustRun("get", "item", "1"), "final")
	})

	t.Run("unchanged description", func(t *testing.T) {
		runEditor = edit("final")
		out := c.mustRun("update", "item", "1", "-e")
		assertContains(t, out, "write report")
	})

	t.Run("unchanged description with another update", func(t *testing.T) {
		runEditor = edit("final")
		out := c.mustRun("update", "item", "1", "-e", "--add-label", "work")
		assertContains(t, out, "labels work")
	})

	t.Run("editor fails", func(t *testing.T) {
		runEditor = func(*exec.Cmd) error { return exec.ErrNotFound }
		if _, err := c.run("update", "item", "1", "-e"); err == nil {
			t.Errorf("expected an error")
		}
	})
}
