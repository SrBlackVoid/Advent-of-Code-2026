function Get-InstructionLength {
	[CmdletBinding()]
	[OutputType([int])]
	param(
		[Parameter(Mandatory)]
		[string]$Barcode
	)

	#Using modulo-prefix testing
	for ([int]$length = 1; $length -le $Barcode.Length; $length++) {
		Write-Verbose "Testing sequences of length $length"
		[char[]]$sequence = [char[]]::new($length)
		[bool]$isMatch = $true

		for ([int]$position = 0; $position -lt $Barcode.Length; $position++) {
			$char = $Barcode[$position]
			if ($char -eq '?') {
				continue
			}

			$index = $position % $length
			if ($sequence[$index] -eq [char]0) { #Initialize sequence
				$sequence[$index] = $char
				Write-Debug "Current sequence testing: $sequence"
			} elseif ($sequence[$index] -cne $char) {
				Write-Debug "Sequence $sequence failed at position $position"
				$isMatch = $false
				break
			}
		}

		if ($isMatch) {
			$finalSequence = -join ($sequence | ForEach-Object {
				if ($_ -eq [char]0) { '?' } else { $_ }
			})
			Write-Information -MessageData $finalSequence
			Write-Debug "Target instruction sequence: $finalSequence"
			return $length
		}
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
		$instructionLength = Get-InstructionLength $line
		$answer += $instructionLength
	}

	return $answer
}
