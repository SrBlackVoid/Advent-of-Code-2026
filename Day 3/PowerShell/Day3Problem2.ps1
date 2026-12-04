function Get-IndexListForRow {
	[CmdletBinding()]
	[OutputType([System.Collections.Generic.List[int]])]
	param(
		[Parameter(Mandatory)]
		[ValidateNotNullOrEmpty()]
		[string]$Row,

		[int]$StartIndex = 0,

		[int]$EndIndex = $Row.Length - 1
	)

	$result = [System.Collections.Generic.List[int]]::new()

	if ($StartIndex -ge $Row.Length) {
		Write-Warning "StartIndex falls past bounds of row input. Returning empty result."
		return $result
	}


	$startIndex = $Row.IndexOf("#",$StartIndex)
	$null = $result.Add($startIndex)

	while ($startIndex -ne -1) {
		try {
			$startIndex = $Row.IndexOf("#",($startIndex + 1))
			$null = $result.Add($startIndex)
		} catch { break }
	}

	$null = $result.Remove(-1)
	if ($EndIndex) {
		$null = $result.RemoveAll({ param($i) $i -gt $EndIndex })
	}

	Write-Output -InputObject $result -NoEnumerate
}

#Avg. runtime: 50 sec
function Day3Problem2 {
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
	$rowLength = $inputData[0].Length

	$answer = 0

	for ($rowNum = 0; $rowNum -lt ($totalRows - 1); $rowNum++) { #No point checking last row, you can't build a new square from there
		Write-Verbose "Checking row $rowNum"
		$row = $inputData[$rowNum]

		Write-Verbose "Getting indexes for trees in row $rowNum"
		$indexList = Get-IndexListForRow $row
		# Write-Debug "Index List for row $rowNum`: $indexList"

		if (!$indexList) {
			continue
		}

		if ($indexList.Count -gt 1) {
			$topRightChecklist = $indexList.GetRange(1, $indexList.Count - 1)
			# Write-Debug "Check list for row $rowNum`: $topRightCheckList"
		}

		for ($i = 0; $i -lt $indexList.Count; $i++) {
			$topLeft = $indexList[$i]
			Write-Verbose "Checking for potential squares starting at [$($rowNum)][$($topLeft)]"

			#region StraightSquareCheck
			if ($topRightChecklist.Count -ge 1) {
				foreach ($topRight in $topRightChecklist) {
					Write-Verbose "Setting second corner at [$($rowNum)][$($topRight)]"
					$length = $topRight - $topLeft
					# Write-Debug "Side length from $topLeft to $topRight is $length"
					$bottomRowNum = $rowNum + $length

					if ($bottomRowNum -ge $totalRows) {
						Write-Debug "Square check exceeds bounds of entire input"
					} else {
						Write-Debug "Checking for square completion at [$bottomRowNum][$topLeft] - [$bottomRowNum][$topRight]"
						if (
							$inputData[$bottomRowNum][$topLeft] -eq "#" -and
							$inputData[$bottomRowNum][$topRight] -eq "#"
						) {
							Write-Debug "Square found!"
							$answer++
						}
					}
				}

				$topRightChecklist.RemoveAt(0)
			}
			#endregion StraightSquareCheck

			#region RotatedSquareCheck
			if (
				($rowNum + 2) -lt $totalRows -and
				$topLeft -ne 0 -and
				$topLeft -ne ($rowLength - 1)
			) { #Need at least 3 rows for rotated square, and can't start on first or last index
				Write-Verbose "Checking for potential rotated squares"
				$maxRotationHeight = [Math]::Min($topLeft,$totalRows - $rowNum - 1) #Naturally handles out-of-bounds check on bottom
				Write-Debug "Max rotation height: $maxRotationHeight"

				for ($j = 1; $j -le $maxRotationHeight; $j++) {
					$rotateRowCheckNum = $rowNum + $j
					Write-Verbose "Getting index list for row $rotateRowCheckNum"

					$rotationHeight = $rotateRowCheckNum - $rowNum
					Write-Debug "Rotation height: $rotationHeight"

					$maxRotationWidth = $totalRows - $rotateRowCheckNum - 1
					Write-Debug "Max rotation width: $maxRotationWidth"

					$rotateIndexListParams = @{
						Row = $inputData[$rotateRowCheckNum]
						StartIndex = $topLeft + 1
						EndIndex = $topLeft + $maxRotationWidth
					}
					$rotateRowIndexList = Get-IndexListForRow @rotateIndexListParams
					Write-Debug "Index List for row $rotateRowCheckNum`: $rotateRowIndexList"

					if ($rotateRowIndexList) {

						foreach ($topRight in $rotateRowIndexList) {
							Write-Verbose "Checking using [$rotateRowCheckNum][$topRight] as 2nd corner point"
							$rotationWidth = $topRight - $topLeft
							Write-Debug "Rotation width: $rotationWidth"

							$bottomRightCoord = @( #spinning from top-right corner
								($rotateRowCheckNum + $rotationWidth) #Row
								($topRight - $rotationHeight) #Col
							)
							$bottomLeftCoord = @( #Spinning from top-left corner
								($rowNum + $rotationWidth) #Row
								($topLeft - $rotationHeight) #Col
							)
							Write-Debug ("Attempting finished rotated square at [{0}][{1}] - [{2}][{3}]" -f @(
								$bottomRightCoord[0]
								$bottomRightCoord[1]
								$bottomLeftCoord[0]
								$bottomLeftCoord[1]
							))

							if (
								$inputData[$bottomRightCoord[0]][$bottomRightCoord[1]] -eq "#" -and
								$inputData[$bottomLeftCoord[0]][$bottomLeftCoord[1]] -eq "#"
							) {
								Write-Debug "Found rotated square!"
								$answer++
							}
						}
					}
				}
			}
			#endregion RotatedSquareCheck
		}
	}

	return $answer
}
