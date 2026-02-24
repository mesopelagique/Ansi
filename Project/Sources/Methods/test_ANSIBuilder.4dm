//%attributes = {}
// Test StringBuilder by roundtripping through TerminalParser

var $builder : cs.StringBuilder
var $parser : cs.TerminalParser
var $esc : Text
var $text : Text
var $result : Collection
var $seg : Object
var $semicolon : Collection
var $colon : Collection

$builder:=cs.StringBuilder.new()
$parser:=cs.TerminalParser.new()
$esc:=Char(27)

// --- 1. Basic chain: style -> text -> reset ---
$text:=cs.StringBuilder.new().bold().fgNamed("red").append("ERR").reset().append(" ok").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "1: bold+red then reset => 2 segments")
ASSERT($result[0].text="ERR"; "1: first segment text")
ASSERT($result[0].bold; "1: first segment is bold")
ASSERT($result[0].color="red"; "1: first segment has red fg")
ASSERT($result[1].text=" ok"; "1: second segment text")
ASSERT(Not($result[1].bold); "1: reset clears bold")
ASSERT($result[1].color=""; "1: reset clears fg color")

// --- 2. line/newline/clear helper behavior ---
$builder:=cs.StringBuilder.new().append("a").line("b").newline().append("c")
ASSERT($builder.toText()=("ab"+Char(10)+Char(10)+"c"); "2: line/newline composition")
$builder.clear().append("z")
ASSERT($builder.toText()="z"; "2: clear resets collected parts")

// --- 3. wrap() surrounds text with style and reset ---
$text:=cs.StringBuilder.new().wrap("X"; New collection(4; 34)).append("Y").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "3: wrap then plain text => 2 segments")
ASSERT($result[0].text="X"; "3: wrapped segment text")
ASSERT($result[0].underline; "3: wrapped segment underline")
ASSERT($result[0].color="blue"; "3: wrapped segment blue fg")
ASSERT($result[1].text="Y"; "3: trailing plain segment")
ASSERT(Not($result[1].underline); "3: reset after wrap removes underline")

// --- 4. 256-color and truecolor roundtrip ---
$text:=cs.StringBuilder.new().fgIndex(196).append("A").bgIndex(46).append("B").fgRGB(1; 2; 3).append("C").bgRGB(4; 5; 6).append("D").reset().toText()
$result:=$parser.parse($text)
ASSERT($result.length=4; "4: expected 4 styled text segments")
ASSERT($result[0].text="A"; "4: segment A")
ASSERT($result[0].color="#FF0000"; "4: fgIndex(196) -> #FF0000")
ASSERT($result[1].text="B"; "4: segment B")
ASSERT($result[1].bgColor="#00FF00"; "4: bgIndex(46) -> #00FF00")
ASSERT($result[2].text="C"; "4: segment C")
ASSERT($result[2].color="#010203"; "4: fgRGB parsed")
ASSERT($result[3].text="D"; "4: segment D")
ASSERT($result[3].bgColor="#040506"; "4: bgRGB parsed")

// --- 5. Named bright colors and aliases ---
$text:=cs.StringBuilder.new().fgNamed("bright-blue").append("x").bgNamed("light cyan").append("y").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "5: two segments for two style changes")
ASSERT($result[0].color="lightblue"; "5: bright-blue alias mapped")
ASSERT($result[1].bgColor="lightcyan"; "5: light cyan alias mapped")

// --- 6. Explicit style off codes ---
$builder:=cs.StringBuilder.new()
$builder.bold().dim().italic().underline().blink().inverse().hidden().strike().append("on")
$builder.noBoldDim().noItalic().noUnderline().noBlink().noInverse().noHidden().noStrike().append("off")
$text:=$builder.toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "6: style on/off should produce 2 segments")
$seg:=$result[0]
ASSERT($seg.bold & $seg.dim & $seg.italic & $seg.underline & $seg.blink & $seg.inverse & $seg.hidden & $seg.strikethrough; "6: all style flags are on")
$seg:=$result[1]
ASSERT(Not($seg.bold) & Not($seg.dim) & Not($seg.italic) & Not($seg.underline) & Not($seg.blink) & Not($seg.inverse) & Not($seg.hidden) & Not($seg.strikethrough); "6: all style flags are off")

