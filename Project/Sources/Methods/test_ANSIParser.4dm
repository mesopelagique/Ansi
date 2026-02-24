//%attributes = {}
// Test the TerminalParser class

var $parser : cs.TerminalParser
$parser:=cs.TerminalParser.new()
var $result : Collection
var $seg : Object
var $esc : Text
$esc:=Char(27)

// --- 1. Plain text (no ANSI codes) ---
$result:=$parser.parse("Hello world")
ASSERT($result.length=1; "1: plain text -> 1 segment")
ASSERT($result[0].text="Hello world"; "1: correct text")
ASSERT($result[0].color=""; "1: no color")
ASSERT(Not($result[0].bold); "1: not bold")

// --- 2. Empty string ---
$result:=$parser.parse("")
ASSERT($result.length=0; "2: empty string -> 0 segments")

// --- 3. Simple foreground color ---
// ESC[31m = red, ESC[0m = reset; no text after reset -> 1 segment
$result:=$parser.parse($esc+"[31mRed text"+$esc+"[0m")
ASSERT($result.length=1; "3: red + reset -> 1 segment (no text after reset)")
ASSERT($result[0].text="Red text"; "3: text is 'Red text'")
ASSERT($result[0].color="red"; "3: color is red")

// --- 4. Bold + Color combined (semicolon-separated codes) ---
$result:=$parser.parse($esc+"[1;32mBold Green"+$esc+"[0m")
$seg:=$result[0]
ASSERT($seg.text="Bold Green"; "4: text is 'Bold Green'")
ASSERT($seg.bold; "4: bold flag set")
ASSERT($seg.color="green"; "4: color is green")

// --- 5. Multiple text segments separated by resets ---
$result:=$parser.parse("before"+$esc+"[31mred"+$esc+"[0mafter")
ASSERT($result.length=3; "5: 3 segments: before / red / after")
ASSERT($result[0].text="before"; "5: seg[0] = 'before'")
ASSERT($result[1].text="red"; "5: seg[1] = 'red'")
ASSERT($result[1].color="red"; "5: seg[1] color is red")
ASSERT($result[2].text="after"; "5: seg[2] = 'after'")
ASSERT($result[2].color=""; "5: seg[2] color reset to empty")
ASSERT(Not($result[2].bold); "5: seg[2] bold reset to false")

// --- 6. Bright foreground colors (90-97) ---
$result:=$parser.parse($esc+"[91mBright Red")
ASSERT($result[0].color="lightcoral"; "6: bright red (91) -> lightcoral")
$result:=$parser.parse($esc+"[92mBright Green")
ASSERT($result[0].color="lightgreen"; "6: bright green (92) -> lightgreen")

// --- 7. Background color ---
$result:=$parser.parse($esc+"[41mRed BG")
ASSERT($result[0].bgColor="red"; "7: bg red (41) -> bgColor=red")
$result:=$parser.parse($esc+"[44mBlue BG")
ASSERT($result[0].bgColor="blue"; "7: bg blue (44) -> bgColor=blue")

// --- 8. Bright background colors (100-107) ---
$result:=$parser.parse($esc+"[101mBright Red BG")
ASSERT($result[0].bgColor="lightcoral"; "8: bright bg red (101) -> lightcoral")

// --- 9. Underline and italic combined ---
$result:=$parser.parse($esc+"[4;3mUnderline Italic")
$seg:=$result[0]
ASSERT($seg.underline; "9: underline flag set")
ASSERT($seg.italic; "9: italic flag set")
ASSERT(Not($seg.bold); "9: bold not set")

// --- 10. Strikethrough ---
$result:=$parser.parse($esc+"[9mStrikethrough")
ASSERT($result[0].strikethrough; "10: strikethrough (9) flag set")

// --- 11. Inverse ---
$result:=$parser.parse($esc+"[7mInverse")
ASSERT($result[0].inverse; "11: inverse (7) flag set")

// --- 12. Reset clears all attributes ---
$result:=$parser.parse($esc+"[1;3;4mFormatted"+$esc+"[0mNormal")
ASSERT($result[0].bold; "12: bold set before reset")
ASSERT($result[0].italic; "12: italic set before reset")
ASSERT($result[0].underline; "12: underline set before reset")
$seg:=$result[1]
ASSERT(Not($seg.bold); "12: bold cleared after reset")
ASSERT(Not($seg.italic); "12: italic cleared after reset")
ASSERT(Not($seg.underline); "12: underline cleared after reset")
ASSERT($seg.color=""; "12: color cleared after reset")

