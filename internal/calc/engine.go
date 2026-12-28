package calc

import (
	"errors"
	"math"
	"strconv"
	"strings"
)

var (
	ErrEmpty        = errors.New("Enter a calculation")
	ErrSyntax       = errors.New("Check the expression")
	ErrDivideByZero = errors.New("Cannot divide by zero")
	ErrTooLarge     = errors.New("The result is too large")
)

type tokenKind int

const (
	tokNumber tokenKind = iota
	tokPlus
	tokMinus
	tokMul
	tokDiv
	tokPow
	tokLParen
	tokRParen
)

type token struct {
	kind  tokenKind
	value float64
}

func Evaluate(expr string) (string, error) {
	expr = strings.TrimSpace(expr)
	if expr == "" {
		return "", ErrEmpty
	}

	tokens, err := tokenize(expr)
	if err != nil {
		return "", err
	}

	p := parser{tokens: tokens}
	value, err := p.parseExpression()
	if err != nil {
		return "", err
	}
	if p.pos != len(p.tokens) {
		return "", ErrSyntax
	}

	return FormatNumber(value), nil
}

func Normalize(expr string) string {
	return rewriteShortcuts(expr, false)
}

func NormalizeTyped(expr string) string {
	return rewriteShortcuts(expr, true)
}

func FormatNumber(value float64) string {
	return formatNumber(value, true)
}

func FormatNumberInternational(value float64) string {
	return formatNumber(value, false)
}

func formatNumber(value float64, indian bool) string {
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return "Error"
	}

	if value == 0 || math.Abs(value) < 5e-11 {
		value = 0
	}

	abs := math.Abs(value)
	if abs != 0 && (abs >= 1e15 || abs < 1e-9) {
		return formatScientific(value)
	}

	rounded := math.Round(value*1e10) / 1e10
	text := strconv.FormatFloat(rounded, 'f', -1, 64)
	return groupInteger(text, indian)
}

func formatScientific(value float64) string {
	text := strconv.FormatFloat(value, 'e', 10, 64)
	mantissa, exponent, ok := strings.Cut(text, "e")
	if !ok {
		return text
	}
	mantissa = strings.TrimRight(mantissa, "0")
	mantissa = strings.TrimRight(mantissa, ".")
	return mantissa + "e" + exponent
}

func groupInteger(text string, indian bool) string {
	negative := strings.HasPrefix(text, "-")
	if negative {
		text = text[1:]
	}

	integer, fraction, hasFraction := strings.Cut(text, ".")

	var b strings.Builder
	if negative {
		b.WriteByte('-')
	}
	if indian {
		if len(integer) > 3 {
			lastThree := integer[len(integer)-3:]
			rest := integer[:len(integer)-3]
			var groups []string
			for len(rest) > 2 {
				groups = append([]string{rest[len(rest)-2:]}, groups...)
				rest = rest[:len(rest)-2]
			}
			if rest != "" {
				groups = append([]string{rest}, groups...)
			}
			b.WriteString(strings.Join(groups, ","))
			b.WriteByte(',')
			b.WriteString(lastThree)
		} else {
			b.WriteString(integer)
		}
	} else {
		for i := 0; i < len(integer); i++ {
			if i > 0 && (len(integer)-i)%3 == 0 {
				b.WriteByte(',')
			}
			b.WriteByte(integer[i])
		}
	}
	if hasFraction {
		b.WriteByte('.')
		b.WriteString(fraction)
	}
	return b.String()
}

