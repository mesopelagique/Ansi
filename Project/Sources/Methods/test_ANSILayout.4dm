//%attributes = {}
// Tests for Tile layout engine and FrameBuffer diff renderer

var $caps : cs.TerminalCapabilities
var $formatter : cs.Formatter
var $metrics : cs.TextMetrics
var $parser : cs.TerminalParser
var $root : cs.Tile
var $left : cs.Tile
var $right : cs.Tile
var $spark : cs.Tile
var $logs : cs.Tile
var $lines : Collection
var $i : Integer

$caps:=cs.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
$formatter:=cs.Formatter.new(Null; $caps)
$metrics:=cs.TextMetrics.new()
$parser:=cs.TerminalParser.new()

// --- 1. Build a dashing-like layout tree and render ---
$root:=cs.Tile.new().setVSplit()

$left:=cs.Tile.new().setGauge("CPU"; 72).setTitle("CPU").setBoxed(True).setStyle("accent")
$right:=cs.Tile.new().setHSplit()

$spark:=cs.Tile.new().setSparkline(New collection(10; 20; 40; 70; 90; 65; 50; 30)).setTitle("Load").setBoxed(True).setStyle("info")
$logs:=cs.Tile.new().setLog(New collection("boot"; "db ready"; "workers online"; "listening")).setTitle("Logs").setBoxed(True).setStyle("muted")

$right.add($spark; 1; 0; 4)
$right.add($logs; 2; 0; 6)

$root.add($left; 1; 0; 6)
$root.add($right; 2; 0; 8)

$lines:=$root.render($formatter; 60; 16)
ASSERT($lines.length=16; "1: layout render returns expected number of rows")

For ($i; 0; $lines.length-1)
    ASSERT($metrics.visibleLength($lines[$i])=60; "1: each rendered row matches requested width")
End for

var $flat : Text
$flat:=String($lines[0])+String($lines[1])+String($lines[2])+String($lines[3])
ASSERT(Position("CPU"; $parser.strip($flat))>0; "1: gauge panel title appears in rendered layout")

// --- 2. Split sizing with fixed + flexible child ---
var $split : cs.Tile
var $a : cs.Tile
var $b : cs.Tile
var $row : Text

$split:=cs.Tile.new().setVSplit()
$a:=cs.Tile.new().setLeaf(New collection("LLLLLLLLLLLL"))
$b:=cs.Tile.new().setLeaf(New collection("RRRR"))
$split.add($a; 1; 10; 1)
$split.add($b; 1; 0; 1)

$lines:=$split.render($formatter; 20; 1)
$row:=$parser.strip($lines[0])
ASSERT(Length($row)=20; "2: split row width is exact")
ASSERT(Substring($row; 1; 10)="LLLLLLLLLL"; "2: fixed-width pane uses first 10 cols")
ASSERT(Substring($row; 11; 4)="RRRR"; "2: flexible pane occupies remaining cols")

// --- 3. Frame buffer diff/patch behavior ---
var $fb : cs.FrameBuffer
var $full : Text
var $diff : Collection
var $patch : Text

$fb:=cs.FrameBuffer.new()
$full:=$fb.full($lines)
ASSERT(Position(Char(27)+"[H"; $full)>0; "3: full render includes cursor-home sequence")

$diff:=$fb.diff($lines)
ASSERT($diff.length=0; "3: no changes after full render with same lines")

// Change one leaf and ensure diff detects updates
$b.setLeaf(New collection("ZZZZ"))
$lines:=$split.render($formatter; 20; 1)
$diff:=$fb.diff($lines)
ASSERT($diff.length>0; "3: diff detects updated lines")

$patch:=$fb.patch($lines)
ASSERT(Position(Char(27)+"["; $patch)>0; "3: patch contains cursor movement CSI")

$diff:=$fb.diff($lines)
ASSERT($diff.length=0; "3: no changes after applying patch baseline")

ALERT("All ANSILayout tests passed!")
