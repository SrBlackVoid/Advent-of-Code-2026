Enum Waypoint {
	r
	o
	y
	g
	b
	v
}

function Get-Distance {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[Waypoint]$CurrentSpot,

		[Parameter(Mandatory)]
		[Waypoint]$Target
	)

	$currentValue = [int]$CurrentSpot
	$targetValue = [int]$Target

	if ($targetValue -gt $currentValue) {
		return ($targetValue - $currentValue)
	} else {
		return ($targetValue + 6 - $currentValue)
	}
}

function Day2Problem1 {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory,ParameterSetName = "FileInput")]
		[string]$InputPath,

		[Parameter(Mandatory,ParameterSetName = "DirectInput")]
		[string]$InputData
	)

	$inputData = if ($PSCmdlet.ParameterSetName -eq "FileInput") {
		Get-Content -Path $InputPath -ErrorAction Stop
	} else { $InputData }
	if ($inputData -notmatch "[roygbv]+") {
		throw "Invalid input format. All characters must be part of 'roygbv'."
	}
	
	$answer = 0
	$currentSpot = "r"
	foreach ($step in $inputData.ToCharArray()) {
		$answer += Get-Distance ([Waypoint]::$currentSpot) ([Waypoint]::$step)
		$currentSpot = $step
	}

	return $answer
}
