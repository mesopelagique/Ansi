//%attributes = {}
// Integration tests for TerminalCapabilities, Theme, TextMetrics

var $caps : cs.TerminalCapabilities
var $theme : cs.Theme
var $metrics : cs.TextMetrics
var $parser : cs.TerminalParser
var $result : Collection
var $styled : Text
var $style : Object
var $adapted : Object
var $text : Text
var $probe : Text

$caps:=cs.TerminalCapabilities.new()
$theme:=cs.Theme.new("default")
$metrics:=cs.TextMetrics.new()
$parser:=cs.TerminalParser.new()

// --- 1. Capability detection from snapshot ---
$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
ASSERT($caps.supportsTrueColor; "1: truecolor detected from COLORTERM")
ASSERT($caps.level=16777216; "1: level = truecolor")

$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256))
ASSERT($caps.supports256; "1: 256-color detected")
ASSERT(Not($caps.supportsTrueColor); "1: 256-color is not truecolor")

$caps.detectFromSnapshot(New object("term"; "xterm"; "colors"; 16))
ASSERT($caps.supportsAnsi; "1: ANSI detected for 16-color terminal")
ASSERT(Not($caps.supports256); "1: 16-color is not 256-color")

$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256; "noColor"; "1"))
ASSERT(Not($caps.supportsColor); "1: NO_COLOR disables colored output")

// --- 2. Capability detection from PTY output text ---
$probe:="TERM=xterm-256color"+Char(10)+"COLORTERM=truecolor"+Char(10)+"COLORS=256"+Char(10)
$caps.detectFromPTYOutput($probe)
ASSERT($caps.supportsTrueColor; "2: PTY output parser detects truecolor")
ASSERT($caps.term="xterm-256color"; "2: term parsed from PTY output")

// --- 3. Style adaptation by capability level ---
$style:=New object("fgHex"; "#33CC55"; "bgHex"; "#112233"; "bold"; True)

$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256))
$adapted:=$caps.adaptStyle($style)
ASSERT(OB Is defined($adapted; "fgIndex"); "3: 256-color adaptation adds fgIndex")
ASSERT(OB Is defined($adapted; "bgIndex"); "3: 256-color adaptation adds bgIndex")
ASSERT($adapted.bold; "3: non-color style attributes preserved")

$caps.detectFromSnapshot(New object("term"; "xterm"; "colors"; 16))
$adapted:=$caps.adaptStyle($style)
ASSERT(OB Is defined($adapted; "fgName"); "3: 16-color adaptation adds fgName")
ASSERT(OB Is defined($adapted; "bgName"); "3: 16-color adaptation adds bgName")
ASSERT(Not(OB Is defined($adapted; "fgIndex")); "3: 16-color adaptation removes index field")

$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256; "noColor"; "1"))
$adapted:=$caps.adaptStyle($style)
ASSERT(Not(OB Is defined($adapted; "fgName")); "3: no-color strips fg color fields")
ASSERT(Not(OB Is defined($adapted; "fgIndex")); "3: no-color strips fg index fields")
ASSERT($adapted.bold; "3: no-color keeps non-color attributes")

// --- 4. Theme semantic styles ---
$caps.detectFromSnapshot(New object("term"; "xterm"; "colors"; 16))
$styled:=$theme.styleText("error"; "Boom"; $caps)
$result:=$parser.parse($styled)
ASSERT($result.length=1; "4: themed text returns one styled segment")
ASSERT($result[0].color="red"; "4: error theme uses 16-color red fallback")
ASSERT($result[0].bold; "4: error theme keeps bold")

$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256; "noColor"; "1"))
$styled:=$theme.styleText("error"; "Boom"; $caps)
$result:=$parser.parse($styled)
ASSERT($result[0].color=""; "4: theme strips color when NO_COLOR is active")
ASSERT($result[0].bold; "4: theme still preserves emphasis")

$theme.setStyle("custom"; New object("fgHex"; "#123456"; "underline"; True))
$caps.detectFromSnapshot(New object("term"; "xterm-256color"; "colorterm"; "truecolor"; "colors"; 256))
$styled:=$theme.styleText("custom"; "X"; $caps)
$result:=$parser.parse($styled)
ASSERT($result[0].color="#123456"; "4: custom theme style uses fgHex in truecolor")
ASSERT($result[0].underline; "4: custom theme style preserves underline")

// --- 5. TextMetrics sequence-aware width helpers ---
$text:=cs.StringBuilder.new().fgNamed("red").append("Hello").reset().append("!").toText()
ASSERT($metrics.visibleLength($text)=6; "5: visible length ignores ANSI sequences")

var $truncated : Text
$truncated:=$metrics.truncate($text; 4; "..")
ASSERT($metrics.visibleLength($truncated)=4; "5: truncate keeps target visible width")
ASSERT($parser.strip($truncated)="He.."; "5: truncate keeps content + suffix")

var $padded : Text
$padded:=$metrics.padRight($text; 10; ".")
ASSERT($metrics.visibleLength($padded)=10; "5: padRight reaches target width")
ASSERT($parser.strip($padded)="Hello!...."; "5: padRight appends fill chars")

var $leftPadded : Text
$leftPadded:=$metrics.padLeft($text; 8; " ")
ASSERT($metrics.visibleLength($leftPadded)=8; "5: padLeft reaches target width")
ASSERT($parser.strip($leftPadded)="  Hello!"; "5: padLeft prepends fill chars")

var $centered : Text
$centered:=$metrics.center($text; 9; ".")
ASSERT($metrics.visibleLength($centered)=9; "5: center reaches target width")

var $fit : Text
$fit:=$metrics.fit($text; 5; ".."; ".")
ASSERT($metrics.visibleLength($fit)=5; "5: fit returns exact width")
ASSERT($parser.strip($fit)="Hel.."; "5: fit truncates with suffix")

ALERT("All ANSI toolkit tests passed!")
