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
			Write-Debug "Current value: $result"
			$targetButton = $this.ButtonMap[$button]
			Write-Debug "Pressing button [$($targetButton.Display)]"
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
		}

		return $result
	}
}

function Day5Problem1 {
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
	$microwave = [Microwave]::new($inputData)

	#TODO:
	<#
		Traverse every possible button sequence (up to 3 in length)
		Calculate the result of each one
		Check hashset - if doesn't contain value yet:
			* Add to hashet
			* Add to answer
		Probably utilize DFS and some way of caching the result at each parent node to avoid having to repeat calculations
	#>
}
