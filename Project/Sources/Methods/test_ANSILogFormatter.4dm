//%attributes = {}
// Tests for LogFormatter

var $caps : cs.TerminalCapabilities
var $theme : cs.Theme
var $logf : cs.LogFormatter
var $parser : cs.TerminalParser
var $formatter : cs.Formatter
var $line : Text
var $plain : Text
var $parts : Collection
var $entries : Collection
var $batch : Text

$caps:=cs.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
$theme:=cs.Theme.new("default")
$logf:=cs.LogFormatter.new($theme; $caps)
$parser:=cs.TerminalParser.new()
$formatter:=cs.Formatter.new($theme; $caps)

// --- 1. Basic formatted line ---
$line:=$logf.format("error"; "Database unavailable"; "2026-02-24 12:00:00"; New object("retry"; 3))
$plain:=$parser.strip($line)
ASSERT(Position("2026-02-24 12:00:00"; $plain)>0; "1: timestamp is included")
ASSERT(Position("[ERROR]"; $plain)>0; "1: level label is included")
ASSERT(Position("Database unavailable"; $plain)>0; "1: message is included")
ASSERT(Position("retry=3"; $plain)>0; "1: meta object is appended")

$parts:=$parser.parse($line)
ASSERT($parts.length>=2; "1: line has styled segments")

// --- 2. Level filtering ---
$logf.setMinLevel("warn")
$line:=$logf.format("debug"; "hidden"; "2026-02-24"; Null)
ASSERT($line=""; "2: debug filtered when min level is warn")
$line:=$logf.format("error"; "shown"; "2026-02-24"; Null)
ASSERT($line#""; "2: error passes warn threshold")

// --- 3. Batch formatting from entry objects ---
$logf.setMinLevel("debug")
$entries:=New collection(\
New object("level"; "info"; "message"; "boot"; "timestamp"; "T1"; "meta"; Null); \
New object("level"; "warn"; "message"; "slow query"; "timestamp"; "T2"; "meta"; New object("ms"; 420)); \
New object("level"; "error"; "message"; "failed"; "timestamp"; "T3"; "meta"; New object("code"; 500)))
$batch:=$logf.formatBatch($entries)
$plain:=$parser.strip($batch)
ASSERT(Position("boot"; $plain)>0; "3: batch includes info entry")
ASSERT(Position("slow query"; $plain)>0; "3: batch includes warn entry")
ASSERT(Position("failed"; $plain)>0; "3: batch includes error entry")

// --- 4. No-color mode still preserves structure ---
$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256; "noColor"; "1"))
$logf.setCapabilities($caps)
$line:=$logf.format("error"; "plain mode"; "T4"; Null)
$parts:=$parser.parse($line)
var $i : Integer
For ($i; 0; $parts.length-1)
    ASSERT($parts[$i].color=""; "4: no-color mode has no fg colors")
    ASSERT($parts[$i].bgColor=""; "4: no-color mode has no bg colors")
End for

// --- 5. Pane integration ---
$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
$logf.setCapabilities($caps)
$line:=$logf.toLogPane("Service Logs"; $entries; 50; 8; $formatter)
$plain:=$parser.strip($line)
ASSERT(Position("Service Logs"; $plain)>0; "5: pane includes title")
ASSERT(Position("slow query"; $plain)>0; "5: pane includes formatted log line")

ALERT("All LogFormatter tests passed!")
