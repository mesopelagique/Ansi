# TextMetrics

Sequence-aware text width and alignment helper.

## Main public methods

- `strip`
- `visibleLength`
- `padRight`
- `padLeft`
- `center`
- `truncate`
- `fit`

## Behavior

- Visible width is computed on plain text (ANSI removed).
- Padding keeps existing ANSI sequences intact.
- Truncation preserves style around kept content.

## Example

```4d
var $m : cs.ansi.TextMetrics
var $s : Text

$m:=cs.ansi.TextMetrics.new()
$s:=cs.ansi.StringBuilder.new().fgNamed("red").append("Hello").reset().append("!").toText()

// Returns 6
var $w : Integer
$w:=$m.visibleLength($s)
```