func rewriteShortcuts(expr string, onlyCompleted bool) string {
	var b strings.Builder
	last := 0
	n := len(expr)

	for i := 0; i < n; {
		if !isDigit(expr[i]) && expr[i] != '.' {
			i++
			continue
		}

		start := i
		for i < n && (isDigit(expr[i]) || expr[i] == ',' || expr[i] == '.') {
			i++
		}
		numberEnd := i

		j := i
		for j < n && isSpace(expr[j]) {
			j++
		}
		if j >= n || !isShortcutLetter(expr[j]) {
			continue
		}

		shortcutEnd := j + 1
		if shortcutEnd < n && isLetter(expr[shortcutEnd]) {
			i = shortcutEnd
			continue
		}

		if onlyCompleted {
			k := shortcutEnd
			for k < n && isSpace(expr[k]) {
				k++
			}
			if k >= n || !isCompletionFollower(expr[k]) {
				i = shortcutEnd
				continue
			}
		}

		numberText := strings.ReplaceAll(expr[start:numberEnd], ",", "")
		value, err := strconv.ParseFloat(numberText, 64)
		if err != nil || math.IsNaN(value) || math.IsInf(value, 0) {
			i = shortcutEnd
			continue
		}

		value *= shortcutFactor(expr[j])
		if math.IsNaN(value) || math.IsInf(value, 0) {
			i = shortcutEnd
			continue
		}

		formatted := FormatNumber(value)
		if formatted == "Error" {
			i = shortcutEnd
			continue
		}

		b.WriteString(expr[last:start])
		b.WriteString(formatted)
		last = shortcutEnd
		i = shortcutEnd
	}

	if last == 0 {
		return expr
	}
	b.WriteString(expr[last:])
	return b.String()
}

func tokenize(input string) ([]token, error) {
	var tokens []token

	for i := 0; i < len(input); {
		c := input[i]

		switch {
		case isSpace(c):
			i++

		case isDigit(c) || c == '.':
			start := i
			dots := 0
			for i < len(input) && (isDigit(input[i]) || input[i] == ',' || input[i] == '.') {
				if input[i] == '.' {
					dots++
					if dots > 1 {
						return nil, ErrSyntax
					}
				}
				i++
			}

			numberText := strings.ReplaceAll(input[start:i], ",", "")
			if numberText == "" || numberText == "." {
				return nil, ErrSyntax
			}
			value, err := strconv.ParseFloat(numberText, 64)
			if err != nil || math.IsNaN(value) || math.IsInf(value, 0) {
				return nil, ErrTooLarge
			}

			j := i
			for j < len(input) && isSpace(input[j]) {
				j++
			}
			if j < len(input) && isShortcutLetter(input[j]) {
				end := j + 1
				if end < len(input) && isLetter(input[end]) {
					return nil, ErrSyntax
				}
				value *= shortcutFactor(input[j])
				if math.IsNaN(value) || math.IsInf(value, 0) {
					return nil, ErrTooLarge
				}
				i = end
			} else if i < len(input) && isLetter(input[i]) && input[i] != 'x' && input[i] != 'X' {
				return nil, ErrSyntax
			}

			for i < len(input) && input[i] == '%' {
				value /= 100
				i++
			}
			if math.IsNaN(value) || math.IsInf(value, 0) {
				return nil, ErrTooLarge
			}

			tokens = append(tokens, token{kind: tokNumber, value: value})

		case c == '+':
			tokens = append(tokens, token{kind: tokPlus})
			i++
		case c == '-' || c == '−' || c == '–':
			tokens = append(tokens, token{kind: tokMinus})
			i++
		case c == '*' || c == '×' || c == 'x' || c == 'X':
			tokens = append(tokens, token{kind: tokMul})
			i++
		case c == '/' || c == '÷':
			tokens = append(tokens, token{kind: tokDiv})
			i++
		case c == '^':
			tokens = append(tokens, token{kind: tokPow})
			i++
		case c == '(':
			tokens = append(tokens, token{kind: tokLParen})
			i++
		case c == ')':
			tokens = append(tokens, token{kind: tokRParen})
			i++
		default:
			return nil, ErrSyntax
		}
	}

	return tokens, nil
}

type parser struct {
	tokens []token
	pos    int
}

