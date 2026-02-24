
Class constructor
    
Function parse($text : Text) : Collection
    
    var $result : Collection
    $result:=New collection
    If ($text="")
        return $result
    End if
    
    var $state : Object
    $state:=This._newState()
    
    var $cursor : Integer
    var $seqPos : Integer
    $cursor:=1
    
    While ($cursor<=Length($text))
        $seqPos:=This._findControlStart($text; $cursor)
        If ($seqPos>0)
            If ($seqPos>$cursor)
                This._appendSegment($result; $state; Substring($text; $cursor; $seqPos-$cursor))
            End if
            $cursor:=This._consumeControlSequence($text; $seqPos; $state)
            If ($cursor<=$seqPos)
                $cursor:=$seqPos+1
            End if
        Else 
            This._appendSegment($result; $state; Substring($text; $cursor))
            $cursor:=Length($text)+1
        End if
    End while
    
    return $result
    
Function _newState() : Object
    return New object(\
    "text"; ""; \
    "color"; ""; \
    "bgColor"; ""; \
    "bold"; False; \
    "dim"; False; \
    "italic"; False; \
    "underline"; False; \
    "inverse"; False; \
    "strikethrough"; False; \
    "blink"; False; \
    "hidden"; False)
    
Function _appendSegment($result : Collection; $state : Object; $text : Text)
    If (Length($text)=0)
        return 
    End if
    
    var $node : Object
    $node:=OB Copy($state)
    $node.text:=$text
    $result.push($node)
    
Function _findControlStart($text : Text; $startPos : Integer) : Integer
    var $i : Integer
    For ($i; $startPos; Length($text))
        var $code : Integer
        $code:=Character code(Substring($text; $i; 1))
        If (($code=27) | (($code>=128) & ($code<=159)))
            return $i
        End if
    End for
    return 0
    
Function _consumeControlSequence($text : Text; $seqPos : Integer; $state : Object) : Integer
    var $len : Integer
    $len:=Length($text)
    
    var $firstCode : Integer
    $firstCode:=Character code(Substring($text; $seqPos; 1))
    
    If ($firstCode=27)
        If ($seqPos=$len)
            return $seqPos+1
        End if
        
        var $typeChar : Text
        $typeChar:=Substring($text; $seqPos+1; 1)
        
        Case of
            : ($typeChar="[")  // CSI
                return This._consumeCSI($text; $seqPos+2; $state)
                
            : ($typeChar="]")  // OSC
                return This._consumeStringControl($text; $seqPos+2)
                
            : (($typeChar="P") | ($typeChar="_") | ($typeChar="^") | ($typeChar="X"))  // DCS/APC/PM/SOS
                return This._consumeStringControl($text; $seqPos+2)
                
            : (($typeChar="(") | ($typeChar=")") | ($typeChar="*") | ($typeChar="+") | ($typeChar="-") | ($typeChar=".") | ($typeChar="/"))  // charset selectors
                If ($seqPos+2<=$len)
                    return $seqPos+3
                Else
                    return $len+1
                End if
                
            : (($typeChar="=") | ($typeChar=">") | ($typeChar="7") | ($typeChar="8") | ($typeChar="D") | ($typeChar="E") | ($typeChar="H") | ($typeChar="M") | ($typeChar="N") | ($typeChar="O") | ($typeChar="c"))  // one-char ESC commands
                return $seqPos+2
                
            : ($typeChar="#")  // ESC # n
                If ($seqPos+2<=$len)
                    return $seqPos+3
                Else
                    return $len+1
                End if
                
            Else
                return $seqPos+1
        End case
    End if
    
    // C1 control variants
    Case of
        : ($firstCode=155)  // CSI
            return This._consumeCSI($text; $seqPos+1; $state)
            
        : (($firstCode=157) | ($firstCode=144) | ($firstCode=159) | ($firstCode=152) | ($firstCode=158))  // OSC/DCS/APC/SOS/PM
            return This._consumeStringControl($text; $seqPos+1)
            
        Else
            return $seqPos+1
    End case
    
