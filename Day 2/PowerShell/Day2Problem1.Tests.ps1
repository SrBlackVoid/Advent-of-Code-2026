BeforeAll {
	. "$PSScriptRoot\Day2Problem1.ps1"
}

Describe "Get-Distance" {
	It "Returns the correct value when moving to next spot without wrapping around the series" {
		$currentSpot = "r"
		$target = "y"

		$result = Get-Distance $currentSpot $target

		$result | Should -Be 2
	}

	It "Returns the correct value when moving to next spot which wraps around the series" {
		$currentSpot = "g"
		$target = "o"

		$result = Get-Distance $currentSpot $target

		$result | Should -Be 4
	}

	It "Returns the correct value when target is identical to the current spot (full wrap-around)" {
		$currentSpot = "b"
		$target = "b"

		$result = Get-Distance $currentSpot $target

		$result | Should -Be 6
	}
}

Describe "Day2Problem1" {
	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\demo inputs.txt"

			$result = Get-Content -Path $inputPath | ForEach-Object {
				Day2Problem1 -InputData $_
			}

			$result[0] | Should -Be 11
			$result[1] | Should -Be 30
			$result[2] | Should -Be 35
		}
	}
}
