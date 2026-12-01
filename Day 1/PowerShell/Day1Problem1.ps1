function Day1Problem1 {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[string]$InputPath
	)

	$inputData = Get-Content -Path $InputPath -ErrorAction Stop

	$targetIDs = $inputData | Group-Object |
		Sort-Object Count -Descending |
		Select-Object -First 3

	$answer = 1
	foreach ($i in 0..2) {
		$answer *= [int]$targetIDs[$i].Name
	}

	$answer
}