// --- 13. Turn-off codes (22, 23, 24) ---
$result:=$parser.parse($esc+"[1mBold"+$esc+"[22mNot bold")
ASSERT($result[0].bold; "13: bold set")
ASSERT(Not($result[1].bold); "13: bold off via code 22")
$result:=$parser.parse($esc+"[3mItalic"+$esc+"[23mNot italic")
ASSERT($result[0].italic; "13: italic set")
ASSERT(Not($result[1].italic); "13: italic off via code 23")

// --- 14. OSC sequence (window title) stripped, text preserved ---
$result:=$parser.parse($esc+"]0;My Title"+Char(7)+"Normal text")
ASSERT($result.length=1; "14: OSC stripped -> 1 segment")
ASSERT($result[0].text="Normal text"; "14: text preserved after OSC")

// --- 15. OSC with ST terminator (ESC \) ---
$result:=$parser.parse($esc+"]0;Title"+$esc+Char(92)+"Normal text")
ASSERT($result.length=1; "15: OSC with ST terminator -> 1 segment")
ASSERT($result[0].text="Normal text"; "15: text after OSC+ST preserved")

// --- 16. ESC(B charset sequences skipped ---
$result:=$parser.parse($esc+"(Bnormal text")
ASSERT($result.length=1; "16: ESC(B charset skipped")
ASSERT($result[0].text="normal text"; "16: text after ESC(B preserved")

// --- 17. Application keypad sequences (ESC=) skipped ---
$result:=$parser.parse($esc+"=keypad")
ASSERT($result[0].text="keypad"; "17: ESC= skipped, text preserved")

// --- 18. Incomplete/truncated CSI sequence (graceful handling) ---
// ESC[ with no terminator — parser skips the ESC, text before is preserved
$result:=$parser.parse("text"+$esc+"[")
ASSERT($result.length=1; "18: incomplete CSI -> 1 segment")
ASSERT($result[0].text="text"; "18: text before incomplete CSI preserved")

// --- 19. Unknown ESC sequence (graceful) ---
$result:=$parser.parse("a"+$esc+"Xb")
ASSERT($result.length>=1; "19: graceful unknown ESC")
ASSERT($result[0].text="a"; "19: text before unknown ESC preserved")

// --- 20. strip() removes all ANSI codes ---
var $stripped : Text
$stripped:=$parser.strip("Hello "+$esc+"[31mWorld"+$esc+"[0m")
ASSERT($stripped="Hello World"; "20: strip removes color codes")
$stripped:=$parser.strip($esc+"[1;4mBold Underline"+$esc+"[0m text")
ASSERT($stripped="Bold Underline text"; "20: strip removes all attribute codes")

// --- 21. strip() on plain text is identity ---
$stripped:=$parser.strip("plain text")
ASSERT($stripped="plain text"; "21: strip on plain text unchanged")

// --- 22. strip() on empty string ---
$stripped:=$parser.strip("")
ASSERT($stripped=""; "22: strip on empty string")

// --- 23. toHTML() produces styled span with monospace wrapper ---
var $html : Text
$html:=$parser.toHTML($esc+"[31mRed"+$esc+"[0m")
ASSERT(Position("color: red"; $html)>0; "23: toHTML has red color style")
ASSERT(Position("Red"; $html)>0; "23: toHTML contains text")
ASSERT(Position("<span"; $html)>0; "23: toHTML uses span tags")
ASSERT(Position("monospace"; $html)>0; "23: toHTML wraps in monospace container")

// --- 24. toHTML() bold ---
$html:=$parser.toHTML($esc+"[1mBold text"+$esc+"[0m")
ASSERT(Position("font-weight: bold"; $html)>0; "24: toHTML bold -> font-weight: bold")

// --- 25. toHTML() italic ---
$html:=$parser.toHTML($esc+"[3mItalic"+$esc+"[0m")
ASSERT(Position("font-style: italic"; $html)>0; "25: toHTML italic -> font-style: italic")

// --- 26. toHTML() underline ---
$html:=$parser.toHTML($esc+"[4mUnderlined"+$esc+"[0m")
ASSERT(Position("text-decoration: underline"; $html)>0; "26: toHTML underline")

