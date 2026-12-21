BeforeAll {
	. "$PSScriptRoot\Day6Problem1.ps1"
}

Describe "Day6Problem1" {
	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\Problem1 demo inputs.txt"

			$result = Day6Problem1 -InputPath $inputPath

			$result | Should -Be 6
		}
	}
}
