property kind : Text
property title : Text
property styleName : Text
property boxed : Boolean
property weight : Real
property fixed : Integer
property minSize : Integer
property lines : Collection
property values : Collection
property label : Text
property percent : Real
property headers : Collection
property rows : Collection
property children : Collection

Class constructor
    This.kind:="leaf"
    This.title:=""
    This.styleName:=""
    This.boxed:=False
    This.weight:=1
    This.fixed:=0
    This.minSize:=1
    This.lines:=New collection
    This.values:=New collection
    This.label:=""
    This.percent:=0
    This.headers:=New collection
    This.rows:=New collection
    This.children:=New collection
    
Function setTitle($title : Text) : cs.Tile
    This.title:=$title
    return This
    
Function setStyle($styleName : Text) : cs.Tile
    This.styleName:=$styleName
    return This
    
Function setBoxed($boxed : Boolean) : cs.Tile
    This.boxed:=$boxed
    return This
    
Function setLayout($weight : Real; $fixed : Integer; $minSize : Integer) : cs.Tile
    If ($weight>0)
        This.weight:=$weight
    End if
    If ($fixed>=0)
        This.fixed:=$fixed
    End if
    If ($minSize>0)
        This.minSize:=$minSize
    End if
    return This
    
Function setLeaf($lines : Collection) : cs.Tile
    This.kind:="leaf"
    If ($lines=Null)
        This.lines:=New collection
    Else 
        This.lines:=This._copyCollection($lines)
    End if
    return This
    
Function setGauge($label : Text; $percent : Real) : cs.Tile
    This.kind:="gauge"
    This.label:=$label
    This.percent:=$percent
    return This
    
Function setSparkline($values : Collection) : cs.Tile
    This.kind:="sparkline"
    If ($values=Null)
        This.values:=New collection
    Else 
        This.values:=This._copyCollection($values)
    End if
    return This
    
Function setTable($headers : Collection; $rows : Collection) : cs.Tile
    This.kind:="table"
    If ($headers=Null)
        This.headers:=New collection
    Else 
        This.headers:=This._copyCollection($headers)
    End if
    
    If ($rows=Null)
        This.rows:=New collection
    Else 
        This.rows:=This._copyCollection($rows)
    End if
    
    return This
    
Function setLog($lines : Collection) : cs.Tile
    This.kind:="log"
    If ($lines=Null)
        This.lines:=New collection
    Else 
        This.lines:=This._copyCollection($lines)
    End if
    return This
    
Function setHSplit() : cs.Tile
    This.kind:="hsplit"
    This.children:=New collection
    return This
    
Function setVSplit() : cs.Tile
    This.kind:="vsplit"
    This.children:=New collection
    return This
    
Function add($child : cs.Tile; $weight : Real; $fixed : Integer; $minSize : Integer) : cs.Tile
    If ($child=Null)
        return This
    End if
    
    If ($weight>0)
        $child.weight:=$weight
    Else 
        If ($child.weight<=0)
            $child.weight:=1
        End if
    End if
    
    If ($fixed>=0)
        $child.fixed:=$fixed
    End if
    
    If ($minSize>0)
        $child.minSize:=$minSize
    Else 
        If ($child.minSize<=0)
            $child.minSize:=1
        End if
    End if
    
    This.children.push($child)
    return This
    