// --- 27. toHTML() escapes HTML entities ---
$html:=$parser.toHTML("<b>not bold</b> & more")
ASSERT(Position("<b>"; $html)=0; "27: raw < > not unescaped in output")
ASSERT(Position("&lt;b&gt;"; $html)>0; "27: < > escaped as &lt; &gt;")
ASSERT(Position("&amp;"; $html)>0; "27: & escaped as &amp;")

// --- 28. toHTML() handles newlines ---
$html:=$parser.toHTML("line1"+Char(10)+"line2")
ASSERT(Position("<br/>"; $html)>0; "28: toHTML converts newline to <br/>")

// --- 29. toHTML() underline + strikethrough both appear ---
// NOTE: toHTML currently emits redundant text-decoration declarations when both are set;
// the combined "underline line-through" at the end should win in CSS
$html:=$parser.toHTML($esc+"[4;9mUnderline+Strike")
ASSERT(Position("underline"; $html)>0; "29: toHTML has underline when both set")
ASSERT(Position("line-through"; $html)>0; "29: toHTML has line-through when both set")

// --- 30. Default color reset codes (39, 49) ---
$result:=$parser.parse($esc+"[31mRed"+$esc+"[39mDefault FG")
ASSERT($result[0].color="red"; "30: color set to red")
ASSERT($result[1].color=""; "30: ESC[39m resets FG color to empty")
$result:=$parser.parse($esc+"[41mRed BG"+$esc+"[49mDefault BG")
ASSERT($result[0].bgColor="red"; "30: bgColor set to red")
ASSERT($result[1].bgColor=""; "30: ESC[49m resets BG color to empty")

// --- 31. 256-color palette support (38;5;n / 48;5;n) ---
$result:=$parser.parse($esc+"[38;5;196mPalette FG")
ASSERT($result[0].color="#FF0000"; "31: xterm palette 196 -> #FF0000")
$result:=$parser.parse($esc+"[48;5;46mPalette BG")
ASSERT($result[0].bgColor="#00FF00"; "31: xterm palette 46 -> #00FF00")

// --- 32. True color support (38;2;r;g;b / 48;2;r;g;b) ---
$result:=$parser.parse($esc+"[38;2;12;34;56mRGB FG")
ASSERT($result[0].color="#0C2238"; "32: truecolor fg parsed")
$result:=$parser.parse($esc+"[48;2;1;2;3mRGB BG")
ASSERT($result[0].bgColor="#010203"; "32: truecolor bg parsed")

// --- 33. DCS/APC control strings are ignored ---
$result:=$parser.parse("x"+$esc+"P12345"+$esc+"\y")
ASSERT($result.length=2; "33: DCS skipped and surrounding text preserved")
ASSERT($result[0].text="x"; "33: text before DCS preserved")
ASSERT($result[1].text="y"; "33: text after DCS preserved")
$result:=$parser.parse("a"+$esc+"_hidden"+$esc+"\b")
ASSERT($result.length=2; "33: APC skipped")
ASSERT($result[0].text="a"; "33: text before APC preserved")
ASSERT($result[1].text="b"; "33: text after APC preserved")

// --- 34. OSC 8 hyperlink sequence is stripped ---
$result:=$parser.parse($esc+"]8;;https://example.com"+Char(7)+"link"+$esc+"]8;;"+Char(7))
ASSERT($result.length=1; "34: OSC-8 hyperlink sequences stripped")
ASSERT($result[0].text="link"; "34: hyperlink text preserved")

// --- 35. StringBuilder fluent API ---
var $builder : cs.StringBuilder
var $built : Text
$builder:=cs.StringBuilder.new()
$built:=$builder.bold().fgNamed("red").append("ERR").reset().append(" ok").toText()
ASSERT(Position($esc+"[1m"; $built)>0; "35: builder emits bold sequence")
ASSERT(Position($esc+"[31m"; $built)>0; "35: builder emits named color")
ASSERT(Position("ERR"; $built)>0; "35: builder keeps content")
ASSERT(Position($esc+"[0m"; $built)>0; "35: builder emits reset")

// --- 36. Builder and parser interop (256 + truecolor) ---
$built:=cs.StringBuilder.new().fgIndex(196).append("A").bgRGB(1; 2; 3).append("B").reset().toText()
$result:=$parser.parse($built)
ASSERT($result.length=2; "36: built string parsed as two segments")
ASSERT($result[0].color="#FF0000"; "36: fgIndex(196) parsed")
ASSERT($result[1].bgColor="#010203"; "36: bgRGB parsed")

ALERT("All TerminalParser tests passed!")
