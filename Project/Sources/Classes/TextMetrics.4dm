property parser : cs.TerminalParser

Class constructor
    This.parser:=cs.TerminalParser.new()
    
Function strip($text : Text) : Text
    return This.parser.strip($text)
    
Function visibleLength($text : Text) : Integer
    return Length(This.strip($text))
    
Function padRight($text : Text; $width : Integer; $fill : Text) : Text
    $fill:=$fill || " "
    var $len : Integer
    $len:=This.visibleLength($text)
    
    If ($len>=$width)
        return $text
    End if
    
    return $text+This._repeat($fill; $width-$len)
    
Function padLeft($text : Text; $width : Integer; $fill : Text) : Text
    $fill:=$fill || " "
    var $len : Integer
    $len:=This.visibleLength($text)
    
    If ($len>=$width)
        return $text
    End if
    
    return This._repeat($fill; $width-$len)+$text
    
Function center($text : Text; $width : Integer; $fill : Text) : Text
    $fill:=$fill || " "
    
    var $len : Integer
    $len:=This.visibleLength($text)
    If ($len>=$width)
        return $text
    End if
    
    var $pad : Integer
    var $left : Integer
    var $right : Integer
    
    $pad:=$width-$len
    $left:=Int($pad/2)
    $right:=$pad-$left
    
    return This._repeat($fill; $left)+$text+This._repeat($fill; $right)
    
Function truncate($text : Text; $width : Integer; $suffix : Text) : Text
    If ($suffix=Null)
        $suffix:=""
    End if
    
    If ($width<=0)
        return ""
    End if
    
    var $visible : Integer
    $visible:=This.visibleLength($text)
    If ($visible<=$width)
        return $text
    End if
    
    var $suffixLen : Integer
    $suffixLen:=Length($suffix)
    If ($suffixLen>$width)
        return Substring($suffix; 1; $width)
    End if
    
    var $limit : Integer
    $limit:=$width-$suffixLen
    
    var $parsed : Collection
    $parsed:=This.parser.parse($text)
    
    var $builder : cs.StringBuilder
    $builder:=cs.StringBuilder.new()
    
    var $written : Integer
    $written:=0
    
    var $i : Integer
    For ($i; 0; $parsed.length-1)
        If ($written>=$limit)
            $i:=$parsed.length
        Else 
            var $node : Object
            $node:=$parsed[$i]
            
            var $remaining : Integer
            $remaining:=$limit-$written
            
            var $chunk : Text
            $chunk:=Substring($node.text; 1; $remaining)
            
            If ($chunk#"")
                If (This._hasStyle($node))
                    $builder.applyStyle(This._styleFromNode($node))
                    $builder.append($chunk)
                    $builder.reset()
                Else 
                    $builder.append($chunk)
                End if
                $written:=$written+Length($chunk)
            End if
        End if
    End for
    
    $builder.append($suffix)
    return $builder.toText()
    
Function fit($text : Text; $width : Integer; $suffix : Text; $fill : Text) : Text
    $fill:=$fill || " "
    return This.padRight(This.truncate($text; $width; $suffix); $width; $fill)
    
Function _hasStyle($node : Object) : Boolean
    return ($node.color#"") \
        | ($node.bgColor#"") \
        | $node.bold \
        | $node.dim \
        | $node.italic \
        | $node.underline \
        | $node.blink \
        | $node.inverse \
        | $node.hidden \
        | $node.strikethrough
    
Function _styleFromNode($node : Object) : Object
    var $style : Object
    $style:=New object
    
    If ($node.color#"")
        If (Substring($node.color; 1; 1)="#")
            $style.fgHex:=$node.color
        Else 
            $style.fgName:=$node.color
        End if
    End if
    
    If ($node.bgColor#"")
        If (Substring($node.bgColor; 1; 1)="#")
            $style.bgHex:=$node.bgColor
        Else 
            $style.bgName:=$node.bgColor
        End if
    End if
    
    If ($node.bold)
        $style.bold:=True
    End if
    If ($node.dim)
        $style.dim:=True
    End if
    If ($node.italic)
        $style.italic:=True
    End if
    If ($node.underline)
        $style.underline:=True
    End if
    If ($node.blink)
        $style.blink:=True
    End if
    If ($node.inverse)
        $style.inverse:=True
    End if
    If ($node.hidden)
        $style.hidden:=True
    End if
    If ($node.strikethrough)
        $style.strike:=True
    End if
    
    return $style
    
Function _repeat($text : Text; $count : Integer) : Text
    If ($count<=0)
        return ""
    End if
    
    var $out : Text
    var $i : Integer
    $out:=""
    
    For ($i; 1; $count)
        $out:=$out+$text
    End for
    
    return $out
