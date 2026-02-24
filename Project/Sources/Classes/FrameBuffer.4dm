property previous : Collection
property esc : Text

Class constructor
    This.previous:=New collection
    This.esc:=Char(27)
    
Function reset()
    This.previous:=New collection
    
Function apply($lines : Collection)
    This.previous:=This._copyLines($lines)
    
Function full($lines : Collection) : Text
    var $normalized : Collection
    $normalized:=This._copyLines($lines)
    This.previous:=This._copyLines($normalized)
    
    return This.esc+"[H"+This._joinLines($normalized)+This.esc+"[J"
    
Function diff($lines : Collection) : Collection
    var $normalized : Collection
    $normalized:=This._copyLines($lines)
    
    var $changes : Collection
    var $max : Integer
    var $i : Integer
    
    $changes:=New collection
    
    $max:=This.previous.length
    If ($normalized.length>$max)
        $max:=$normalized.length
    End if
    
    For ($i; 0; $max-1)
        var $old : Text
        var $new : Text
        
        $old:=""
        $new:=""
        
        If ($i<This.previous.length)
            $old:=String(This.previous[$i])
        End if
        If ($i<$normalized.length)
            $new:=String($normalized[$i])
        End if
        
        If ($old#$new)
            $changes.push(New object("line"; $i+1; "text"; $new))
        End if
    End for
    
    return $changes
    
Function patch($lines : Collection) : Text
    var $normalized : Collection
    var $changes : Collection
    var $out : Text
    var $i : Integer
    
    $normalized:=This._copyLines($lines)
    $changes:=This.diff($normalized)
    
    $out:=""
    For ($i; 0; $changes.length-1)
        var $change : Object
        $change:=$changes[$i]
        $out:=$out\
            +This.esc+"["+String($change.line)+";1H"\
            +This.esc+"[2K"\
            +String($change.text)
    End for
    
    This.previous:=This._copyLines($normalized)
    return $out
    
Function _copyLines($lines : Collection) : Collection
    var $copy : Collection
    var $i : Integer
    $copy:=New collection
    
    If ($lines=Null)
        return $copy
    End if
    
    For ($i; 0; $lines.length-1)
        $copy.push(String($lines[$i]))
    End for
    
    return $copy
    
Function _joinLines($lines : Collection) : Text
    var $out : Text
    var $i : Integer
    $out:=""
    
    For ($i; 0; $lines.length-1)
        If ($i>0)
            $out:=$out+Char(10)
        End if
        $out:=$out+String($lines[$i])
    End for
    
    return $out