Function _consumeCSI($text : Text; $startPos : Integer; $state : Object) : Integer
    var $i : Integer
    For ($i; $startPos; Length($text))
        var $charCode : Integer
        $charCode:=Character code(Substring($text; $i; 1))
        If (($charCode>=64) & ($charCode<=126))
            var $finalChar : Text
            $finalChar:=Substring($text; $i; 1)
            If ($finalChar="m")
                This._applyCodes($state; Substring($text; $startPos; $i-$startPos))
            End if
            return $i+1
        End if
    End for
    
    // Incomplete CSI; keep moving forward without swallowing regular text.
    return $startPos
    
Function _consumeStringControl($text : Text; $startPos : Integer) : Integer
    var $i : Integer
    For ($i; $startPos; Length($text))
        var $charCode : Integer
        $charCode:=Character code(Substring($text; $i; 1))
        If (($charCode=7) | ($charCode=156))  // BEL or ST (C1)
            return $i+1
        End if
        If ($charCode=27)
            If (Substring($text; $i+1; 1)="\\")
                return $i+2
            Else
                // Broken string control; drop ESC and keep following text.
                return $i+1
            End if
        End if
    End for
    
    return $startPos
    
Function _applyCodes($state : Object; $codeStr : Text)
    var $normalized : Text
    $normalized:=Replace string($codeStr; ":"; ";")
    
    var $codesCol : Collection
    var $parts : Collection
    
    $parts:=Split string($normalized; ";")
    $codesCol:=New collection
    var $i : Integer
    For ($i; 0; $parts.length-1)
        var $raw : Text
        $raw:=String($parts[$i])
        If ($raw="")
            $codesCol.push(0)
        Else
            $codesCol.push(Num($raw))
        End if
    End for 
    
    If ($codesCol.length=0)
        $codesCol.push(0)  // empty is like 0 (reset)
    End if 
    
    // standard 8 colors
    var $colors : Collection
    $colors:=New collection("black"; "red"; "green"; "yellow"; "blue"; "magenta"; "cyan"; "white")
    
    // bright colors
    var $brightColors : Collection
    $brightColors:=New collection("gray"; "lightcoral"; "lightgreen"; "lightyellow"; "lightblue"; "magenta"; "lightcyan"; "white")
    
    $i:=0
    While ($i<$codesCol.length)
        var $code : Integer
        $code:=$codesCol[$i]
        
        Case of 
            : ($code=0)  // Reset
                $state.color:=""
                $state.bgColor:=""
                $state.bold:=False
                $state.dim:=False
                $state.italic:=False
                $state.underline:=False
                $state.inverse:=False
                $state.strikethrough:=False
                $state.blink:=False
                $state.hidden:=False
                $i:=$i+1
                
            : ($code=1)  // Bold
                $state.bold:=True
                $i:=$i+1
            : ($code=2)  // Dim
                $state.dim:=True
                $i:=$i+1
            : ($code=3)  // Italic
                $state.italic:=True
                $i:=$i+1
            : ($code=4)  // Underline
                $state.underline:=True
                $i:=$i+1
            : (($code=5) | ($code=6))  // Blink
                $state.blink:=True
                $i:=$i+1
            : ($code=7)  // Inverse
                $state.inverse:=True
                $i:=$i+1
            : ($code=9)  // Strikethrough
                $state.strikethrough:=True
                $i:=$i+1
            : (($code=22) | ($code=21))  // Normal intensity
                $state.bold:=False
                $state.dim:=False
                $i:=$i+1
            : ($code=23)  // Not italic
                $state.italic:=False
                $i:=$i+1
            : ($code=24)  // Not underline
                $state.underline:=False
                $i:=$i+1
            : ($code=25)  // Not blink
                $state.blink:=False
                $i:=$i+1
            : ($code=27)  // Not inverse
                $state.inverse:=False
                $i:=$i+1
            : ($code=28)  // Not hidden
                $state.hidden:=False
                $i:=$i+1
            : ($code=29)  // Not strikethrough
                $state.strikethrough:=False
                $i:=$i+1
                
            : (($code>=30) & ($code<=37))  // Foreground colors
                $state.color:=$colors[$code-30]
                $i:=$i+1
            : ($code=39)  // Default foreground
                $state.color:=""
                $i:=$i+1
                
            : (($code>=40) & ($code<=47))  // Background colors
                $state.bgColor:=$colors[$code-40]
                $i:=$i+1
            : ($code=49)  // Default background
                $state.bgColor:=""
                $i:=$i+1
                
            : (($code>=90) & ($code<=97))  // Bright foreground colors
                $state.color:=$brightColors[$code-90]
                $i:=$i+1
                
            : (($code>=100) & ($code<=107))  // Bright background colors
                $state.bgColor:=$brightColors[$code-100]
                $i:=$i+1
                
            : ($code=8)  // Conceal
                $state.hidden:=True
                $i:=$i+1
                
            : ($code=38)  // extended foreground color
                $i:=This._applyExtendedColor($state; $codesCol; $i; True)
                
            : ($code=48)  // extended background color
                $i:=This._applyExtendedColor($state; $codesCol; $i; False)
                
            Else
                $i:=$i+1
                
        End case 
    End while 
    
