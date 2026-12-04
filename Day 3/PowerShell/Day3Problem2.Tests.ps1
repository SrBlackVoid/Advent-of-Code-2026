BeforeDiscovery {
	$demos = Get-ChildItem -Path "$PSScriptRoot\..\Demo Inputs (Problem 2)" -Filter "demo inputs*.txt" |
		ForEach-Object {
			@{
				Index = [Regex]::Matches($_.BaseName,"\((\d{1,3}-[A-Z]{1})\)").Groups[1].Value
				FilePath = $_.FullName
			}
		}
}

BeforeAll {
	. "$PSScriptRoot\Day3Problem2.ps1"
}

Describe "Get-IndexListForRow" {
	It "Returns an empty list for a row with no #'s" {
		$testInput = "...."

		$result = Get-IndexListForRow $testInput

		$result | Should -BeNullOrEmpty
	}

	It "Returns a single index and -1 for a row with 1 #" {
		$testInput = "..#.."

		$result = Get-IndexListForRow $testInput

		$result | Should -Be 2
	}

	It "Returns multiple indexes and ends with -1 for a row with more #'s" {
		$testInput = ".###."

		$result = Get-IndexListForRow $testInput

		$result | Should -Be @(1, 2, 3)
	}

	It "Works if the first # is at the very beginning" {
		$testInput = "#...."

		$result = Get-IndexListForRow $testInput

		$result | Should -Be 0
	}

	It "Works if the last # is at the very end" {
		$testInput = "....#"

		$result = Get-IndexListForRow $testInput

		$result | Should -Be 4
	}

	It "Given a start index, ignores entries before that index" {
		$testInput = ".#..#"
		$startIndex = 2

		$result = Get-IndexListForRow $testInput $startIndex

		$result | Should -Be 4
	}

	It "Given a start index, returns if # is on the startIndex" {
		$testInput = ".#..."
		$startIndex = 1

		$result = Get-IndexListForRow $testInput $startIndex

		$result | Should -Be 1
	}

	It "Given an EndIndex, ignores entries after the EndIndex" {
		$testInput = "...#."
		$endIndex = 2


		$result = Get-IndexListForRow $testInput -EndIndex $endIndex

		$result | Should -BeNullOrEmpty
	}

	It "Given an EndIndex, returns if # is on the EndIndex" {
		$testInput = "...#."
		$endIndex = 2


		$result = Get-IndexListForRow $testInput -EndIndex $endIndex

		$result | Should -BeNullOrEmpty
	}

	It "Throws if given empty input" {
		$testInput = ""

		{ Get-IndexListForRow $testInput } | Should -Throw
	}

}

Describe "Day3Problem2" {
	Context "Demo Input Testing" {
		It "Processes Demo Input <Index>" -ForEach $demos {
			$expected = [Regex]::Matches($_.Index,"^(\d{1,3})").Groups[1].Value
			
			$result = Day3Problem2 -InputPath $_.FilePath

			$result | Should -Be $expected
		}
	}

	It "Passes ScriptAnalyzer" {
		Invoke-ScriptAnalyzer -Path "$PSScriptRoot\Day3Problem2.ps1" | Should -BeNullOrEmpty
	}
}
