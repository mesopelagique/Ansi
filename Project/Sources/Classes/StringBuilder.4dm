property parts : Collection
property esc : Text

Class constructor
    This.parts:=New collection
    This.esc:=Char(27)
    
Function clear() : cs.StringBuilder
    This.parts:=New collection
    return This
    
Function append($text : Text) : cs.StringBuilder
    This.parts.push($text)
    return This
    
Function raw($sequence : Text) : cs.StringBuilder
    This.parts.push($sequence)
    return This
    
Function line($text : Text) : cs.StringBuilder
    This.parts.push($text+Char(10))
    return This
    
Function newline() : cs.StringBuilder
    This.parts.push(Char(10))
    return This
    
Function sgr($codes : Collection) : cs.StringBuilder
    If (($codes=Null) | ($codes.length=0))
        return This.reset()
    End if
    
    This.parts.push(This.esc+"["+This._joinCodes($codes)+"m")
    return This
    
Function reset() : cs.StringBuilder
    return This.sgr(New collection(0))
    
Function bold() : cs.StringBuilder
    return This.sgr(New collection(1))
    
Function dim() : cs.StringBuilder
    return This.sgr(New collection(2))
    
Function italic() : cs.StringBuilder
    return This.sgr(New collection(3))
    
Function underline() : cs.StringBuilder
    return This.sgr(New collection(4))
    
Function blink() : cs.StringBuilder
    return This.sgr(New collection(5))
    
Function inverse() : cs.StringBuilder
    return This.sgr(New collection(7))
    
Function hidden() : cs.StringBuilder
    return This.sgr(New collection(8))
    
Function strike() : cs.StringBuilder
    return This.sgr(New collection(9))
    
Function noBoldDim() : cs.StringBuilder
    return This.sgr(New collection(22))
    
Function noItalic() : cs.StringBuilder
    return This.sgr(New collection(23))
    
Function noUnderline() : cs.StringBuilder
    return This.sgr(New collection(24))
    
Function noBlink() : cs.StringBuilder
    return This.sgr(New collection(25))
    
Function noInverse() : cs.StringBuilder
    return This.sgr(New collection(27))
    
Function noHidden() : cs.StringBuilder
    return This.sgr(New collection(28))
    
Function noStrike() : cs.StringBuilder
    return This.sgr(New collection(29))
    
