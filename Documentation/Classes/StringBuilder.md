# StringBuilder

Fluent builder for generating ANSI decorated text.

## Main public methods

Core:

- `append`, `line`, `newline`, `raw`
- `sgr`, `reset`, `toText`, `build`, `clear`

Style on/off:

- `bold`, `dim`, `italic`, `underline`, `blink`, `inverse`, `hidden`, `strike`
- `noBoldDim`, `noItalic`, `noUnderline`, `noBlink`, `noInverse`, `noHidden`, `noStrike`

Colors:

- `fgNamed`, `bgNamed`
- `fgIndex`, `bgIndex`
- `fgRGB`, `bgRGB`
- `fgHex`, `bgHex`

Convenience auto-reset wrappers:

- `wrap`
- `styleText`
- `fgText`, `bgText`
- `fgRGBText`, `bgRGBText`
- `fgHexText`, `bgHexText`

Generic style object:

- `applyStyle($style : Object)`

## Style object keys

- color fields: `fgName`, `bgName`, `fgIndex`, `bgIndex`, `fgRGB`, `bgRGB`, `fgHex`, `bgHex`
- flags: `bold`, `dim`, `italic`, `underline`, `blink`, `inverse`, `hidden`, `strike`, `strikethrough`
- `reset`

## Example

```4d
var $text : Text
$text:=cs.ansi.StringBuilder.new()\
    .fgHexText("#ff8800"; "Warn")\
    .append(" ")\
    .styleText("ok"; New object("fgName"; "green"; "bold"; True))\
    .toText()
```

## Notes

- Hex supports `#RRGGBB`, `RRGGBB`, and `#RGB`.
- Wrapper methods automatically append reset.
