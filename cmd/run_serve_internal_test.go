package cmd

import (
	"context"
	"fmt"
	"net"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"testing"
	"time"

	"github.com/alexhokl/todo-cli/proto"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
)

// setServeOpts replaces serveOpts for the duration of the test.
func setServeOpts(t *testing.T, opts serveOptions) {
	t.Helper()
	original := serveOpts
	serveOpts = opts
	t.Cleanup(func() { serveOpts = original })
}

// freePort returns a TCP port that was free a moment ago.
func freePort(t *testing.T) int {
	t.Helper()
	listener, err := net.Listen("tcp", ":0")
	if err != nil {
		t.Fatalf("failed to listen: %v", err)
	}
	port := listener.Addr().(*net.TCPAddr).Port
	_ = listener.Close()
	return port
}

// occupyPort listens on a port until the test ends and returns it.
func occupyPort(t *testing.T) int {
	t.Helper()
	listener, err := net.Listen("tcp", ":0")
	if err != nil {
		t.Fatalf("failed to listen: %v", err)
	}
	t.Cleanup(func() { _ = listener.Close() })
	return listener.Addr().(*net.TCPAddr).Port
}

func TestRunServe_Errors(t *testing.T) {
	t.Setenv("OTEL_SDK_DISABLED", "true")

	tests := []struct {
		name     string
		opts     func(t *testing.T) serveOptions
		expected string
	}{
		{
			name:     "invalid port",
			opts:     func(t *testing.T) serveOptions { return serveOptions{Port: 0, DatabaseFilePath: "x.db"} },
			expected: "invalid port number",
		},
		{
			name: "database parent is a file",
			opts: func(t *testing.T) serveOptions {
				parent := filepath.Join(t.TempDir(), "file")
				if err := os.WriteFile(parent, nil, 0o600); err != nil {
					t.Fatalf("failed to write file: %v", err)
				}
				return serveOptions{Port: freePort(t), DatabaseFilePath: filepath.Join(parent, "todo.db")}
			},
			expected: "failed to connect to database",
		},
		{
			name: "port in use",
			opts: func(t *testing.T) serveOptions {
				return serveOptions{Port: occupyPort(t), DatabaseFilePath: filepath.Join(t.TempDir(), "todo.db")}
			},
			expected: "address already in use",
		},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			setServeOpts(t, test.opts(t))
			err := runServe(serveCmd, nil)
			if err == nil || !strings.Contains(err.Error(), test.expected) {
				t.Errorf("expected error containing %q but got: %v", test.expected, err)
			}
		})
	}
}

// TestRunServe_ServesAndShutsDownOnSignal starts the server, waits until it
// answers a call, then sends SIGINT to the test process, which runServe
// handles by shutting down gracefully.
func TestRunServe_ServesAndShutsDownOnSignal(t *testing.T) {
	t.Setenv("OTEL_SDK_DISABLED", "true")
	port := freePort(t)
	setServeOpts(t, serveOptions{Port: port, DatabaseFilePath: filepath.Join(t.TempDir(), "todo.db")})

	done := make(chan error, 1)
	go func() { done <- runServe(serveCmd, nil) }()

	conn, err := grpc.NewClient(fmt.Sprintf("127.0.0.1:%d", port), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		t.Fatalf("failed to create client: %v", err)
	}
	defer func() { _ = conn.Close() }()
	client := proto.NewItemServiceClient(conn)

	deadline := time.Now().Add(10 * time.Second)
	for {
		ctx, cancel := context.WithTimeout(context.Background(), time.Second)
		_, err := client.ListLabels(ctx, &proto.ListLabelsRequest{})
		cancel()
		if err == nil {
			break
		}
		select {
		case serveErr := <-done:
			t.Fatalf("runServe returned early: %v", serveErr)
		default:
		}
		if time.Now().After(deadline) {
			t.Fatalf("server did not answer in time: %v", err)
		}
		time.Sleep(50 * time.Millisecond)
	}

	if err := syscall.Kill(syscall.Getpid(), syscall.SIGINT); err != nil {
		t.Fatalf("failed to send SIGINT: %v", err)
	}
	select {
	case err := <-done:
		if err != nil {
			t.Errorf("expected a clean shutdown but got: %v", err)
		}
	case <-time.After(10 * time.Second):
		t.Fatalf("server did not shut down in time")
	}
}
