property source : Text
property term : Text
property colorterm : Text
property noColor : Boolean
property colors : Integer
property level : Integer
property supportsAnsi : Boolean
property supportsColor : Boolean
property supports256 : Boolean
property supportsTrueColor : Boolean

Class constructor
	This.source:="unknown"
	This.term:=""
	This.colorterm:=""
	This.noColor:=False
	This.colors:=0
	This.level:=0
	This.supportsAnsi:=False
	This.supportsColor:=False
	This.supports256:=False
	This.supportsTrueColor:=False
	
Function detectFromSnapshot($snapshot : Object) : cs.TerminalCapabilities
	If ($snapshot=Null)
		$snapshot:=New object
	End if 
	
	This.source:=String($snapshot.source)
	If (This.source="")
		This.source:="snapshot"
	End if 
	
	This.term:=String($snapshot.term)
	This.colorterm:=String($snapshot.colorterm)
	This.colors:=Num($snapshot.colors)
	
	var $noColorText : Text
	$noColorText:=""
	If (OB Is defined($snapshot; "noColor"))
		$noColorText:=Lowercase(This._trim(String($snapshot.noColor)))
	End if 
	This.noColor:=($noColorText#"") & ($noColorText#"0") & ($noColorText#"false") & ($noColorText#"no")
	
	This._evaluate()
	return This
	
Function detectFromPTYOutput($text : Text) : cs.TerminalCapabilities
	var $raw : Text
	$raw:=String($text)
	$raw:=Replace string($raw; Char(13)+Char(10); Char(10))
	$raw:=Replace string($raw; Char(13); Char(10))
	
	var $snapshot : Object
	$snapshot:=New object("source"; "pty-output"; "term"; ""; "colorterm"; ""; "colors"; -1; "noColor"; "")
	
	var $lines : Collection
	$lines:=Split string($raw; Char(10))
	
	var $i : Integer
	For ($i; 0; $lines.length-1)
		var $line : Text
		$line:=This._trim(String($lines[$i]))
		If ($line#"")
			var $lower : Text
			$lower:=Lowercase($line)
			
			If (Position("term="; $lower)=1)
				$snapshot.term:=This._afterEquals($line)
			Else 
				If (Position("colorterm="; $lower)=1)
					$snapshot.colorterm:=This._afterEquals($line)
				Else 
					If (Position("no_color="; $lower)=1)
						$snapshot.noColor:=This._afterEquals($line)
					Else 
						If (Position("colors="; $lower)=1)
							$snapshot.colors:=This._firstInteger(This._afterEquals($line))
						Else 
							// Fallback: allow plain numeric line from "tput colors"
							var $n : Integer
							$n:=This._firstInteger($line)
							If (($n>=0) & (Length($line)<=6))
								$snapshot.colors:=$n
							End if 
						End if 
					End if 
				End if 
			End if 
		End if 
	End for 
	
	return This.detectFromSnapshot($snapshot)
	
Function toObject() : Object
	return New object(\
		"source"; This.source; \
		"term"; This.term; \
		"colorterm"; This.colorterm; \
		"noColor"; This.noColor; \
		"colors"; This.colors; \
		"level"; This.level; \
		"supportsAnsi"; This.supportsAnsi; \
		"supportsColor"; This.supportsColor; \
		"supports256"; This.supports256; \
		"supportsTrueColor"; This.supportsTrueColor)
	
Function adaptStyle($style : Object) : Object
	If ($style=Null)
		return New object
	End if 
	
	If (This.supportsTrueColor)
		return OB Copy($style)
	End if 
	
	var $adapted : Object
	$adapted:=This._copyCommonStyle($style)
	
	If (This.supports256)
		This._adaptColorTo256($style; $adapted; True)
		This._adaptColorTo256($style; $adapted; False)
		return $adapted
	End if 
	
	If (This.supportsAnsi)
		This._adaptColorToAnsi($style; $adapted; True)
		This._adaptColorToAnsi($style; $adapted; False)
		return $adapted
	End if 
	
	return $adapted
	
Function _evaluate()
	This.level:=0
	This.supportsAnsi:=False
	This.supportsColor:=False
	This.supports256:=False
	This.supportsTrueColor:=False
	
	If (This.noColor)
		return 
	End if 
	
	var $termLower : Text
	var $ctLower : Text
	$termLower:=Lowercase(This.term)
	$ctLower:=Lowercase(This.colorterm)
	
	If ((Position("truecolor"; $ctLower)>0) | (Position("24bit"; $ctLower)>0) | (This.colors>=16777216))
		This.level:=16777216
	Else 
		If (This.colors>=256)
			This.level:=256
		Else 
			If (This.colors>=8)
				This.level:=16
			Else 
				If (This._looksAnsiCapable($termLower))
					This.level:=16
				End if 
			End if 
		End if 
	End if 
	
	This.supportsTrueColor:=(This.level=16777216)
	This.supports256:=((This.level=256) | This.supportsTrueColor)
	This.supportsAnsi:=(This.level>=16)
	This.supportsColor:=This.supportsAnsi
	
Function _looksAnsiCapable($termLower : Text) : Boolean
	return (Position("xterm"; $termLower)>0)\
		 | (Position("ansi"; $termLower)>0)\
		 | (Position("screen"; $termLower)>0)\
		 | (Position("tmux"; $termLower)>0)\
		 | (Position("vt"; $termLower)>0)\
		 | (Position("color"; $termLower)>0)\
		 | (Position("rxvt"; $termLower)>0)\
		 | (Position("linux"; $termLower)>0)
	
Function _adaptColorTo256($source : Object; $target : Object; $foreground : Boolean)
	var $key : Text
	$key:=This._colorKey($foreground; "Index")
	
	If (OB Is defined($source; $key))
		$target[$key]:=This._clampByte(Num($source[$key]))
		return 
	End if 
	
	var $rgb : Object
	$rgb:=This._extractRGB($source; $foreground)
	If ($rgb.ok)
		$target[$key]:=This._rgbToXtermIndex($rgb.r; $rgb.g; $rgb.b)
	End if 
	
Function _adaptColorToAnsi($source : Object; $target : Object; $foreground : Boolean)
	var $name : Text
	$name:=This._extractAnsiName($source; $foreground)
	
	If ($name#"")
		$target[This._colorKey($foreground; "Name")]:=$name
	End if 
	
Function _extractAnsiName($style : Object; $foreground : Boolean) : Text
	var $nameKey : Text
	$nameKey:=This._colorKey($foreground; "Name")
	
	If (OB Is defined($style; $nameKey))
		var $name : Text
		$name:=This._normalizeAnsiName(String($style[$nameKey]))
		If ($name#"")
			return $name
		End if 
	End if 
	
	var $indexKey : Text
	$indexKey:=This._colorKey($foreground; "Index")
	If (OB Is defined($style; $indexKey))
		return This._indexToAnsiName(Num($style[$indexKey]))
	End if 
	
	var $rgb : Object
	$rgb:=This._extractRGB($style; $foreground)
	If ($rgb.ok)
		return This._rgbToAnsiName($rgb.r; $rgb.g; $rgb.b)
	End if 
	
	return ""
	
Function _extractRGB($style : Object; $foreground : Boolean) : Object
	var $hexKey : Text
	$hexKey:=This._colorKey($foreground; "Hex")
	If (OB Is defined($style; $hexKey))
		var $fromHex : Object
		$fromHex:=This._parseHexColor(String($style[$hexKey]))
		If ($fromHex.ok)
			return $fromHex
		End if 
	End if 
	
	var $rgbKey : Text
	$rgbKey:=This._colorKey($foreground; "RGB")
	If (OB Is defined($style; $rgbKey))
		var $rgbCol : Collection
		$rgbCol:=$style[$rgbKey]
		If (($rgbCol#Null) & ($rgbCol.length>=3))
			return New object("ok"; True; "r"; This._clampByte(Num($rgbCol[0])); "g"; This._clampByte(Num($rgbCol[1])); "b"; This._clampByte(Num($rgbCol[2])))
		End if 
	End if 
	
	var $indexKey : Text
	$indexKey:=This._colorKey($foreground; "Index")
	If (OB Is defined($style; $indexKey))
		var $idx : Integer
		$idx:=This._clampByte(Num($style[$indexKey]))
		return This._xtermIndexToRGB($idx)
	End if 
	
	var $nameKey : Text
	$nameKey:=This._colorKey($foreground; "Name")
	If (OB Is defined($style; $nameKey))
		var $fromName : Object
		$fromName:=This._ansiNameToRGB(String($style[$nameKey]))
		If ($fromName.ok)
			return $fromName
		End if 
	End if 
	
	return New object("ok"; False; "r"; 0; "g"; 0; "b"; 0)
	
Function _copyCommonStyle($style : Object) : Object
	var $out : Object
	$out:=New object
	
	If ($style.reset=True)
		$out.reset:=True
	End if 
	If ($style.bold=True)
		$out.bold:=True
	End if 
	If ($style.dim=True)
		$out.dim:=True
	End if 
	If ($style.italic=True)
		$out.italic:=True
	End if 
	If ($style.underline=True)
		$out.underline:=True
	End if 
	If ($style.blink=True)
		$out.blink:=True
	End if 
	If ($style.inverse=True)
		$out.inverse:=True
	End if 
	If ($style.hidden=True)
		$out.hidden:=True
	End if 
	If (($style.strike=True) | ($style.strikethrough=True))
		$out.strike:=True
	End if 
	
	return $out
	
Function _colorKey($foreground : Boolean; $suffix : Text) : Text
	If ($foreground)
		return "fg"+$suffix
	End if 
	return "bg"+$suffix
	
Function _normalizeAnsiName($name : Text) : Text
	var $key : Text
	$key:=Lowercase($name)
	$key:=Replace string($key; "_"; "")
	$key:=Replace string($key; "-"; "")
	$key:=Replace string($key; " "; "")
	
	Case of 
		: ($key="black")
			return "black"
		: (($key="gray") | ($key="grey") | ($key="brightblack"))
			return "brightblack"
		: ($key="red")
			return "red"
		: ($key="green")
			return "green"
		: ($key="yellow")
			return "yellow"
		: ($key="blue")
			return "blue"
		: ($key="magenta")
			return "magenta"
		: ($key="cyan")
			return "cyan"
		: ($key="white")
			return "white"
		: (($key="lightred") | ($key="brightred"))
			return "brightred"
		: (($key="lightgreen") | ($key="brightgreen"))
			return "brightgreen"
		: (($key="lightyellow") | ($key="brightyellow"))
			return "brightyellow"
		: (($key="lightblue") | ($key="brightblue"))
			return "brightblue"
		: (($key="lightmagenta") | ($key="brightmagenta"))
			return "brightmagenta"
		: (($key="lightcyan") | ($key="brightcyan"))
			return "brightcyan"
		: (($key="lightwhite") | ($key="brightwhite"))
			return "brightwhite"
	End case 
	
	return ""
	
Function _indexToAnsiName($index : Integer) : Text
	var $names : Collection
	$names:=New collection("black"; "red"; "green"; "yellow"; "blue"; "magenta"; "cyan"; "white"; "brightblack"; "brightred"; "brightgreen"; "brightyellow"; "brightblue"; "brightmagenta"; "brightcyan"; "brightwhite")
	
	$index:=This._clampByte($index)
	If ($index<16)
		return $names[$index]
	End if 
	
	var $rgb : Object
	$rgb:=This._xtermIndexToRGB($index)
	return This._rgbToAnsiName($rgb.r; $rgb.g; $rgb.b)
	
Function _rgbToAnsiName($r : Integer; $g : Integer; $b : Integer) : Text
	var $palette : Collection
	$palette:=New collection(\
		New object("name"; "black"; "r"; 0; "g"; 0; "b"; 0); \
		New object("name"; "red"; "r"; 205; "g"; 49; "b"; 49); \
		New object("name"; "green"; "r"; 13; "g"; 188; "b"; 121); \
		New object("name"; "yellow"; "r"; 229; "g"; 229; "b"; 16); \
		New object("name"; "blue"; "r"; 36; "g"; 114; "b"; 200); \
		New object("name"; "magenta"; "r"; 188; "g"; 63; "b"; 188); \
		New object("name"; "cyan"; "r"; 17; "g"; 168; "b"; 205); \
		New object("name"; "white"; "r"; 229; "g"; 229; "b"; 229); \
		New object("name"; "brightblack"; "r"; 102; "g"; 102; "b"; 102); \
		New object("name"; "brightred"; "r"; 241; "g"; 76; "b"; 76); \
		New object("name"; "brightgreen"; "r"; 35; "g"; 209; "b"; 139); \
		New object("name"; "brightyellow"; "r"; 245; "g"; 245; "b"; 67); \
		New object("name"; "brightblue"; "r"; 59; "g"; 142; "b"; 234); \
		New object("name"; "brightmagenta"; "r"; 214; "g"; 112; "b"; 214); \
		New object("name"; "brightcyan"; "r"; 41; "g"; 184; "b"; 219); \
		New object("name"; "brightwhite"; "r"; 255; "g"; 255; "b"; 255))
	
	var $bestName : Text
	var $bestDist : Real
	var $i : Integer
	
	$bestName:="white"
	$bestDist:=1000000000000
	
	For ($i; 0; $palette.length-1)
		var $p : Object
		$p:=$palette[$i]
		var $dr : Real
		var $dg : Real
		var $db : Real
		var $dist : Real
		
		$dr:=$r-$p.r
		$dg:=$g-$p.g
		$db:=$b-$p.b
		$dist:=($dr*$dr)+($dg*$dg)+($db*$db)
		
		If ($dist<$bestDist)
			$bestDist:=$dist
			$bestName:=String($p.name)
		End if 
	End for 
	
	return $bestName
	
Function _rgbToXtermIndex($r : Integer; $g : Integer; $b : Integer) : Integer
	$r:=This._clampByte($r)
	$g:=This._clampByte($g)
	$b:=This._clampByte($b)
	
	var $steps : Collection
	$steps:=New collection(0; 95; 135; 175; 215; 255)
	
	var $ri : Integer
	var $gi : Integer
	var $bi : Integer
	$ri:=This._nearestStepIndex($r; $steps)
	$gi:=This._nearestStepIndex($g; $steps)
	$bi:=This._nearestStepIndex($b; $steps)
	
	var $cubeR : Integer
	var $cubeG : Integer
	var $cubeB : Integer
	$cubeR:=$steps[$ri]
	$cubeG:=$steps[$gi]
	$cubeB:=$steps[$bi]
	
	var $cubeDist : Real
	$cubeDist:=This._colorDist2($r; $g; $b; $cubeR; $cubeG; $cubeB)
	
	var $grayIdx : Integer
	var $avg : Real
	$avg:=($r+$g+$b)/3
	$grayIdx:=Int($avg+0.5)
	$grayIdx:=Int((($grayIdx-8)/10)+0.5)
	If ($grayIdx<0)
		$grayIdx:=0
	End if 
	If ($grayIdx>23)
		$grayIdx:=23
	End if 
	
	var $gray : Integer
	$gray:=8+($grayIdx*10)
	var $grayDist : Real
	$grayDist:=This._colorDist2($r; $g; $b; $gray; $gray; $gray)
	
	If ($grayDist<$cubeDist)
		return 232+$grayIdx
	End if 
	
	return 16+($ri*36)+($gi*6)+$bi
	
Function _nearestStepIndex($value : Integer; $steps : Collection) : Integer
	var $best : Integer
	var $bestDiff : Integer
	var $i : Integer
	
	$best:=0
	$bestDiff:=1000000
	
	For ($i; 0; $steps.length-1)
		var $d : Integer
		$d:=Abs($value-$steps[$i])
		If ($d<$bestDiff)
			$bestDiff:=$d
			$best:=$i
		End if 
	End for 
	
	return $best
	
Function _xtermIndexToRGB($index : Integer) : Object
	$index:=This._clampByte($index)
	
	var $palette16 : Collection
	$palette16:=New collection(\
		New object("r"; 0; "g"; 0; "b"; 0); \
		New object("r"; 205; "g"; 49; "b"; 49); \
		New object("r"; 13; "g"; 188; "b"; 121); \
		New object("r"; 229; "g"; 229; "b"; 16); \
		New object("r"; 36; "g"; 114; "b"; 200); \
		New object("r"; 188; "g"; 63; "b"; 188); \
		New object("r"; 17; "g"; 168; "b"; 205); \
		New object("r"; 229; "g"; 229; "b"; 229); \
		New object("r"; 102; "g"; 102; "b"; 102); \
		New object("r"; 241; "g"; 76; "b"; 76); \
		New object("r"; 35; "g"; 209; "b"; 139); \
		New object("r"; 245; "g"; 245; "b"; 67); \
		New object("r"; 59; "g"; 142; "b"; 234); \
		New object("r"; 214; "g"; 112; "b"; 214); \
		New object("r"; 41; "g"; 184; "b"; 219); \
		New object("r"; 255; "g"; 255; "b"; 255))
	
	If ($index<16)
		var $p16 : Object
		$p16:=$palette16[$index]
		return New object("ok"; True; "r"; $p16.r; "g"; $p16.g; "b"; $p16.b)
	End if 
	
	If (($index>=16) & ($index<=231))
		var $idx : Integer
		var $ri : Integer
		var $gi : Integer
		var $bi : Integer
		var $steps : Collection
		
		$idx:=$index-16
		$ri:=Int($idx/36)
		$gi:=Int(($idx-($ri*36))/6)
		$bi:=$idx-($ri*36)-($gi*6)
		$steps:=New collection(0; 95; 135; 175; 215; 255)
		
		return New object("ok"; True; "r"; $steps[$ri]; "g"; $steps[$gi]; "b"; $steps[$bi])
	End if 
	
	var $gray : Integer
	$gray:=8+(($index-232)*10)
	return New object("ok"; True; "r"; $gray; "g"; $gray; "b"; $gray)
	
Function _ansiNameToRGB($name : Text) : Object
	var $n : Text
	$n:=This._normalizeAnsiName($name)
	
	Case of 
		: ($n="black")
			return New object("ok"; True; "r"; 0; "g"; 0; "b"; 0)
		: ($n="red")
			return New object("ok"; True; "r"; 205; "g"; 49; "b"; 49)
		: ($n="green")
			return New object("ok"; True; "r"; 13; "g"; 188; "b"; 121)
		: ($n="yellow")
			return New object("ok"; True; "r"; 229; "g"; 229; "b"; 16)
		: ($n="blue")
			return New object("ok"; True; "r"; 36; "g"; 114; "b"; 200)
		: ($n="magenta")
			return New object("ok"; True; "r"; 188; "g"; 63; "b"; 188)
		: ($n="cyan")
			return New object("ok"; True; "r"; 17; "g"; 168; "b"; 205)
		: ($n="white")
			return New object("ok"; True; "r"; 229; "g"; 229; "b"; 229)
		: ($n="brightblack")
			return New object("ok"; True; "r"; 102; "g"; 102; "b"; 102)
		: ($n="brightred")
			return New object("ok"; True; "r"; 241; "g"; 76; "b"; 76)
		: ($n="brightgreen")
			return New object("ok"; True; "r"; 35; "g"; 209; "b"; 139)
		: ($n="brightyellow")
			return New object("ok"; True; "r"; 245; "g"; 245; "b"; 67)
		: ($n="brightblue")
			return New object("ok"; True; "r"; 59; "g"; 142; "b"; 234)
		: ($n="brightmagenta")
			return New object("ok"; True; "r"; 214; "g"; 112; "b"; 214)
		: ($n="brightcyan")
			return New object("ok"; True; "r"; 41; "g"; 184; "b"; 219)
		: ($n="brightwhite")
			return New object("ok"; True; "r"; 255; "g"; 255; "b"; 255)
	End case 
	
	return New object("ok"; False; "r"; 0; "g"; 0; "b"; 0)
	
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
	
Function _colorDist2($r1 : Integer; $g1 : Integer; $b1 : Integer; $r2 : Integer; $g2 : Integer; $b2 : Integer) : Real
	var $dr : Real
	var $dg : Real
	var $db : Real
	$dr:=$r1-$r2
	$dg:=$g1-$g2
	$db:=$b1-$b2
	return ($dr*$dr)+($dg*$dg)+($db*$db)
	
Function _clampByte($value : Integer) : Integer
	If ($value<0)
		return 0
	End if 
	If ($value>255)
		return 255
	End if 
	return $value
	
Function _afterEquals($line : Text) : Text
	var $p : Integer
	$p:=Position("="; $line)
	If ($p=0)
		return ""
	End if 
	return This._trim(Substring($line; $p+1))
	
Function _firstInteger($line : Text) : Integer
	var $digits : Text
	$digits:=""
	
	var $i : Integer
	var $started : Boolean
	$started:=False
	
	For ($i; 1; Length($line))
		var $code : Integer
		$code:=Character code(Substring($line; $i; 1))
		If (($code>=48) & ($code<=57))
			$digits:=$digits+Substring($line; $i; 1)
			$started:=True
		Else 
			If ($started)
				$i:=Length($line)+1
			End if 
		End if 
	End for 
	
	If ($digits="")
		return -1
	End if 
	return Num($digits)
	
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
	