Function render($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    If ($formatter=Null)
        $formatter:=cs.Formatter.new(Null; Null)
    End if
    
    If ($width<1)
        $width:=1
    End if
    If ($height<1)
        $height:=1
    End if
    
    Case of
        : (This.kind="hsplit")
            return This._renderHSplit($formatter; $width; $height)
            
        : (This.kind="vsplit")
            return This._renderVSplit($formatter; $width; $height)
            
        : (This.kind="gauge")
            return This._renderGauge($formatter; $width; $height)
            
        : (This.kind="sparkline")
            return This._renderSparkline($formatter; $width; $height)
            
        : (This.kind="table")
            return This._renderTable($formatter; $width; $height)
            
        : (This.kind="log")
            return This._renderLog($formatter; $width; $height)
            
        Else 
            return This._renderLeaf($formatter; $width; $height)
    End case
    
Function _renderGauge($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $line : Text
    var $contentWidth : Integer
    
    $contentWidth:=$width
    If (This.boxed)
        $contentWidth:=$contentWidth-4
    End if
    If ($contentWidth<4)
        $contentWidth:=4
    End if
    
    $line:=$formatter.gauge(This.percent; $contentWidth; This.label)
    
    If (This.boxed)
        return This._textToSizedLines($formatter.box(This.title; New collection($line); $width; This._effectiveStyle("accent")); $formatter; $width; $height)
    End if
    
    return This._textToSizedLines($line; $formatter; $width; $height)
    
Function _renderSparkline($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $line : Text
    var $contentWidth : Integer
    
    $contentWidth:=$width
    If (This.boxed)
        $contentWidth:=$contentWidth-4
    End if
    If ($contentWidth<1)
        $contentWidth:=1
    End if
    
    $line:=$formatter.sparkline(This.values; $contentWidth)
    
    If (This.boxed)
        return This._textToSizedLines($formatter.box(This.title; New collection($line); $width; This._effectiveStyle("accent")); $formatter; $width; $height)
    End if
    
    return This._textToSizedLines($line; $formatter; $width; $height)
    
Function _renderTable($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $table : Text
    $table:=$formatter.table(This.headers; This.rows; New collection)
    return This._textToSizedLines($table; $formatter; $width; $height)
    
Function _renderLog($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    return This._textToSizedLines($formatter.logPane(This.title; This.lines; $width; $height); $formatter; $width; $height)
    
Function _renderLeaf($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $lines : Collection
    var $i : Integer
    
    If (This.boxed)
        return This._textToSizedLines($formatter.box(This.title; This.lines; $width; This._effectiveStyle("accent")); $formatter; $width; $height)
    End if
    
    $lines:=New collection
    For ($i; 0; This.lines.length-1)
        var $line : Text
        $line:=String(This.lines[$i])
        If (This.styleName#"")
            $line:=$formatter.theme.styleText(This.styleName; $line; $formatter.caps)
        End if
        $lines.push($formatter.metrics.fit($line; $width; ""; " "))
    End for
    
    return This._ensureLineCount($lines; $formatter; $width; $height)
    
Function _renderHSplit($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $out : Collection
    var $sizes : Collection
    var $i : Integer
    
    If (This.children.length=0)
        return This._ensureLineCount(New collection; $formatter; $width; $height)
    End if
    
    $sizes:=This._computeSizes($height)
    $out:=New collection
    
    For ($i; 0; This.children.length-1)
        var $child : cs.Tile
        var $childLines : Collection
        var $j : Integer
        
        $child:=This.children[$i]
        $childLines:=$child.render($formatter; $width; $sizes[$i])
        
        For ($j; 0; $childLines.length-1)
            $out.push($childLines[$j])
        End for
    End for
    
    return This._ensureLineCount($out; $formatter; $width; $height)
    
Function _renderVSplit($formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $out : Collection
    var $sizes : Collection
    var $rendered : Collection
    var $i : Integer
    var $row : Integer
    
    If (This.children.length=0)
        return This._ensureLineCount(New collection; $formatter; $width; $height)
    End if
    
    $sizes:=This._computeSizes($width)
    $rendered:=New collection
    
    For ($i; 0; This.children.length-1)
        var $child : cs.Tile
        $child:=This.children[$i]
        $rendered.push($child.render($formatter; $sizes[$i]; $height))
    End for
    
    $out:=New collection
    For ($row; 0; $height-1)
        var $line : Text
        $line:=""
        
        For ($i; 0; $rendered.length-1)
            var $childLines : Collection
            var $piece : Text
            
            $childLines:=$rendered[$i]
            If ($row<$childLines.length)
                $piece:=String($childLines[$row])
            Else 
                $piece:=""
            End if
            
            $line:=$line+$formatter.metrics.fit($piece; $sizes[$i]; ""; " ")
        End for
        
        $out.push($formatter.metrics.fit($line; $width; ""; " "))
    End for
    
    return $out
    
Function _computeSizes($total : Integer) : Collection
    var $sizes : Collection
    var $used : Integer
    var $weightSum : Real
    var $i : Integer
    
    $sizes:=New collection
    $used:=0
    $weightSum:=0
    
    For ($i; 0; This.children.length-1)
        var $child : cs.Tile
        var $size : Integer
        
        $child:=This.children[$i]
        If ($child.minSize<1)
            $child.minSize:=1
        End if
        
        If ($child.fixed>0)
            $size:=$child.fixed
        Else 
            $size:=$child.minSize
            If ($child.weight<=0)
                $child.weight:=1
            End if
            $weightSum:=$weightSum+$child.weight
        End if
        
        $sizes.push($size)
        $used:=$used+$size
    End for
    
    var $remaining : Integer
    $remaining:=$total-$used
    
    If (($remaining>0) & ($weightSum>0))
        var $added : Integer
        $added:=0
        
        For ($i; 0; $sizes.length-1)
            $child:=This.children[$i]
            If ($child.fixed<=0)
                var $delta : Integer
                $delta:=Int((($remaining*$child.weight)/$weightSum))
                $sizes[$i]:=$sizes[$i]+$delta
                $added:=$added+$delta
            End if
        End for
        
        $remaining:=$remaining-$added
        $i:=0
        While ($remaining>0)
            If (This.children[$i].fixed<=0)
                $sizes[$i]:=$sizes[$i]+1
                $remaining:=$remaining-1
            End if
            $i:=$i+1
            If ($i>=$sizes.length)
                $i:=0
            End if
        End while
    End if
    
    var $oversize : Integer
    $oversize:=This._sum($sizes)-$total
    
    While ($oversize>0)
        var $reduced : Boolean
        $reduced:=False
        
        For ($i; 0; $sizes.length-1)
            $child:=This.children[$i]
            If ($sizes[$i]>$child.minSize)
                $sizes[$i]:=$sizes[$i]-1
                $oversize:=$oversize-1
                $reduced:=True
                If ($oversize=0)
                    $i:=$sizes.length
                End if
            End if
        End for
        
        If (Not($reduced))
            $oversize:=0
        End if
    End while
    
    While (This._sum($sizes)<$total)
        $sizes[$sizes.length-1]:=$sizes[$sizes.length-1]+1
    End while
    
    return $sizes
    
Function _sum($values : Collection) : Integer
    var $sum : Integer
    var $i : Integer
    $sum:=0
    
    For ($i; 0; $values.length-1)
        $sum:=$sum+Num($values[$i])
    End for
    
    return $sum
    
Function _textToSizedLines($text : Text; $formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $raw : Text
    var $parts : Collection
    var $out : Collection
    var $i : Integer
    
    $raw:=String($text)
    $raw:=Replace string($raw; Char(13)+Char(10); Char(10))
    $raw:=Replace string($raw; Char(13); Char(10))
    
    $parts:=Split string($raw; Char(10))
    $out:=New collection
    
    For ($i; 0; $parts.length-1)
        $out.push($formatter.metrics.fit(String($parts[$i]); $width; ""; " "))
    End for
    
    return This._ensureLineCount($out; $formatter; $width; $height)
    
Function _ensureLineCount($lines : Collection; $formatter : cs.Formatter; $width : Integer; $height : Integer) : Collection
    var $out : Collection
    var $i : Integer
    
    $out:=New collection
    
    For ($i; 0; $height-1)
        If ($i<$lines.length)
            $out.push($formatter.metrics.fit(String($lines[$i]); $width; ""; " "))
        Else 
            $out.push(This._blank($width))
        End if
    End for
    
    return $out
    
Function _blank($width : Integer) : Text
    var $text : Text
    var $i : Integer
    $text:=""
    
    For ($i; 1; $width)
        $text:=$text+" "
    End for
    
    return $text
    
Function _effectiveStyle($defaultStyle : Text) : Text
    If (This.styleName#"")
        return This.styleName
    End if
    return $defaultStyle
    
Function _copyCollection($source : Collection) : Collection
    var $copy : Collection
    var $i : Integer
    $copy:=New collection
    
    If ($source=Null)
        return $copy
    End if
    
    For ($i; 0; $source.length-1)
        $copy.push($source[$i])
    End for
    
    return $copy
