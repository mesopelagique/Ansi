property theme : cs.Theme
property caps : cs.TerminalCapabilities
property showTimestamp : Boolean
property showLevel : Boolean
property uppercaseLevel : Boolean
property minSeverity : Integer
property levelStyles : Object
property levelSeverity : Object

Class constructor($theme : cs.Theme; $caps : cs.TerminalCapabilities)
    This.theme:=$theme
    If (This.theme=Null)
        This.theme:=cs.Theme.new("default")
    End if
    
    This.caps:=$caps
    If (This.caps=Null)
        This.caps:=cs.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256))
    End if
    
    This.showTimestamp:=True
    This.showLevel:=True
    This.uppercaseLevel:=True
    This.minSeverity:=10
    
    This.levelStyles:=New object(\
    "debug"; "muted"; \
    "info"; "info"; \
    "notice"; "accent"; \
    "success"; "success"; \
    "warn"; "warning"; \
    "warning"; "warning"; \
    "error"; "error"; \
    "fatal"; "error")
    
    This.levelSeverity:=New object(\
    "debug"; 10; \
    "info"; 20; \
    "notice"; 25; \
    "success"; 30; \
    "warn"; 30; \
    "warning"; 30; \
    "error"; 40; \
    "fatal"; 50)
    
Function setTheme($theme : cs.Theme) : cs.LogFormatter
    If ($theme#Null)
        This.theme:=$theme
    End if
    return This
    
Function setCapabilities($caps : cs.TerminalCapabilities) : cs.LogFormatter
    If ($caps#Null)
        This.caps:=$caps
    End if
    return This
    
Function setOptions($options : Object) : cs.LogFormatter
    If ($options=Null)
        return This
    End if
    
    If (OB Is defined($options; "showTimestamp"))
        This.showTimestamp:=($options.showTimestamp=True)
    End if
    If (OB Is defined($options; "showLevel"))
        This.showLevel:=($options.showLevel=True)
    End if
    If (OB Is defined($options; "uppercaseLevel"))
        This.uppercaseLevel:=($options.uppercaseLevel=True)
    End if
    If (OB Is defined($options; "minSeverity"))
        This.minSeverity:=Num($options.minSeverity)
    End if
    
    return This
    
Function setMinLevel($level : Text) : cs.LogFormatter
    This.minSeverity:=This.getSeverity($level)
    return This
    
Function setLevelStyle($level : Text; $styleName : Text) : cs.LogFormatter
    var $key : Text
    $key:=This.normalizeLevel($level)
    If (($key#"") & ($styleName#""))
        This.levelStyles[$key]:=$styleName
    End if
    return This
    
Function normalizeLevel($level : Text) : Text
    var $key : Text
    $key:=Lowercase(This._trim(This._clean($level)))
    
    If ($key="warning")
        return "warn"
    End if
    
    return $key
    
Function getSeverity($level : Text) : Integer
    var $key : Text
    $key:=This.normalizeLevel($level)
    
    If (OB Is defined(This.levelSeverity; $key))
        return Num(This.levelSeverity[$key])
    End if
    
    return 20
    
Function shouldLog($level : Text) : Boolean
    return (This.getSeverity($level)>=This.minSeverity)
    
Function format($level : Text; $message : Text; $timestamp : Text; $meta : Object) : Text
    var $parts : Collection
    var $lvl : Text
    var $label : Text
    var $style : Text
    var $line : Text
    
    If (Not(This.shouldLog($level)))
        return ""
    End if
    
    $parts:=New collection
    $lvl:=This.normalizeLevel($level)
    If ($lvl="")
        $lvl:="info"
    End if
    
    If (This.showTimestamp)
        If (This._clean($timestamp)="")
            $timestamp:=This.defaultTimestamp()
        End if
        $parts.push(This.theme.styleText("muted"; $timestamp; This.caps))
    End if
    
    If (This.showLevel)
        $label:=$lvl
        If (This.uppercaseLevel)
            $label:=Uppercase($label)
        End if
        $style:=This.levelStyles[$lvl]
        If ($style="")
            $style:="info"
        End if
        $parts.push(This.theme.styleText($style; "["+$label+"]"; This.caps))
    End if
    
    $parts.push(String($message))
    
    var $metaText : Text
    $metaText:=This._metaToText($meta)
    If ($metaText#"")
        $parts.push(This.theme.styleText("muted"; $metaText; This.caps))
    End if
    
    $line:=This._joinWithSpace($parts)
    return $line
    
Function formatEntry($entry : Object) : Text
    If ($entry=Null)
        return ""
    End if
    
    return This.format(String($entry.level); String($entry.message); String($entry.timestamp); $entry.meta)
    
Function formatBatch($entries : Collection) : Text
    var $lines : Collection
    var $i : Integer
    
    $lines:=New collection
    If ($entries=Null)
        return ""
    End if
    
    For ($i; 0; $entries.length-1)
        var $line : Text
        If (Value type($entries[$i])=Is object)
            $line:=This.formatEntry($entries[$i])
        Else 
            $line:=String($entries[$i])
        End if
        
        If ($line#"")
            $lines.push($line)
        End if
    End for
    
    return This._joinLines($lines)
    
Function formatLines($entries : Collection) : Collection
    var $lines : Collection
    var $i : Integer
    
    $lines:=New collection
    If ($entries=Null)
        return $lines
    End if
    
    For ($i; 0; $entries.length-1)
        var $line : Text
        If (Value type($entries[$i])=Is object)
            $line:=This.formatEntry($entries[$i])
        Else 
            $line:=String($entries[$i])
        End if
        
        If ($line#"")
            $lines.push($line)
        End if
    End for
    
    return $lines
    
Function toLogPane($title : Text; $entries : Collection; $width : Integer; $height : Integer; $formatter : cs.Formatter) : Text
    If ($formatter=Null)
        $formatter:=cs.Formatter.new(This.theme; This.caps)
    End if
    
    return $formatter.logPane($title; This.formatLines($entries); $width; $height)
    
Function defaultTimestamp() : Text
    return String(Current date)+" "+String(Current time)
    
Function _metaToText($meta : Object) : Text
    var $parts : Collection
    var $k : Text
    
    If ($meta=Null)
        return ""
    End if
    
    $parts:=New collection
    For each ($k; $meta)
        $parts.push($k+"="+String($meta[$k]))
    End for each
    
    return This._joinWithSpace($parts)
    
Function _joinWithSpace($parts : Collection) : Text
    var $out : Text
    var $i : Integer
    $out:=""
    
    For ($i; 0; $parts.length-1)
        If (This._clean(String($parts[$i]))#"")
            If ($out#"")
                $out:=$out+" "
            End if
            $out:=$out+String($parts[$i])
        End if
    End for
    
    return $out
    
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
    
Function _clean($value : Text) : Text
    return Replace string(Replace string(Replace string(Replace string(String($value); Char(13); " "); Char(10); " "); Char(9); " "); "  "; " ")
    
Function _trim($value : Text) : Text
    var $s : Text
    $s:=String($value)
    
    var $keepLoop : Boolean
    $keepLoop:=True
    While ((Length($s)>0) & $keepLoop)
        var $c : Text
        $c:=Substring($s; 1; 1)
        If (($c=" ") | ($c=Char(9)) | ($c=Char(10)) | ($c=Char(13)))
            $s:=Substring($s; 2)
        Else 
            $keepLoop:=False
        End if
    End while
    
    $keepLoop:=True
    While ((Length($s)>0) & $keepLoop)
        $c:=Substring($s; Length($s); 1)
        If (($c=" ") | ($c=Char(9)) | ($c=Char(10)) | ($c=Char(13)))
            $s:=Substring($s; 1; Length($s)-1)
        Else 
            $keepLoop:=False
        End if
    End while
    
    return $s