Function _applyExtendedColor($state : Object; $codes : Collection; $index : Integer; $foreground : Boolean) : Integer
    var $nextIndex : Integer
    
    If (($index+1)>=$codes.length)
        return $index+1
    End if
    
    var $mode : Integer
    $mode:=$codes[$index+1]
    
    Case of
        : ($mode=5)  // 256-color palette index
            var $paletteIndex : Integer
            $paletteIndex:=This._getCodeOrZero($codes; $index+2)
            
            var $mappedColor : Text
            $mappedColor:=This._xtermColorToCSS($paletteIndex)
            If ($foreground)
                $state.color:=$mappedColor
            Else
                $state.bgColor:=$mappedColor
            End if
            
            $nextIndex:=$index+3
            If ($nextIndex>$codes.length)
                $nextIndex:=$codes.length
            End if
            return $nextIndex
            
        : ($mode=2)  // true color RGB
            var $baseIndex : Integer
            $baseIndex:=$index+2
            
            // Support color-space-id in colon style: 38:2::R:G:B -> 38;2;0;R;G;B
            If (($baseIndex<$codes.length) & ($codes[$baseIndex]=0))
                If (($baseIndex+3)<$codes.length)
                    $baseIndex:=$baseIndex+1
                End if
            End if
            
            var $r : Integer
            var $g : Integer
            var $b : Integer
            $r:=This._clampByte(This._getCodeOrZero($codes; $baseIndex))
            $g:=This._clampByte(This._getCodeOrZero($codes; $baseIndex+1))
            $b:=This._clampByte(This._getCodeOrZero($codes; $baseIndex+2))
            
            var $rgbColor : Text
            $rgbColor:=This._rgbToHex($r; $g; $b)
            If ($foreground)
                $state.color:=$rgbColor
            Else
                $state.bgColor:=$rgbColor
            End if
            
            $nextIndex:=$baseIndex+3
            If ($nextIndex>$codes.length)
                $nextIndex:=$codes.length
            End if
            return $nextIndex
            
    End case
    
    // Invalid/incomplete extended sequence: consume introducer only.
    return $index+1
    
Function _getCodeOrZero($codes : Collection; $at : Integer) : Integer
    If (($at<0) | ($at>=$codes.length))
        return 0
    End if
    return $codes[$at]
    
Function _xtermColorToCSS($index : Integer) : Text
    $index:=This._clampByte($index)
    
    var $basic : Collection
    $basic:=New collection("black"; "red"; "green"; "yellow"; "blue"; "magenta"; "cyan"; "white")
    
    var $bright : Collection
    $bright:=New collection("gray"; "lightcoral"; "lightgreen"; "lightyellow"; "lightblue"; "magenta"; "lightcyan"; "white")
    
    If ($index<8)
        return $basic[$index]
    End if
    If ($index<16)
        return $bright[$index-8]
    End if
    
    If (($index>=16) & ($index<=231))
        var $idx : Integer
        var $rIndex : Integer
        var $gIndex : Integer
        var $bIndex : Integer
        var $steps : Collection
        
        $idx:=$index-16
        $rIndex:=Int($idx/36)
        $gIndex:=Int(($idx-($rIndex*36))/6)
        $bIndex:=$idx-($rIndex*36)-($gIndex*6)
        $steps:=New collection(0; 95; 135; 175; 215; 255)
        
        return This._rgbToHex($steps[$rIndex]; $steps[$gIndex]; $steps[$bIndex])
    End if
    
    var $gray : Integer
    $gray:=8+(($index-232)*10)
    return This._rgbToHex($gray; $gray; $gray)
    
