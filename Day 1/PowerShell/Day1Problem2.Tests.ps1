Describe "Day1Problem2" {
	BeforeAll {
		. "$PSScriptRoot\Day1Problem2.ps1"
	}

	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\demo inputs.txt"

			$result = Day1Problem2 -InputPath $inputPath

			$result | Should -Be 193050
		}
	}
}
