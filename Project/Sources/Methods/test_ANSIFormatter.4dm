//%attributes = {}
// Tests for Formatter dashboard-style helpers

var $caps : cs.TerminalCapabilities
var $formatter : cs.Formatter
var $parser : cs.TerminalParser
var $metrics : cs.TextMetrics
var $text : Text
var $plain : Text
var $segments : Collection
var $i : Integer
var $hasColor : Boolean

$caps:=cs.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
$formatter:=cs.Formatter.new(Null; $caps)
$parser:=cs.TerminalParser.new()
$metrics:=cs.TextMetrics.new()

// --- 1. Gauge formatting ---
$text:=$formatter.gauge(72; 12; "CPU")
$plain:=$parser.strip($text)
ASSERT(Position("CPU ["; $plain)>0; "1: gauge contains label and opening bracket")
ASSERT(Position("%"; $plain)>0; "1: gauge contains percentage")

$segments:=$parser.parse($text)
$hasColor:=False
For ($i; 0; $segments.length-1)
    If (($segments[$i].color#"") | ($segments[$i].bgColor#""))
        $hasColor:=True
    End if
End for
ASSERT($hasColor; "1: gauge includes colored segments when color is supported")

// --- 2. Sparkline formatting ---
var $values : Collection
$values:=New collection(10; 20; 35; 60; 80; 50; 30; 90; 70; 40)
$text:=$formatter.sparkline($values; 8)
ASSERT($metrics.visibleLength($text)=8; "2: sparkline visible length matches requested width")

// --- 3. Box formatting ---
var $boxLines : Collection
$boxLines:=New collection("line one"; "line two")
$text:=$formatter.box("Status"; $boxLines; 18; "accent")
$plain:=$parser.strip($text)
ASSERT(Position("┌"; $plain)>0; "3: box contains top-left border")
ASSERT(Position("┘"; $plain)>0; "3: box contains bottom-right border")
ASSERT(Position("Status"; $plain)>0; "3: box contains title")
ASSERT(Position("line one"; $plain)>0; "3: box contains first line")

// --- 4. Table formatting ---
var $headers : Collection
var $rows : Collection
$headers:=New collection("Name"; "Value")
$rows:=New collection(New collection("CPU"; "72%"); New collection("Mem"; "43%"))
$text:=$formatter.table($headers; $rows; New collection)
$plain:=$parser.strip($text)
ASSERT(Position("Name"; $plain)>0; "4: table contains header")
ASSERT(Position("CPU"; $plain)>0; "4: table contains first row")
ASSERT(Position("Mem"; $plain)>0; "4: table contains second row")
ASSERT(Position("┬"; $plain)>0; "4: table contains separators")

// --- 5. Log pane formatting ---
var $logs : Collection
$logs:=New collection("entry 1"; "entry 2"; "entry 3"; "entry 4")
$text:=$formatter.logPane("Logs"; $logs; 24; 6)
$plain:=$parser.strip($text)
ASSERT(Position("Logs"; $plain)>0; "5: log pane contains title")
ASSERT(Position("entry 4"; $plain)>0; "5: log pane keeps latest entries")

// --- 6. No-color fallback keeps structure but removes colors ---
$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256; "noColor"; "1"))
$formatter.setCapabilities($caps)
$text:=$formatter.gauge(90; 10; "IO")
$segments:=$parser.parse($text)
For ($i; 0; $segments.length-1)
    ASSERT($segments[$i].color=""; "6: no-color gauge has empty fg color")
    ASSERT($segments[$i].bgColor=""; "6: no-color gauge has empty bg color")
End for

ALERT("All Formatter tests passed!")
