# Formatter

High-level formatter for dashboard-like terminal text blocks.

## Main public methods

- `gauge($value; $width; $label)`
- `sparkline($values; $width)`
- `box($title; $lines; $width; $styleName)`
- `logPane($title; $logs; $width; $height)`
- `table($headers; $rows; $widths)`

Capability helpers:

- `setTheme`, `setCapabilities`
- `detectCapabilitiesFromPTYOutput`
- `probeCapabilitiesFromPTY`

## Example

```4d
var $f : cs.ansi.Formatter
$f:=cs.ansi.Formatter.new(Null; cs.ansi.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256)))

var $txt : Text
$txt:=$f.gauge(72; 20; "CPU")
```

## Notes

- Uses `Theme` and `TerminalCapabilities` for semantic color downgrading.
- Intended as a lightweight building block (not a full curses framework).
