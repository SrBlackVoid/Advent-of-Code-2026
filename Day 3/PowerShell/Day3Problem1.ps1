function Get-IndexListForRow {
	[CmdletBinding()]
	[OutputType([System.Collections.Generic.List[int]])]
	param(
		[Parameter(Mandatory)]
		[ValidateNotNullOrEmpty()]
		[string]$Row
	)

	$result = [System.Collections.Generic.List[int]]::new()

	$startIndex = $Row.IndexOf("#")
	$null = $result.Add($startIndex)

	while ($startIndex -ne -1) {
		try {
			$startIndex = $Row.IndexOf("#",($startIndex + 1))
			$null = $result.Add($startIndex)
		} catch { break }
	}

	$null = $result.Remove(-1)

	Write-Output -InputObject $result -NoEnumerate
}

function Day3Problem1 {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory,ParameterSetName = "FileInput")]
		[string]$InputPath,

		[Parameter(Mandatory,ParameterSetName = "DirectInput")]
		[string]$InputData
	)

	[string[]]$inputData = if ($PSCmdlet.ParameterSetName -eq "FileInput") {
		Get-Content -Path $InputPath -ErrorAction Stop
	} else { $InputData }
	$totalRows = $inputData.Count

	$answer = 0

	for ($rowNum = 0; $rowNum -lt ($totalRows - 1); $rowNum++) { #No point checking last row, you can't build a new square from there
		Write-Verbose "Checking row $rowNum"
		$row = $inputData[$rowNum]

		Write-Verbose "Getting indexes for trees in row $rowNum"
		$indexList = Get-IndexListForRow $row
		Write-Debug "Index List for row $rowNum`: $indexList"

		if ($indexList) {
			<# 
			Overall idea is you only need the top two corner points to determine the bottom two to make a square,
			based on the length derived from those two points.
			#>
			$topRightChecklist = $indexList.GetRange(1, $indexList.Count - 1)
			Write-Debug "Check list for row $rowNum`: $topRightCheckList"

			while ($indexList.Count -gt 1) {
				$topLeft = $indexList[0]
				Write-Verbose "Checking for potential squares starting at [$($rowNum)][$($topLeft)]"
				foreach ($topRight in $topRightChecklist) {
					$length = $topRight - $topLeft
					Write-Debug "Side length from $topLeft to $topRight is $length"
					$bottomRowNum = $rowNum + $length

					if ($bottomRowNum -ge $totalRows) {
						Write-Debug "Square check exceeds bounds of entire input"
						break
					} else {
						Write-Debug "Checking for square completion at [$bottomRowNum][$topLeft] - [$bottomRowNum][$topRight]"
						if (
							$inputData[$bottomRowNum][$topLeft] -eq "#" -and
							$inputData[$bottomRowNum][$topRight] -eq "#"
						) {
							$answer++
						}
					}
				}

				$indexList.RemoveAt(0)
				$topRightChecklist.RemoveAt(0)
			}
		}
	}

	return $answer
}
