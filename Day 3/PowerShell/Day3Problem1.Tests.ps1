BeforeDiscovery {
	$demos = Get-ChildItem -Path "$PSScriptRoot\..\Demo Inputs (Problem 1)" -Filter "demo inputs*.txt" |
		ForEach-Object {
			@{
				Index = [Regex]::Matches($_.BaseName,"\((\d{1,2}-[A-Z]{1})\)").Groups[1].Value
				FilePath = $_.FullName
			}
		}
}

BeforeAll {
	. "$PSScriptRoot\Day3Problem1.ps1"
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

	It "Throws if given empty input" {
		$testInput = ""

		{ Get-IndexListForRow $testInput } | Should -Throw
	}
}

Describe "Day3Problem1" {
	Context "Demo Input Testing" {
		It "Processes Demo Input <Index>" -ForEach $demos {
			$expected = [Regex]::Matches($_.Index,"^(\d{1,2})").Groups[1].Value
			
			$result = Day3Problem1 -InputPath $_.FilePath

			$result | Should -Be $expected
		}
	}

	It "Passes ScriptAnalyzer" {
		Invoke-ScriptAnalyzer -Path "$PSScriptRoot\Day3Problem1.ps1" | Should -BeNullOrEmpty
	}
}
