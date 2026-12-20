BeforeDiscovery {
	$demoSequences = @(
		"rgb"
		"rv"
		"ovyvo"
		"bvbg"
		"b"
		"*"
	)
	$demoAnswers = @(3,2,5,4,1,1)
	$demoLines = Get-Content -Path "$PSScriptRoot\..\Problem1 demo inputs.txt"
	$script:demoParams = foreach ($i in 0..5) {
		@{
			InputData = $demoLines[$i]
			Sequence = $demoSequences[$i]
			Answer = $demoAnswers[$i]
		}
	}
}

BeforeAll {
	. "$PSScriptRoot\Day4Problem1.ps1"
}

Describe "Get-InstructionSequence" {
	Context "Demo inputs" {
		It "Processes the example line '<InputData>'" -ForEach $script:demoParams {
			$result = Get-InstructionLength -Barcode $_.InputData -InformationVariable $sequence

			$result | Should -Be $_.Answer -Because "Intended to get '$($_.Sequence)' but got this '$($sequence.MessageData)'"
		}
	}
}

Describe "Day4Problem1" {
	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\Problem1 demo inputs.txt"

			$result = Day4Problem1 -InputPath $inputPath

			$result | Should -Be 16
		}
	}
}
