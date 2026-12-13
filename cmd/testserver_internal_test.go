package cmd

import (
	"bytes"
	"context"
	"net"
	"os"
	"path/filepath"
	"testing"

	"github.com/alexhokl/todo-cli/database"
	"github.com/alexhokl/todo-cli/internal"
	"github.com/spf13/cobra"
	"github.com/spf13/pflag"
)

// startTestServer serves the real gRPC services on 127.0.0.1 with a fresh
// SQLite database and the dummy (user 1) authentication, and returns the
// address to pass as --service.
func startTestServer(t *testing.T) string {
	t.Helper()
	db, err := database.Open(filepath.Join(t.TempDir(), "todo.db"))
	if err != nil {
		t.Fatalf("failed to open database: %v", err)
	}
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("failed to listen: %v", err)
	}
	server := getGrpcServer(db, internal.DummyAuthenticationInterceptor, internal.DummyStreamAuthenticationInterceptor)
	go func() { _ = server.Serve(listener) }()
	t.Cleanup(server.Stop)
	return listener.Addr().String()
}

// testCLI runs commands of the real command tree against a test server.
type testCLI struct {
	t          *testing.T
	address    string
	configFile string
}

func newCLI(t *testing.T) *testCLI {
	t.Helper()
	// An empty config file keeps the user's own configuration out of the test.
	configFile := filepath.Join(t.TempDir(), "config.yaml")
	if err := os.WriteFile(configFile, nil, 0o600); err != nil {
		t.Fatalf("failed to write config file: %v", err)
	}
	t.Cleanup(func() { rootOpts = rootOptions{} })
	return &testCLI{t: t, address: startTestServer(t), configFile: configFile}
}

// run executes the command given by args and returns its standard output.
// Every flag is reset afterwards so the next run starts from the defaults.
func (c *testCLI) run(args ...string) (string, error) {
	c.t.Helper()
	defer resetFlags(rootCmd)
	rootOpts = rootOptions{}

	var stdout, stderr bytes.Buffer
	rootCmd.SetOut(&stdout)
	rootCmd.SetErr(&stderr)
	rootCmd.SetArgs(append(args, "--service", c.address, "--config", c.configFile))
	defer func() {
		rootCmd.SetOut(nil)
		rootCmd.SetErr(nil)
		rootCmd.SetArgs(nil)
	}()
	err := rootCmd.ExecuteContext(context.Background())
	return stdout.String(), err
}

// mustRun is run that fails the test on an error.
func (c *testCLI) mustRun(args ...string) string {
	c.t.Helper()
	out, err := c.run(args...)
	if err != nil {
		c.t.Fatalf("%v: unexpected error: %v", args, err)
	}
	return out
}

// resetFlags restores every flag of cmd and its subcommands to its default
// value and clears its changed state, as cobra keeps both between executions.
func resetFlags(cmd *cobra.Command) {
	reset := func(flag *pflag.Flag) {
		if slice, ok := flag.Value.(pflag.SliceValue); ok {
			_ = slice.Replace(nil)
		} else {
			_ = flag.Value.Set(flag.DefValue)
		}
		flag.Changed = false
	}
	cmd.Flags().VisitAll(reset)
	cmd.PersistentFlags().VisitAll(reset)
	for _, child := range cmd.Commands() {
		resetFlags(child)
	}
}
