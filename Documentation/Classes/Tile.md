# Tile

Tile tree and split layout engine for terminal dashboards.

## Main ideas

- `HSplit`: vertical stacking of child tiles (rows)
- `VSplit`: horizontal stacking of child tiles (columns)
- Leaf tile kinds: `leaf`, `gauge`, `sparkline`, `table`, `log`

## Main public methods

Configuration:

- `setTitle`, `setStyle`, `setBoxed`, `setLayout`

Leaf kinds:

- `setLeaf`
- `setGauge`
- `setSparkline`
- `setTable`
- `setLog`

Split kinds:

- `setHSplit`
- `setVSplit`
- `add($child; $weight; $fixed; $minSize)`

Render:

- `render($formatter; $width; $height) : Collection`

## Layout sizing model

Each child can define:

- `fixed` size (if `> 0`)
- otherwise `minSize` + weighted share from remaining space (`weight`)

## Example

```4d
var $root : cs.ansi.Tile
$root:=cs.ansi.Tile.new().setVSplit()
$root.add(cs.ansi.Tile.new().setGauge("CPU"; 72).setTitle("CPU").setBoxed(True); 1; 0; 4)
$root.add(cs.ansi.Tile.new().setLog(New collection("boot"; "ready")).setTitle("Logs").setBoxed(True); 2; 0; 6)
```
