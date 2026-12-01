Describe "Day1Problem1" {
	BeforeAll {
		. "$PSScriptRoot\Day1Problem1.ps1"
	}

	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\demo inputs.txt"

			$result = Day1Problem1 -InputPath $inputPath

			$result | Should -Be 186276
		}
	}
}