Function _clampByte($value : Integer) : Integer
    If ($value<0)
        return 0
    End if
    If ($value>255)
        return 255
    End if
    return $value
    
Function _rgbToHex($r : Integer; $g : Integer; $b : Integer) : Text
    return "#"+This._byteToHex($r)+This._byteToHex($g)+This._byteToHex($b)
    
Function _byteToHex($value : Integer) : Text
    $value:=This._clampByte($value)
    var $digits : Text
    $digits:="0123456789ABCDEF"
    
    var $high : Integer
    var $low : Integer
    $high:=Int($value/16)
    $low:=$value-($high*16)
    
    return Substring($digits; $high+1; 1)+Substring($digits; $low+1; 1)
    
    
Function strip($text : Text) : Text
    var $parsed : Collection
    $parsed:=This.parse($text)
    
    var $result : Text
    $result:=""
    
    var $i : Integer
    For ($i; 0; $parsed.length-1)
        $result:=$result+$parsed[$i].text
    End for 
    
    return $result
    
Function toHTML($text : Text) : Text
    var $parsed : Collection
    $parsed:=This.parse($text)
    
    var $html : Text
    $html:=""
    
    var $i : Integer
    For ($i; 0; $parsed.length-1)
        var $node : Object
        $node:=$parsed[$i]
        
        var $fgColor : Text
        var $bgColor : Text
        $fgColor:=$node.color
        $bgColor:=$node.bgColor
        If ($node.inverse)
            var $swap : Text
            $swap:=$fgColor
            $fgColor:=$bgColor
            $bgColor:=$swap
        End if
        
        var $style : Text
        $style:=""
        
        If ($fgColor#"")
            $style:=$style+"color: "+$fgColor+";"
        End if 
        If ($bgColor#"")
            $style:=$style+"background-color: "+$bgColor+";"
        End if 
        If ($node.bold)
            $style:=$style+"font-weight: bold;"
        End if 
        If ($node.dim)
            $style:=$style+"opacity: 0.75;"
        End if
        If ($node.italic)
            $style:=$style+"font-style: italic;"
        End if 
        
        var $decor : Collection
        $decor:=New collection
        If ($node.underline)
            $decor.push("underline")
        End if 
        If ($node.strikethrough)
            $decor.push("line-through")
        End if 
        If ($node.blink)
            $decor.push("blink")
        End if
        If ($decor.length>0)
            $style:=$style+"text-decoration: "+This._joinText($decor; " ")+";"
        End if
        
        If ($node.hidden)
            $style:=$style+"visibility: hidden;"
        End if 
        
        var $nodeText : Text
        $nodeText:=$node.text
        $nodeText:=Replace string($nodeText; Char(13)+Char(10); Char(10))
        $nodeText:=Replace string($nodeText; Char(13); Char(10))
        $nodeText:=Replace string($nodeText; "&"; "&amp;")
        $nodeText:=Replace string($nodeText; "<"; "&lt;")
        $nodeText:=Replace string($nodeText; ">"; "&gt;")
        $nodeText:=Replace string($nodeText; Char(10); "<br/>"+Char(10))
        
        If ($style="")
            $html:=$html+$nodeText
        Else 
            $html:=$html+"<span style=\""+$style+"\">"+$nodeText+"</span>"
        End if 
        
    End for 
    
    return "<span style=\"font-family: monospace; white-space: pre-wrap;\">"+$html+"</span>"
    
Function _joinText($parts : Collection; $separator : Text) : Text
    var $result : Text
    $result:=""
    
    var $i : Integer
    For ($i; 0; $parts.length-1)
        If ($i>0)
            $result:=$result+$separator
        End if
        $result:=$result+String($parts[$i])
    End for
    
    return $result
    
