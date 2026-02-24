# TerminalCapabilities

Detects terminal color capability and adapts styles to terminal limits.

## Main public methods

- `detectFromSnapshot($snapshot : Object)`
- `detectFromPTYOutput($text : Text)`
- `probeFromPTY($pty : cs.PTY; $timeoutMs : Integer)`
- `adaptStyle($style : Object) : Object`
- `toObject() : Object`

## Capability properties

- `supportsAnsi`
- `supportsColor`
- `supports256`
- `supportsTrueColor`
- `level` (`0`, `16`, `256`, `16777216`)
- `term`, `colorterm`, `colors`, `noColor`

## Detection sources

### Snapshot

Provide known values (`TERM`, `COLORTERM`, `colors`, `NO_COLOR`) manually.

### PTY output parsing

Parse lines such as:

- `TERM=xterm-256color`
- `COLORTERM=truecolor`
- `NO_COLOR=1`
- `COLORS=256`

### Active PTY probe

Runs a small shell probe through PTY and parses the output.

## Style adaptation

`adaptStyle` preserves non-color style flags and downgrades color fields in this order:

- truecolor: keep as-is
- 256-color: use `fgIndex/bgIndex`
- 16-color: use `fgName/bgName`
- no-color: remove color fields

## Example

```4d
var $caps : cs.ansi.TerminalCapabilities
var $style : Object
var $adapted : Object

$caps:=cs.ansi.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm"; "colors"; 16))
$style:=New object("fgHex"; "#33CC55"; "bold"; True)
$adapted:=$caps.adaptStyle($style)
```
