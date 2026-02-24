# LogFormatter

Level-aware log formatter for ANSI terminal output.

## Main public methods

Configuration:

- `setTheme`, `setCapabilities`
- `setOptions`
- `setMinLevel`
- `setLevelStyle`

Filtering and severity:

- `normalizeLevel`
- `getSeverity`
- `shouldLog`

Formatting:

- `format($level; $message; $timestamp; $meta)`
- `formatEntry($entry)`
- `formatBatch($entries)`
- `formatLines($entries)`
- `toLogPane($title; $entries; $width; $height; $formatter)`

## Supported levels by default

- `debug`
- `info`
- `notice`
- `success`
- `warn` / `warning`
- `error`
- `fatal`

## Entry object format

```4d
New object(\
    "level"; "error"; \
    "message"; "Timeout"; \
    "timestamp"; "2026-02-24 12:00:00"; \
    "meta"; New object("retry"; 3))
```

## Example

```4d
var $logf : cs.ansi.LogFormatter
var $line : Text

$logf:=cs.ansi.LogFormatter.new(cs.ansi.Theme.new("default"); $caps).setMinLevel("info")
$line:=$logf.format("error"; "Connection failed"; ""; New object("retry"; 2))
```