// --- 7. Inspiration: colon notation should match semicolon notation ---
$semicolon:=$parser.parse($esc+"[38;5;50mX")
$colon:=$parser.parse($esc+"[38:5:50mX")
ASSERT($semicolon[0].color=$colon[0].color; "7: 38:5:50 equals 38;5;50")

$semicolon:=$parser.parse($esc+"[38;2;50;100;150mX")
$colon:=$parser.parse($esc+"[38:2::50:100:150mX")
ASSERT($semicolon[0].color=$colon[0].color; "7: 38:2::50:100:150 equals semicolon form")

$semicolon:=$parser.parse($esc+"[1;38;2;50;100;;4mZ")
$colon:=$parser.parse($esc+"[1;38:2::50:100:;4mZ")
ASSERT($semicolon[0].bold=$colon[0].bold; "7: bold unchanged with colon notation")
ASSERT($semicolon[0].underline=$colon[0].underline; "7: underline unchanged with colon notation")
ASSERT($semicolon[0].color=$colon[0].color; "7: fg color unchanged with colon notation")

// --- 8. raw() with OSC/DCS still roundtrips cleanly ---
$text:=cs.StringBuilder.new().append("A").raw($esc+"]0;Title"+Char(7)).append("B").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "8: OSC raw sequence ignored by parser")
ASSERT($result[0].text="A"; "8: text before OSC preserved")
ASSERT($result[1].text="B"; "8: text after OSC preserved")

$text:=cs.StringBuilder.new().append("Q").raw($esc+"Pabc"+$esc+Char(92)).append("R").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "8: DCS raw sequence ignored by parser")
ASSERT($result[0].text="Q"; "8: text before DCS preserved")
ASSERT($result[1].text="R"; "8: text after DCS preserved")

// --- 9. Hex helpers (set + text wrappers) ---
$text:=cs.StringBuilder.new().fgHex("#1a2b3c").append("H").bgHex("A0B0C0").append("I").reset().toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "9: fgHex/bgHex produce style changes")
ASSERT($result[0].color="#1A2B3C"; "9: fgHex parsed in uppercase hex")
ASSERT($result[1].bgColor="#A0B0C0"; "9: bgHex parsed")

$text:=cs.StringBuilder.new().fgHexText("#abc"; "X").append("Y").toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "9: fgHexText auto-resets style after wrapped text")
ASSERT($result[0].color="#AABBCC"; "9: #RGB shorthand expanded")
ASSERT($result[1].color=""; "9: auto reset after fgHexText")

// --- 10. styleText/applyStyle convenience (no manual terminator handling) ---
$builder:=cs.StringBuilder.new()
$builder.styleText("Warn"; New object("fgHex"; "#ff8800"; "bold"; True; "underline"; True))
$builder.append(" done")
$text:=$builder.toText()
$result:=$parser.parse($text)
ASSERT($result.length=2; "10: styleText wraps then resets")
ASSERT($result[0].color="#FF8800"; "10: styleText fgHex applied")
ASSERT($result[0].bold & $result[0].underline; "10: styleText boolean attrs applied")
ASSERT(Not($result[1].bold) & Not($result[1].underline) & ($result[1].color=""); "10: styleText reset prevents style leak")

// --- 11. applyStyle supports color index 0 (black) ---
$text:=cs.StringBuilder.new().applyStyle(New object("fgIndex"; 0)).append("k").toText()
$result:=$parser.parse($text)
ASSERT($result[0].color="black"; "11: applyStyle fgIndex=0 is preserved")

ALERT("All StringBuilder tests passed!")
