using namespace System.Collections.Generic

function Day6Problem1 {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory)]
		[string]$InputPath
	)

	$inputData = Get-Content -Path $InputPath -ErrorAction Stop

	$gridMap = [Dictionary[int,HashSet[int]]]::new()
	$possibleCorners = [HashSet[int]]::new()

	Write-Verbose "Generating adjacency points map"
	foreach ($line in $inputData) {
		$coordinates = $line -split "[-,]" | ForEach-Object { [int]$_ }
		$mainCoordinate = $coordinates[0]
		$adjacentCoordinates = $coordinates[1..($coordinates.Length - 1)]

		if (-NOT $gridMap.ContainsKey($mainCoordinate)) {
			$gridMap[$mainCoordinate] = [HashSet[int]]::new()
		}
		foreach ($adjCoordinate in $adjacentCoordinates) {
			if (-NOT $gridMap.ContainsKey($adjCoordinate)) {
				$gridMap[$adjCoordinate] = [HashSet[int]]::new()
			}
			$null = $gridMap[$mainCoordinate].Add($adjCoordinate)
			$null = $gridMap[$adjCoordinate].Add($mainCoordinate)

			#Only corners have 2 adjacent coordinates
			if ($gridMap[$adjCoordinate].Count -eq 2) {
				$null = $possibleCorners.Add($adjCoordinate)
			} elseif ($possibleCorners.Contains($adjCoordinate)){
				$null = $possibleCorners.Remove($adjCoordinate)
			}
		}

		if ($gridMap[$mainCoordinate].Count -eq 2) {
			$null = $possibleCorners.Add($mainCoordinate)
		} elseif ($possibleCorners.Contains($mainCoordinate)){
			$null = $possibleCorners.Remove($mainCoordinate)
		}
	}

	# Starting from one of the corners, trace a side until we hit another corner.
	# The resulting length is our side length; our target is the halfway point of that
	$originalCorner = $possibleCorners | Select-Object -First 1
	$currentPoint = $originalCorner
	$pointsOnSide = [List[int]]@($currentPoint)
	do {
		$currentPoint = $gridMap[$currentPoint].Where({
			$gridMap[$_].Count -le 3 -and
			-not $pointsOnSide.Contains($_)
		}) | Select-Object -First 1
		$pointsOnSide.Add($currentPoint)
	} while ($gridMap[$currentPoint].Count -ne 2)
	$midCount = [Math]::Floor($pointsOnSide.Count / 2) + 1

	$currentMidPoint = $pointsOnSide[$midCount - 1]
	$currentSideMidPoints = @($pointsOnSide[$midCount-2],$pointsOnSide[$midCount])
	$previousMidPoints = $currentSideMidPoints + $currentMidPoint

	# Now that we have our midcount, we start traversing up rows
	# We really just need the 3 middle points for each row to do it accurately
	for ($rowCount = 1; $rowCount -lt $midCount; $rowCount++) {
		$newMidPoint = $gridMap[$currentMidPoint].Where({
			$previousMidPoints -notcontains $_ -and
			$currentSideMidPoints -notcontains $_
		}) | Select-Object -First 1
		$neighbors = [HashSet[int]]::new()
		foreach ($point in $currentSideMidPoints) {
			$neighbors.UnionWith($gridMap[$point])
		}
		$newSideMidPoints = $neighbors.Where({
			$previousMidPoints -notcontains $_ -and
			$gridMap[$newMidPoint].Contains($_)
		})

		$previousMidPoints = $currentSideMidPoints + $currentMidPoint
		$currentMidPoint = $newMidPoint
		$currentSideMidPoints = $newSideMidPoints
	}

	return $currentMidPoint
}
