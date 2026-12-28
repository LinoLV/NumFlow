package calc

import (
	"errors"
	"testing"
)

func TestEvaluate(t *testing.T) {
	tests := []struct {
		name string
		expr string
		want string
	}{
		{"addition", "12 + 7", "19"},
		{"precedence", "2 + 3 × 4", "14"},
		{"parentheses", "(2 + 3) × 4", "20"},
		{"division", "10 ÷ 4", "2.5"},
		{"decimal", "0.1 + 0.2", "0.3"},
		{"unicode minus", "10 − 3", "7"},
		{"ascii operators", "8*8/4", "16"},
		{"letter multiply", "6x7", "42"},
		{"power", "2^10", "1,024"},
		{"power is right associative", "2^3^2", "512"},
		{"negative power", "2^-3", "0.125"},
		{"unary minus with power", "-2^2", "-4"},
		{"unary plus", "+(3 + 4)", "7"},
		{"percent", "50%", "0.5"},
		{"percent in expression", "1l × 50%", "50,000"},
		{"grouping commas", "1,000,000 + 1", "10,00,001"},
		{"thousand shortcut", "1k", "1,000"},
		{"lakh shortcut", "1l", "1,00,000"},
		{"ten lakh shortcut", "10l", "10,00,000"},
		{"million shortcut", "1m", "10,00,000"},
		{"million shortcuts added", "1m + 2m", "30,00,000"},
		{"lakh and million", "1l + 10l", "11,00,000"},
		{"mixed shortcuts", "1m + 500k", "15,00,000"},
		{"decimal shortcut", "1.5m", "15,00,000"},
		{"uppercase shortcut", "2M + 1B", "1,00,20,00,000"},
		{"crore shortcut", "1c", "1,00,00,000"},
		{"ten crore shortcut", "10c", "10,00,00,000"},
		{"crore and lakh", "1c + 50l", "1,50,00,000"},
		{"billion shortcut", "1b", "1,00,00,00,000"},
		{"trillion shortcut", "1t", "10,00,00,00,00,000"},
		{"shortcut with spaces", "1 m + 1", "10,00,001"},
		{"shortcut in parentheses", "(1m + 1) × 2", "20,00,002"},
		{"zero shortcut", "0m", "0"},
		{"negative result", "2 - 5", "-3"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Evaluate(tt.expr)
			if err != nil {
				t.Fatalf("Evaluate(%q) returned error: %v", tt.expr, err)
			}
			if got != tt.want {
				t.Fatalf("Evaluate(%q) = %q, want %q", tt.expr, got, tt.want)
			}
		})
	}
}

func TestEvaluateErrors(t *testing.T) {
	tests := []struct {
		name string
		expr string
		want error
	}{
		{"empty", "", ErrEmpty},
		{"spaces only", "   ", ErrEmpty},
		{"trailing operator", "12+", ErrSyntax},
		{"missing parenthesis", "(1 + 2", ErrSyntax},
		{"extra parenthesis", "1 + 2)", ErrSyntax},
		{"empty parentheses", "()", ErrSyntax},
		{"unknown word", "hello", ErrSyntax},
		{"invalid shortcut", "1mx", ErrSyntax},
		{"two dots", "1..2", ErrSyntax},
		{"division by zero", "5 / 0", ErrDivideByZero},
		{"division by zero after shortcut", "1m ÷ (3 - 3)", ErrDivideByZero},
		{"too large", "1t ^ 100", ErrTooLarge},
		{"not a number", "(-1)^0.5", ErrTooLarge},
		{"missing operand", "7 × × 2", ErrSyntax},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := Evaluate(tt.expr)
			if !errors.Is(err, tt.want) {
				t.Fatalf("Evaluate(%q) error = %v, want %v", tt.expr, err, tt.want)
			}
		})
	}
}

func TestFormatNumber(t *testing.T) {
	tests := []struct {
		value float64
		want  string
	}{
		{0, "0"},
		{1000, "1,000"},
		{100000, "1,00,000"},
		{1000000, "10,00,000"},
		{12345678, "1,23,45,678"},
		{1234.5, "1,234.5"},
		{-1234567, "-12,34,567"},
		{999.999, "999.999"},
		{1.234567890123, "1.2345678901"},
		{1e15, "1e+15"},
		{1.25e18, "1.25e+18"},
		{1e-10, "1e-10"},
		{-2.5e-12, "0"},
	}

	for _, tt := range tests {
		if got := FormatNumber(tt.value); got != tt.want {
			t.Errorf("FormatNumber(%v) = %q, want %q", tt.value, got, tt.want)
		}
	}

	if got := FormatNumberInternational(1000000); got != "1,000,000" {
		t.Errorf("FormatNumberInternational(1000000) = %q", got)
	}
}

func TestNormalize(t *testing.T) {
	tests := []struct {
		expr string
		want string
	}{
		{"1m", "10,00,000"},
		{"1l", "1,00,000"},
		{"1m+", "10,00,000+"},
		{"1m + 2m", "10,00,000 + 20,00,000"},
		{"1.5m×2", "15,00,000×2"},
		{"(1m)+", "(10,00,000)+"},
		{"12+7", "12+7"},
		{"1m2", "1m2"},
		{"1mx+", "1mx+"},
	}

	for _, tt := range tests {
		if got := Normalize(tt.expr); got != tt.want {
			t.Errorf("Normalize(%q) = %q, want %q", tt.expr, got, tt.want)
		}
	}
}

func TestNormalizeTyped(t *testing.T) {
	tests := []struct {
		expr string
		want string
	}{
		{"1m", "1m"},
		{"1m+", "10,00,000+"},
		{"1m +", "10,00,000 +"},
		{"1m+2m", "10,00,000+2m"},
		{"1m+2m×", "10,00,000+20,00,000×"},
		{"(1m)", "(10,00,000)"},
		{"(1m)+", "(10,00,000)+"},
		{"1m2", "1m2"},
		{"1mx+", "1mx+"},
		{"12+7", "12+7"},
	}

	for _, tt := range tests {
		if got := NormalizeTyped(tt.expr); got != tt.want {
			t.Errorf("NormalizeTyped(%q) = %q, want %q", tt.expr, got, tt.want)
		}
	}
}

func TestNormalizedExpressionStillEvaluates(t *testing.T) {
	expr := "2m + 3 × 1.5m"
	normalized := Normalize(expr)

	if normalized != "20,00,000 + 3 × 15,00,000" {
		t.Fatalf("Normalize(%q) = %q", expr, normalized)
	}
	got, err := Evaluate(normalized)
	if err != nil {
		t.Fatalf("Evaluate(%q) returned error: %v", normalized, err)
	}
	if got != "65,00,000" {
		t.Fatalf("Evaluate(%q) = %q, want %q", normalized, got, "65,00,000")
	}
}
