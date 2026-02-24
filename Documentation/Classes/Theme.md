# Theme

Semantic style registry (`error`, `warning`, `success`, etc.) with capability-aware resolution.

## Main public methods

- `setStyle`, `getStyle`, `hasStyle`, `listStyles`
- `setCapabilities`
- `resolveStyle`
- `applyToBuilder`
- `styleText`, `format`

## Default semantic styles

- `error`
- `warning`
- `success`
- `info`
- `muted`
- `accent`
- `title`

Each default style includes truecolor, 256-color, and 16-color fallback fields.

## Example

```4d
var $theme : cs.ansi.Theme
var $caps : cs.ansi.TerminalCapabilities
var $line : Text

$theme:=cs.ansi.Theme.new("default")
$caps:=cs.ansi.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm"; "colors"; 16))
$line:=$theme.styleText("error"; "Build failed"; $caps)
```
