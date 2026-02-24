# ANSI Toolkit for 4D

This project now includes a full ANSI/terminal toolkit for building colored output, parsing terminal text, formatting dashboards, and rendering efficient terminal updates.

## What is included

- [TerminalParser](Documentation/Classes/TerminalParser.md)
- [StringBuilder](Documentation/Classes/StringBuilder.md)
- [TerminalCapabilities](Documentation/Classes/TerminalCapabilities.md)
- [Theme](Documentation/Classes/Theme.md)
- [TextMetrics](Documentation/Classes/TextMetrics.md)
- [Formatter](Documentation/Classes/Formatter.md)
- [Tile](Documentation/Classes/Tile.md)
- [FrameBuffer](Documentation/Classes/FrameBuffer.md)
- [LogFormatter](Documentation/Classes/LogFormatter.md)

## Quick start

### 1. Build ANSI output

```4d
var $text:=cs.ansi.StringBuilder.new()\
    .bold()\
    .fgHex("#FF8800")\
    .append("Warning")\
    .reset()\
    .append(" ok")\
    .toText()
```

### 2. Parse ANSI output

```4d
var $segments : Collection:=cs.ansi.TerminalParser.new().parse($text)
```

### 3. Detect terminal capabilities

```4d
var $caps:=cs.ansi.TerminalCapabilities.new().detectFromSnapshot(New object(\
    "term"; "xterm-256color"; \
    "colorterm"; "truecolor"; \
    "colors"; 256))
```

### 4. Use semantic theme styles

```4d
var $theme:=cs.ansi.Theme.new("default")
var $line:=$theme.styleText("error"; "Build failed"; $caps)
```

### 5. Format dashboard widgets

```4d
var $formatter:=cs.ansi.Formatter.new($theme; $caps)

var $gauge : Text:=$formatter.gauge(72; 20; "CPU")
```

### 6. Build split layouts and patch terminal efficiently

```4d
var $root:=cs.ansi.Tile.new().setVSplit()
$root.add(cs.ansi.Tile.new().setGauge("CPU"; 72).setBoxed(True).setTitle("CPU"); 1; 0; 4)
$root.add(cs.ansi.Tile.new().setLog(New collection("boot"; "ready")).setBoxed(True).setTitle("Logs"); 2; 0; 6)

var $lines:=$root.render($formatter; 80; 20)

var $fb:=cs.ansi.FrameBuffer.new()
var $patch:=$fb.patch($lines)
```

### 7. Format logs by level

```4d
var $logf:=cs.ansi.LogFormatter.new($theme; $caps).setMinLevel("info")

var $entry : Text:=$logf.format("error"; "Connection timeout"; ""; New object("retry"; 2))
```

## Tests

The ANSI toolkit is covered by these test methods:

- `test_ANSIParser`
- `test_ANSIBuilder`
- `test_ANSIToolkit`
- `test_Formatter`
- `test_ANSILayout`
- `test_LogFormatter`

## Notes

- `NO_COLOR` support is handled in `TerminalCapabilities`.
- Theme styles are capability-aware and can downgrade from truecolor to 256/16/no-color.
- `TextMetrics` keeps ANSI codes while computing visible width/padding/truncation.
