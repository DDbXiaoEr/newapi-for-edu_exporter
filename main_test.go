package main

import "testing"

func TestNormalizeListenAddr(t *testing.T) {
	tests := []struct {
		in   string
		want string
	}{
		{"9090", ":9090"},
		{":9090", ":9090"},
		{"127.0.0.1:9090", "127.0.0.1:9090"},
		{"localhost:9090", "localhost:9090"},
		{"[::1]:9090", "[::1]:9090"},
		{" 9090 ", ":9090"},
		{"", ""},
	}
	for _, tt := range tests {
		if got := normalizeListenAddr(tt.in); got != tt.want {
			t.Errorf("normalizeListenAddr(%q) = %q, want %q", tt.in, got, tt.want)
		}
	}
}