func (p *parser) parseExpression() (float64, error) {
	left, err := p.parseTerm()
	if err != nil {
		return 0, err
	}

	for {
		tok, ok := p.peek()
		if !ok || (tok.kind != tokPlus && tok.kind != tokMinus) {
			return left, nil
		}
		p.pos++

		right, err := p.parseTerm()
		if err != nil {
			return 0, err
		}
		if tok.kind == tokPlus {
			left += right
		} else {
			left -= right
		}
		if err := checkFinite(left); err != nil {
			return 0, err
		}
	}
}

func (p *parser) parseTerm() (float64, error) {
	left, err := p.parseUnary()
	if err != nil {
		return 0, err
	}

	for {
		tok, ok := p.peek()
		if !ok || (tok.kind != tokMul && tok.kind != tokDiv) {
			return left, nil
		}
		p.pos++

		right, err := p.parseUnary()
		if err != nil {
			return 0, err
		}
		if tok.kind == tokMul {
			left *= right
		} else {
			if right == 0 {
				return 0, ErrDivideByZero
			}
			left /= right
		}
		if err := checkFinite(left); err != nil {
			return 0, err
		}
	}
}

func (p *parser) parseUnary() (float64, error) {
	tok, ok := p.peek()
	if !ok {
		return 0, ErrSyntax
	}

	if tok.kind == tokPlus {
		p.pos++
		return p.parseUnary()
	}
	if tok.kind == tokMinus {
		p.pos++
		value, err := p.parseUnary()
		if err != nil {
			return 0, err
		}
		return -value, nil
	}
	return p.parsePower()
}

func (p *parser) parsePower() (float64, error) {
	base, err := p.parsePrimary()
	if err != nil {
		return 0, err
	}

	if tok, ok := p.peek(); ok && tok.kind == tokPow {
		p.pos++
		exponent, err := p.parseUnary() // right associative, and allows 2^-3
		if err != nil {
			return 0, err
		}
		value := math.Pow(base, exponent)
		if err := checkFinite(value); err != nil {
			return 0, err
		}
		return value, nil
	}
	return base, nil
}

func (p *parser) parsePrimary() (float64, error) {
	tok, ok := p.peek()
	if !ok {
		return 0, ErrSyntax
	}

	switch tok.kind {
	case tokNumber:
		p.pos++
		return tok.value, nil
	case tokLParen:
		p.pos++
		value, err := p.parseExpression()
		if err != nil {
			return 0, err
		}
		closing, ok := p.peek()
		if !ok || closing.kind != tokRParen {
			return 0, ErrSyntax
		}
		p.pos++
		return value, nil
	default:
		return 0, ErrSyntax
	}
}

func (p *parser) peek() (token, bool) {
	if p.pos >= len(p.tokens) {
		return token{}, false
	}
	return p.tokens[p.pos], true
}

func checkFinite(value float64) error {
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return ErrTooLarge
	}
	return nil
}

func shortcutFactor(letter byte) float64 {
	switch letter {
	case 'k', 'K':
		return 1e3
	case 'l', 'L':
		return 1e5
	case 'm', 'M':
		return 1e6
	case 'c', 'C':
		return 1e7
	case 'b', 'B':
		return 1e9
	case 't', 'T':
		return 1e12
	default:
		return 1
	}
}

func isShortcutLetter(c byte) bool {
	return c == 'k' || c == 'K' || c == 'l' || c == 'L' ||
		c == 'm' || c == 'M' || c == 'c' || c == 'C' ||
		c == 'b' || c == 'B' || c == 't' || c == 'T'
}

func isCompletionFollower(c byte) bool {
	switch c {
	case '+', '-', '−', '–', '×', '÷', '*', '/', '^', 'x', 'X', ')', '(', '=', '%':
		return true
	default:
		return false
	}
}

func isDigit(c byte) bool {
	return c >= '0' && c <= '9'
}

func isLetter(c byte) bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

func isSpace(c byte) bool {
	return c == ' ' || c == '\t' || c == '\n' || c == '\r'
}
