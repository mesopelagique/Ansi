# FrameBuffer

Tracks previous rendered lines and generates efficient terminal patches.

## Main public methods

- `full($lines) : Text`
- `diff($lines) : Collection`
- `patch($lines) : Text`
- `apply($lines)`
- `reset()`

## Patch strategy

- Compare current lines with previous lines
- Emit updates only for changed line numbers
- Use cursor movement + clear line (`CSI <line>;1H`, `CSI 2K`) + new content

## Example

```4d
var $fb : cs.ansi.FrameBuffer
var $patch : Text

$fb:=cs.ansi.FrameBuffer.new()
$patch:=$fb.patch($renderedLines)
```
