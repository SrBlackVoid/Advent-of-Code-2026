function Day1Problem2 {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[string]$InputPath
	)

	$inputData = Get-Content -Path $InputPath -ErrorAction Stop

	$targetIDs = $inputData | Group-Object |
		Sort-Object Count |
		Select-Object -First 3

	$answer = 1
	foreach ($i in 0..2) {
		$answer *= [int]$targetIDs[$i].Name
	}

	$answer
}
