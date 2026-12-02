Enum Waypoint {
	r
	o
	y
	g
	b
	v
}

function Get-TargetWaypointType {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[ValidateNotNullOrEmpty()]
		[Waypoint[]]$ProgramKeyList,

		[Parameter(Mandatory)]
		[ValidateNotNullOrEmpty()]
		[Waypoint]$CurrentSpot
	)

	if ($ProgramKeyList -contains $CurrentSpot) {
		return $CurrentSpot
	}
	if ($ProgramKeyList.Count -eq 1) {
		return $ProgramKeyList[0]
	}

	$keyValues = foreach ($key in $ProgramKeyList) {
		[int]$key
	}

	$valuesToCompare = $keyValues.Where({
		$_ -lt [int]$CurrentSpot
	})
	if (!$valuesToCompare) {
		$valuesToCompare = $keyValues
	}

	return [Waypoint](($valuesToCompare | Measure-Object -Maximum).Maximum)
}

function Get-ProgramMap {
	[CmdletBinding()]
	[OutputType([Hashtable])]
	param(
		[Parameter(Mandatory)]
		[string]$Program
	)

	$map = @{}

	foreach ($char in $Program.ToCharArray()) {
		$key = [Waypoint]::([string]$char)
		$map[$key] = 1 + $map[$key] ?? 0
	}

	$map
}

function Get-Distance {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[Waypoint]$CurrentSpot,

		[Parameter(Mandatory)]
		[Waypoint]$Target,

		[Parameter(Mandatory)]
		[int]$Count
	)

	$currentValue = [int]$CurrentSpot
	$targetValue = [int]$Target

	$initialMove = if ($targetValue -gt $currentValue) {
		$targetValue - $currentValue
	} else {
		$targetValue + 6 - $currentValue
	}

	return ($initialMove + ($Count - 1) * 6)
}

function Day2Problem2 {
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
	$currentSpot = [Waypoint]::r
	$programMap = Get-ProgramMap $inputData

	while ($programMap.Keys.Count -gt 0) {
		$target = Get-TargetWaypointType $programMap.Keys $currentSpot
		$distanceParams = @{
			CurrentSpot = $currentSpot
			Target = $target
			Count = $programMap[$target]
		}
		$answer += Get-Distance @distanceParams

		$currentSpot = $target
		$programMap.Remove($target)
	}

	return $answer
}
