property theme : cs.Theme
property metrics : cs.TextMetrics
property caps : cs.TerminalCapabilities

Class constructor($theme : cs.Theme; $caps : cs.TerminalCapabilities)
	This.theme:=$theme
	If (This.theme=Null)
		This.theme:=cs.Theme.new("default")
	End if 
	
	This.metrics:=cs.TextMetrics.new()
	
	This.caps:=$caps
	If (This.caps=Null)
		This.caps:=cs.TerminalCapabilities.new().detectFromSnapshot(New object("term"; "xterm-256color"; "colors"; 256))
	End if 
	
Function setTheme($theme : cs.Theme) : cs.Formatter
	If ($theme#Null)
		This.theme:=$theme
	End if 
	return This
	
Function setCapabilities($caps : cs.TerminalCapabilities) : cs.Formatter
	If ($caps#Null)
		This.caps:=$caps
	End if 
	return This
	
Function detectCapabilitiesFromPTYOutput($output : Text) : cs.Formatter
	This.caps:=cs.TerminalCapabilities.new().detectFromPTYOutput($output)
	return This
	
Function gauge($value : Real; $width : Integer; $label : Text) : Text
	If ($width<4)
		$width:=4
	End if 
	$value:=This._clampPercent($value)
	
	var $fill : Integer
	$fill:=Int((($value*$width)/100)+0.5)
	
	var $full : Text
	var $empty : Text
	$full:=This._repeat("█"; $fill)
	$empty:=This._repeat("░"; $width-$fill)
	
	var $style : Text
	$style:=This._styleForPercent($value)
	
	var $bar : Text
	$bar:=This.theme.styleText($style; $full; This.caps)\
		+This.theme.styleText("muted"; $empty; This.caps)
	
	var $pct : Integer
	$pct:=Int($value+0.5)
	
	return $label+" ["+$bar+"] "+String($pct)+"%"
	
Function sparkline($values : Collection; $width : Integer) : Text
	var $chars : Collection
	$chars:=New collection("▁"; "▂"; "▃"; "▄"; "▅"; "▆"; "▇"; "█")
	
	If (($values=Null) | ($values.length=0))
		return ""
	End if 
	
	If ($width<1)
		$width:=1
	End if 
	
	var $min : Real
	var $max : Real
	var $i : Integer
	
	$min:=Num($values[0])
	$max:=Num($values[0])
	
	For ($i; 1; $values.length-1)
		var $v : Real
		$v:=Num($values[$i])
		If ($v<$min)
			$min:=$v
		End if 
		If ($v>$max)
			$max:=$v
		End if 
	End for 
	
	var $range : Real
	$range:=$max-$min
	If ($range=0)
		$range:=1
	End if 
	
	var $out : Text
	$out:=""
	
	For ($i; 0; $width-1)
		var $sourceIndex : Integer
		If ($width=1)
			$sourceIndex:=0
		Else 
			$sourceIndex:=Int((($i*($values.length-1))/($width-1))+0.5)
		End if 
		
		var $val : Real
		$val:=Num($values[$sourceIndex])
		
		var $norm : Real
		$norm:=($val-$min)/$range
		If ($norm<0)
			$norm:=0
		End if 
		If ($norm>1)
			$norm:=1
		End if 
		
		var $level : Integer
		$level:=Int(($norm*7)+0.5)
		If ($level<0)
			$level:=0
		End if 
		If ($level>7)
			$level:=7
		End if 
		
		var $style : Text
		$style:=This._styleForPercent($norm*100)
		
		$out:=$out+This.theme.styleText($style; $chars[$level]; This.caps)
	End for 
	
	return $out
	
Function box($title : Text; $lines : Collection; $width : Integer; $styleName : Text) : Text
	$styleName:=$styleName || "accent"
	If ($width<4)
		$width:=4
	End if 
	
	var $inner : Integer
	$inner:=$width-2
	
	var $top : Text
	var $bottom : Text
	$top:="┌"+This._repeat("─"; $inner)+"┐"
	$bottom:="└"+This._repeat("─"; $inner)+"┘"
	
	var $all : Collection
	$all:=New collection
	$all.push(This.theme.styleText($styleName; $top; This.caps))
	
	If ($title#"")
		var $titleLine : Text
		$titleLine:="│"+This.metrics.fit($title; $inner; ""; " ")+"│"
		$all.push(This.theme.styleText($styleName; $titleLine; This.caps))
	End if 
	
	If ($lines=Null)
		$lines:=New collection
	End if 
	
	var $i : Integer
	For ($i; 0; $lines.length-1)
		var $line : Text
		$line:=String($lines[$i])
		var $content : Text
		$content:=This.metrics.fit($line; $inner; ""; " ")
		$all.push(This.theme.styleText($styleName; "│"; This.caps)+$content+This.theme.styleText($styleName; "│"; This.caps))
	End for 
	
	$all.push(This.theme.styleText($styleName; $bottom; This.caps))
	return This._joinLines($all)
	
Function logPane($title : Text; $logs : Collection; $width : Integer; $height : Integer) : Text
	If ($height<3)
		$height:=3
	End if 
	var $contentRows : Integer
	$contentRows:=$height-2
	If ($title#"")
		$contentRows:=$contentRows-1
	End if 
	If ($contentRows<0)
		$contentRows:=0
	End if 
	
	var $lines : Collection
	$lines:=New collection
	
	If ($logs#Null)
		var $start : Integer
		$start:=$logs.length-$contentRows
		If ($start<0)
			$start:=0
		End if 
		
		var $i : Integer
		For ($i; $start; $logs.length-1)
			$lines.push(String($logs[$i]))
		End for 
	End if 
	
	While ($lines.length<$contentRows)
		$lines.push("")
	End while 
	
	return This.box($title; $lines; $width; "muted")
	
Function table($headers : Collection; $rows : Collection; $widths : Collection) : Text
	If ($headers=Null)
		$headers:=New collection
	End if 
	If ($rows=Null)
		$rows:=New collection
	End if 
	
	var $colCount : Integer
	$colCount:=$headers.length
	If ($colCount=0)
		return ""
	End if 
	
	If (($widths=Null) | ($widths.length=0))
		$widths:=This._inferWidths($headers; $rows)
	End if 
	
	var $lineTop : Text
	var $lineSep : Text
	var $lineBottom : Text
	$lineTop:=This._makeTableBorder("┌"; "┬"; "┐"; $widths)
	$lineSep:=This._makeTableBorder("├"; "┼"; "┤"; $widths)
	$lineBottom:=This._makeTableBorder("└"; "┴"; "┘"; $widths)
	
	var $out : Collection
	$out:=New collection
	$out.push(This.theme.styleText("accent"; $lineTop; This.caps))
	$out.push(This._makeRow($headers; $widths; "title"))
	$out.push(This.theme.styleText("accent"; $lineSep; This.caps))
	
	var $r : Integer
	For ($r; 0; $rows.length-1)
		var $row : Collection
		$row:=$rows[$r]
		If ($row=Null)
			$row:=New collection
		End if 
		$out.push(This._makeRow($row; $widths; "info"))
	End for 
	
	$out.push(This.theme.styleText("accent"; $lineBottom; This.caps))
	return This._joinLines($out)
	
Function _makeRow($cols : Collection; $widths : Collection; $styleName : Text) : Text
	var $out : Text
	var $i : Integer
	$out:=This.theme.styleText("accent"; "│"; This.caps)
	
	For ($i; 0; $widths.length-1)
		var $text : Text
		If (($cols#Null) & ($i<$cols.length))
			$text:=String($cols[$i])
		Else 
			$text:=""
		End if 
		
		$out:=$out+This.theme.styleText($styleName; This.metrics.fit($text; $widths[$i]; ""; " "); This.caps)
		$out:=$out+This.theme.styleText("accent"; "│"; This.caps)
	End for 
	
	return $out
	
Function _inferWidths($headers : Collection; $rows : Collection) : Collection
	var $widths : Collection
	var $c : Integer
	
	$widths:=New collection
	
	For ($c; 0; $headers.length-1)
		var $w : Integer
		$w:=Length(String($headers[$c]))
		If ($w<3)
			$w:=3
		End if 
		$widths.push($w)
	End for 
	
	var $r : Integer
	For ($r; 0; $rows.length-1)
		var $row : Collection
		$row:=$rows[$r]
		If ($row#Null)
			For ($c; 0; $headers.length-1)
				var $txt : Text
				var $len : Integer
				$txt:=""
				If ($c<$row.length)
					$txt:=String($row[$c])
				End if 
				$len:=Length(This.metrics.strip($txt))
				If ($len>$widths[$c])
					$widths[$c]:=$len
				End if 
			End for 
		End if 
	End for 
	
	return $widths
	
Function _makeTableBorder($left : Text; $mid : Text; $right : Text; $widths : Collection) : Text
	var $out : Text
	var $i : Integer
	$out:=$left
	
	For ($i; 0; $widths.length-1)
		$out:=$out+This._repeat("─"; $widths[$i])
		If ($i<($widths.length-1))
			$out:=$out+$mid
		End if 
	End for 
	
	return $out+$right
	
Function _styleForPercent($value : Real) : Text
	If ($value>=80)
		return "success"
	End if 
	If ($value>=45)
		return "warning"
	End if 
	return "error"
	
Function _clampPercent($value : Real) : Real
	If ($value<0)
		return 0
	End if 
	If ($value>100)
		return 100
	End if 
	return $value
	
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
	
Function _repeat($text : Text; $count : Integer) : Text
	var $out : Text
	var $i : Integer
	
	If ($count<=0)
		return ""
	End if 
	
	$out:=""
	For ($i; 1; $count)
		$out:=$out+$text
	End for 
	
	return $out
	