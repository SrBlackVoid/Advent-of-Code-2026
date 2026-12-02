BeforeAll {
	. "$PSScriptRoot\Day2Problem2.ps1"
}

Describe "Get-ProgramMap" {
	It "Maps all characters that appear once" {
		$testInput = "roy"

		$result = Get-ProgramMap $testInput

		$result[[Waypoint]::r] | Should -Be 1
		$result[[Waypoint]::o] | Should -Be 1
		$result[[Waypoint]::y] | Should -Be 1
	}

	It "Maps characters that are repeated" {
		$testInput = "rrooyy"

		$result = Get-ProgramMap $testInput

		$result[[Waypoint]::r] | Should -Be 2
		$result[[Waypoint]::o] | Should -Be 2
		$result[[Waypoint]::y] | Should -Be 2
	}

	It "Does not map characters that aren't in the input" {
		$testInput = "roy"

		$result = Get-ProgramMap $testInput

		$result.ContainsKey([Waypoint]::g) | Should -Be $false
	}
}

Describe "Get-TargetWaypointType" {
	It "Returns the current spot type if the program contains that key" {
		$ProgramKeyList = @([Waypoint]::r,[Waypoint]::o,[Waypoint]::y)
		$currentSpot = [Waypoint]::r

		$result = Get-TargetWaypointType $ProgramKeyList $currentSpot

		$result | Should -Be $currentSpot
	}

	It "Else, returns the next available type going reverse in Enum order (no wrap-around)" {
		$ProgramKeyList = @([Waypoint]::o,[Waypoint]::r,[Waypoint]::b)
		$currentSpot = [Waypoint]::y

		$result = Get-TargetWaypointType $ProgramKeyList $currentSpot

		$result | Should -Be ([Waypoint]::o)
	}

	It "Returns the next available type going reverse in Enum order (with wrap-around)" {
		$ProgramKeyList = @([Waypoint]::o,[Waypoint]::b,[Waypoint]::v)
		$currentSpot = [Waypoint]::r

		$result = Get-TargetWaypointType $ProgramKeyList $currentSpot

		$result | Should -Be ([Waypoint]::v)
	}

	It "Returns the remaining key when there's only one left" {
		$ProgramKeyList = @([Waypoint]::r)
		$currentSpot = [Waypoint]::y

		$result = Get-TargetWaypointType $ProgramKeyList $currentSpot

		$result | Should -Be ([Waypoint]::r)
	}
}

Describe "Get-Distance" {
	Context "Current -> Target (no wrap-around the enum series)" {
		BeforeAll {
			$currentSpot = [Waypoint]::r
			$target = [Waypoint]::y
		}

		It "Calculates initial distance" {
			$result = Get-Distance $currentSpot $target 1

			$result | Should -Be 2
		}

		It "Calculates initial distance + 1 repeat wrap-around" {
			$result = Get-Distance $currentSpot $target 2

			$result | Should -Be 8
		}

		It "Calculates initial distance + repeat wrap-arounds" {
			$result = Get-Distance $currentSpot $target 4

			$result | Should -Be 20
		}
	}

	Context "Current -> Target (requires wrap-around enum series)" {
		BeforeAll {
			$currentSpot = [Waypoint]::g
			$target = [Waypoint]::o
		}

		It "Calculates initial distance" {
			$result = Get-Distance $currentSpot $target 1

			$result | Should -Be 4
		}

		It "Calculates initial distance + 1 repeat wrap-around" {
			$result = Get-Distance $currentSpot $target 2

			$result | Should -Be 10
		}

		It "Calculates initial distance + repeat wrap-arounds" {
			$result = Get-Distance $currentSpot $target 4

			$result | Should -Be 22
		}
	}

	Context "Current == Target" {
		BeforeAll {
			$currentSpot = [Waypoint]::b
			$target = [Waypoint]::b
		}

		It "Calculates initial distance" {
			$result = Get-Distance $currentSpot $target 1

			$result | Should -Be 6
		}

		It "Calculates initial distance + 1 repeat wrap-around" {
			$result = Get-Distance $currentSpot $target 2

			$result | Should -Be 12
		}

		It "Calculates initial distance + repeat wrap-arounds" {
			$result = Get-Distance $currentSpot $target 4

			$result | Should -Be 24
		}
	}
}

Describe "Day2Problem2" {
	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\demo inputs (Problem2).txt"

			$result = Get-Content -Path $inputPath | ForEach-Object {
				Day2Problem2 -InputData $_
			}

			$result[0] | Should -Be 32
			$result[1] | Should -Be 33
			$result[2] | Should -Be 55
			$result[3] | Should -Be 103
		}
	}

	It "Passes ScriptAnalyzer" {
		Invoke-ScriptAnalyzer -Path "$PSScriptRoot\Day2Problem2.ps1" | Should -BeNullOrEmpty
	}
}
