property name : Text
property styles : Object
property capabilities : cs.TerminalCapabilities

Class constructor($name : Text)
    This.name:=$name || "default"
    This.capabilities:=Null
    This.styles:=New object
    
    // Defaults include truecolor + fallbacks for 256/16-color terminals.
    This.setStyle("error"; New object("fgHex"; "#FF5F56"; "fgIndex"; 203; "fgName"; "red"; "bold"; True))
    This.setStyle("warning"; New object("fgHex"; "#FFB86C"; "fgIndex"; 215; "fgName"; "yellow"; "bold"; True))
    This.setStyle("success"; New object("fgHex"; "#50FA7B"; "fgIndex"; 84; "fgName"; "green"; "bold"; False))
    This.setStyle("info"; New object("fgHex"; "#8BE9FD"; "fgIndex"; 117; "fgName"; "cyan"; "bold"; False))
    This.setStyle("muted"; New object("fgHex"; "#888888"; "fgIndex"; 244; "fgName"; "brightblack"; "dim"; True))
    This.setStyle("accent"; New object("fgHex"; "#FF79C6"; "fgIndex"; 212; "fgName"; "magenta"; "bold"; False))
    This.setStyle("title"; New object("fgHex"; "#F1FA8C"; "fgIndex"; 228; "fgName"; "yellow"; "bold"; True))
    
Function setCapabilities($caps : cs.TerminalCapabilities) : cs.Theme
    This.capabilities:=$caps
    return This
    
Function setStyle($name : Text; $style : Object) : cs.Theme
    If (($name="") | ($style=Null))
        return This
    End if
    
    This.styles[$name]:=OB Copy($style)
    return This
    
Function hasStyle($name : Text) : Boolean
    If ($name="")
        return False
    End if
    return OB Is defined(This.styles; $name)
    
Function getStyle($name : Text) : Object
    If (This.hasStyle($name))
        return OB Copy(This.styles[$name])
    End if
    return New object
    
Function listStyles() : Collection
    var $keys : Collection
    $keys:=New collection
    
    var $k : Text
    For each ($k; This.styles)
        $keys.push($k)
    End for each
    
    return $keys
    
Function resolveStyle($name : Text; $caps : cs.TerminalCapabilities) : Object
    var $style : Object
    $style:=This.getStyle($name)
    
    If ($style=Null)
        return New object
    End if
    
    If ($caps#Null)
        return $caps.adaptStyle($style)
    End if
    
    If (This.capabilities#Null)
        return This.capabilities.adaptStyle($style)
    End if
    
    return $style
    
Function applyToBuilder($builder : cs.StringBuilder; $name : Text; $caps : cs.TerminalCapabilities) : cs.StringBuilder
    If ($builder=Null)
        return $builder
    End if
    
    var $style : Object
    $style:=This.resolveStyle($name; $caps)
    return $builder.applyStyle($style)
    
Function styleText($name : Text; $text : Text; $caps : cs.TerminalCapabilities) : Text
    var $builder : cs.StringBuilder
    $builder:=cs.StringBuilder.new()
    $builder.styleText($text; This.resolveStyle($name; $caps))
    return $builder.toText()
    
Function format($name : Text; $text : Text; $caps : cs.TerminalCapabilities) : Text
    return This.styleText($name; $text; $caps)
