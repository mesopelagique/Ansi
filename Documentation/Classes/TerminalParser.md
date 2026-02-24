# TerminalParser

Parses terminal text with ANSI/control sequences into styled segments.

## Main public methods

- `parse($text : Text) : Collection`
- `strip($text : Text) : Text`
- `toHTML($text : Text) : Text`

## Segment model

Each parsed segment is an object with:

- `text`
- `color`
- `bgColor`
- `bold`
- `dim`
- `italic`
- `underline`
- `inverse`
- `strikethrough`
- `blink`
- `hidden`

## Supported sequences

- CSI SGR (`ESC[...m`)
- OSC strings
- DCS/APC/PM/SOS strings
- C1 control variants
- 16-color, 256-color (`38;5;n`, `48;5;n`)
- truecolor (`38;2;r;g;b`, `48;2;r;g;b`)
- mixed colon notation compatibility for extended colors

## Example

```4d
var $parser : cs.ansi.TerminalParser
var $nodes : Collection

$parser:=cs.ansi.TerminalParser.new()
$nodes:=$parser.parse(Char(27)+"[31mRed"+Char(27)+"[0m")
```

## Notes

- Designed for robust parsing of PTY output.
- `toHTML` is useful for UI previews and logs.
