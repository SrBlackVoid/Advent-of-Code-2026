class Microwave {
	[Hashtable]$ButtonMap = @{}

	static [Hashtable]$ButtonTypePatterns = @{
		Digit = "^(\d)$"
		Mult = "^\*(\d)$"
		Div = "^\/(\d)$"
		Convert = "^(\d)->(\d)$"
		Oct = "^oct$"
		Bksp = "^bksp$"
	}

	Microwave ([string]$Buttons) {
		$buttonValues = [Regex]::Matches($Buttons,"\[([^\]]+)\]").foreach({$_.Groups[1].Value})

		foreach ($i in 0..($buttonValues.Count - 1)) {
			foreach ($check in [Microwave]::ButtonTypePatterns.GetEnumerator()) {
				if ($buttonValues[$i] -match $check.Value) {
					$this.ButtonMap[$i] = @{
						Type = $check.Key
						Display = "[$($buttonValues[$i])]"
					}
					if ($check.Key -in @("Digit","Mult","Div")) {
						$this.ButtonMap[$i].Values = [int]::Parse($Matches[1])
					} elseif ($check.Key -eq "Convert") {
						$this.ButtonMap[$i].Values = [int]::Parse($Matches[1]),[int]::Parse($Matches[2])
					}
				}
			}
		}
	}

	[int] PressButtons ([int[]]$Sequence) {
		[int]$result = 0

		foreach ($button in $Sequence) {
			$result = $this.PressButton($result,$button)
		}

		return $result
	}

	# Helps better recall results derived from pressing a certain button with a certain value already present
	[Hashtable]$FunctionMemory = @{}

	static [int] $ValueLimit = 10000

	[string] GetMemoryKey ([int]$CurrentValue, [int]$Button) {
		return "$CurrentValue $($this.ButtonMap[$button].Display)"
	}

	[int] PressButton ([int]$CurrentValue, [int]$Button) {
			$result = $CurrentValue
			Write-Debug "Current value: $CurrentValue"
			$targetButton = $this.ButtonMap[$button]
			Write-Debug "Pressing button $($targetButton.Display)"
			$memoryCheckKey = $this.GetMemoryKey($CurrentValue,$Button)
			if ($this.FunctionMemory[$memoryCheckKey]) {
				$result = $this.FunctionMemory[$memoryCheckKey]
			} else {
				$result = switch ($targetButton.Type) {
					"Digit" {
						if ($result -eq 0) {
							$targetButton.Values[0]
						} else {
							[int]("$result$($targetButton.Values)")
						}
					}
					"Mult" {
						$result * $targetButton.Values[0]
					}
					"Div" {
						if ($result -eq 0) {
							0
						} else {
							[int][Math]::Floor($result / $targetButton.Values[0])
						}
					}
					"Convert" {
						[int]([string]$result -replace $targetButton.Values[0],$targetButton.Values[1])
					}
					"Oct" {
						[int]([Convert]::ToString($result,8))
					}
					"Bksp" {
						if ($result -lt 10) {
							0
						} else {
							$stringVer = [Convert]::ToString($result)
							[int]($stringVer.Substring(0,$stringVer.Length - 1))
						}
					}
				}
				if ($result -ge [Microwave]::ValueLimit) {
					$result = $CurrentValue
				}
				$this.FunctionMemory[$memoryCheckKey] = $result
			}

		return $result
	}

}

# Pretty slow. Runtime ~ 5 minutes
function Day5Problem2 {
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

	$resultList = [System.Collections.Generic.HashSet[int]]::new()
	$script:answer = 0
	$microwave = [Microwave]::new($inputData)
	$numOfButtons = $microwave.ButtonMap.Count

	#NOTE: Remove the 3-sequence limit, but add conditional stop when pressing a button doesn't change the value at all

	$sequenceChecks = { #Implementing DFS
		param([int]$CurrentValue = 0)

		foreach ($button in 0..($numOfButtons - 1)) {
			# Don't like this completely bc it forces two checks of the memory hashtable every time
			# Once here, and once during PressButton method
			if ($microwave.FunctionMemory.ContainsKey($microwave.GetMemoryKey($CurrentValue,$button))) {
				Write-Debug "Already ran this combo, moving to next button in sequence"
				continue
			}

			$buttonPressResult = $microwave.PressButton($CurrentValue,$button)
			if (
				$buttonPressResult -eq $CurrentValue -or
				$resultList.Contains($buttonPressResult)
			) {
				Write-Debug "Either no change in value or already hit this value, continuing with next button in sequence"
				continue
			} else {
				$script:answer += $buttonPressResult
				$null = $resultList.Add($buttonPressResult)
				& $sequenceChecks $buttonPressResult
			}
		}
	}

	& $sequenceChecks

	return $script:answer
}
