Enum Instruction {
	r
	o
	y
	g
	b
	v
}

function Get-InstructionLength {
	[CmdletBinding()]
	[OutputType([int])]
	param(
		[Parameter(Mandatory)]
		[string]$Barcode
	)

	if ($Barcode -match "^(.)+$") {
		Write-Information -MessageData $Matches[1] -Tags "Sequence"
		return 1
	}
}

function Day4Problem1 {
	[CmdletBinding()]
	param (
		[Parameter(Mandatory)]
		[string]$InputPath
	)
	
	$inputData = Get-Content -Path $InputPath -ErrorAction Stop

	$answer = 0

	foreach ($line in $inputData) {
		$instructions = Get-InstructionLength $line
		$answer += $instructions.Length
	}

	return $answer
}