Function fgNamed($name : Text) : cs.StringBuilder
    var $code : Integer
    $code:=This._namedColorToCode($name; True)
    If ($code#-1)
        return This.sgr(New collection($code))
    End if
    return This
    
Function bgNamed($name : Text) : cs.StringBuilder
    var $code : Integer
    $code:=This._namedColorToCode($name; False)
    If ($code#-1)
        return This.sgr(New collection($code))
    End if
    return This
    
Function fgIndex($index : Integer) : cs.StringBuilder
    return This.sgr(New collection(38; 5; This._clampByte($index)))
    
Function bgIndex($index : Integer) : cs.StringBuilder
    return This.sgr(New collection(48; 5; This._clampByte($index)))
    
Function fgRGB($r : Integer; $g : Integer; $b : Integer) : cs.StringBuilder
    return This.sgr(New collection(38; 2; This._clampByte($r); This._clampByte($g); This._clampByte($b)))
    
Function bgRGB($r : Integer; $g : Integer; $b : Integer) : cs.StringBuilder
    return This.sgr(New collection(48; 2; This._clampByte($r); This._clampByte($g); This._clampByte($b)))
    
Function fgHex($hex : Text) : cs.StringBuilder
    var $rgb : Object
    $rgb:=This._parseHexColor($hex)
    If ($rgb.ok)
        return This.fgRGB($rgb.r; $rgb.g; $rgb.b)
    End if
    return This
    
Function bgHex($hex : Text) : cs.StringBuilder
    var $rgb : Object
    $rgb:=This._parseHexColor($hex)
    If ($rgb.ok)
        return This.bgRGB($rgb.r; $rgb.g; $rgb.b)
    End if
    return This
    
Function wrap($text : Text; $codes : Collection) : cs.StringBuilder
    This.sgr($codes)
    This.append($text)
    This.reset()
    return This
    
// Blessed-like convenience: apply one style to text and auto-reset.
Function styleText($text : Text; $style : Object) : cs.StringBuilder
    This.applyStyle($style)
    This.append($text)
    This.reset()
    return This
    
Function fgText($name : Text; $text : Text) : cs.StringBuilder
    This.fgNamed($name)
    This.append($text)
    This.reset()
    return This
    
Function bgText($name : Text; $text : Text) : cs.StringBuilder
    This.bgNamed($name)
    This.append($text)
    This.reset()
    return This
    
Function fgRGBText($r : Integer; $g : Integer; $b : Integer; $text : Text) : cs.StringBuilder
    This.fgRGB($r; $g; $b)
    This.append($text)
    This.reset()
    return This
    
Function bgRGBText($r : Integer; $g : Integer; $b : Integer; $text : Text) : cs.StringBuilder
    This.bgRGB($r; $g; $b)
    This.append($text)
    This.reset()
    return This
    
Function fgHexText($hex : Text; $text : Text) : cs.StringBuilder
    This.fgHex($hex)
    This.append($text)
    This.reset()
    return This
    
Function bgHexText($hex : Text; $text : Text) : cs.StringBuilder
    This.bgHex($hex)
    This.append($text)
    This.reset()
    return This
    
Function applyStyle($style : Object) : cs.StringBuilder
    If ($style=Null)
        return This
    End if
    
    If ($style.reset=True)
        This.reset()
    End if
    
    If (String($style.fgName)#"")
        This.fgNamed(String($style.fgName))
    End if
    If (String($style.bgName)#"")
        This.bgNamed(String($style.bgName))
    End if
    If (String($style.fgHex)#"")
        This.fgHex(String($style.fgHex))
    End if
    If (String($style.bgHex)#"")
        This.bgHex(String($style.bgHex))
    End if
    
    If (OB Is defined($style; "fgIndex"))
        This.fgIndex($style.fgIndex)
    End if
    If (OB Is defined($style; "bgIndex"))
        This.bgIndex($style.bgIndex)
    End if
    
    If (($style.fgRGB#Null) & ($style.fgRGB.length>=3))
        This.fgRGB($style.fgRGB[0]; $style.fgRGB[1]; $style.fgRGB[2])
    End if
    If (($style.bgRGB#Null) & ($style.bgRGB.length>=3))
        This.bgRGB($style.bgRGB[0]; $style.bgRGB[1]; $style.bgRGB[2])
    End if
    
    If ($style.bold=True)
        This.bold()
    End if
    If ($style.dim=True)
        This.dim()
    End if
    If ($style.italic=True)
        This.italic()
    End if
    If ($style.underline=True)
        This.underline()
    End if
    If ($style.blink=True)
        This.blink()
    End if
    If ($style.inverse=True)
        This.inverse()
    End if
    If ($style.hidden=True)
        This.hidden()
    End if
    If ($style.strike=True)
        This.strike()
    End if
    If ($style.strikethrough=True)
        This.strike()
    End if
    
    return This
    
Function toText() : Text
    var $output : Text
    $output:=""
    
    var $i : Integer
    For ($i; 0; This.parts.length-1)
        $output:=$output+String(This.parts[$i])
    End for
    
    return $output
    
Function build() : Text
    return This.toText()
    
Function _joinCodes($codes : Collection) : Text
    var $result : Text
    $result:=""
    
    var $i : Integer
    For ($i; 0; $codes.length-1)
        If ($i>0)
            $result:=$result+";"
        End if
        $result:=$result+String($codes[$i])
    End for
    
    return $result
    
Function _namedColorToCode($name : Text; $foreground : Boolean) : Integer
    var $key : Text
    $key:=Lowercase($name)
    $key:=Replace string($key; "_"; "")
    $key:=Replace string($key; "-"; "")
    $key:=Replace string($key; " "; "")
    
    var $base : Integer
    var $brightBase : Integer
    If ($foreground)
        $base:=30
        $brightBase:=90
    Else
        $base:=40
        $brightBase:=100
    End if
    
    Case of
        : (($key="black") | ($key="gray") | ($key="grey"))
            If (($key="gray") | ($key="grey"))
                return $brightBase
            End if
            return $base
        : ($key="red")
            return $base+1
        : ($key="green")
            return $base+2
        : ($key="yellow")
            return $base+3
        : ($key="blue")
            return $base+4
        : ($key="magenta")
            return $base+5
        : ($key="cyan")
            return $base+6
        : ($key="white")
            return $base+7
        : ($key="brightblack")
            return $brightBase
        : (($key="brightred") | ($key="lightred"))
            return $brightBase+1
        : (($key="brightgreen") | ($key="lightgreen"))
            return $brightBase+2
        : (($key="brightyellow") | ($key="lightyellow"))
            return $brightBase+3
        : (($key="brightblue") | ($key="lightblue"))
            return $brightBase+4
        : (($key="brightmagenta") | ($key="lightmagenta"))
            return $brightBase+5
        : (($key="brightcyan") | ($key="lightcyan"))
            return $brightBase+6
        : (($key="brightwhite") | ($key="lightwhite"))
            return $brightBase+7
    End case
    
    return -1
    
Function _parseHexColor($hex : Text) : Object
    var $clean : Text
    $clean:=Uppercase(String($hex))
    $clean:=Replace string($clean; " "; "")
    $clean:=Replace string($clean; Char(9); "")
    $clean:=Replace string($clean; Char(13); "")
    $clean:=Replace string($clean; Char(10); "")
    If (Substring($clean; 1; 1)="#")
        $clean:=Substring($clean; 2)
    End if
    
    If (Length($clean)=3)
        $clean:=Substring($clean; 1; 1)+Substring($clean; 1; 1)\
            +Substring($clean; 2; 1)+Substring($clean; 2; 1)\
            +Substring($clean; 3; 1)+Substring($clean; 3; 1)
    End if
    
    If (Length($clean)#6)
        return New object("ok"; False; "r"; 0; "g"; 0; "b"; 0)
    End if
    
    var $r : Integer
    var $g : Integer
    var $b : Integer
    $r:=This._hexPairToByte(Substring($clean; 1; 1); Substring($clean; 2; 1))
    $g:=This._hexPairToByte(Substring($clean; 3; 1); Substring($clean; 4; 1))
    $b:=This._hexPairToByte(Substring($clean; 5; 1); Substring($clean; 6; 1))
    
    If (($r<0) | ($g<0) | ($b<0))
        return New object("ok"; False; "r"; 0; "g"; 0; "b"; 0)
    End if
    
    return New object("ok"; True; "r"; $r; "g"; $g; "b"; $b)
    
Function _hexPairToByte($high : Text; $low : Text) : Integer
    var $hi : Integer
    var $lo : Integer
    $hi:=This._hexNibble($high)
    $lo:=This._hexNibble($low)
    If (($hi<0) | ($lo<0))
        return -1
    End if
    return ($hi*16)+$lo
    
Function _hexNibble($ch : Text) : Integer
    var $digits : Text
    var $p : Integer
    $digits:="0123456789ABCDEF"
    $p:=Position(Uppercase($ch); $digits)
    If ($p=0)
        return -1
    End if
    return $p-1
    
Function _clampByte($value : Integer) : Integer
    If ($value<0)
        return 0
    End if
    If ($value>255)
        return 255
    End if
    return $value
