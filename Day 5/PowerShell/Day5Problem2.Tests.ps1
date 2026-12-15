BeforeDiscovery {
	$demoButtonExampleData = Get-Content -Path "$PSScriptRoot\..\demo button examples.txt"
	$demoButtonExamples = foreach ($example in $demoButtonExampleData) {
		$parse = $example -split ": "
		@{
			Sequence = [Regex]::Matches($parse[1],"(\[[^\]]+])").foreach({$_.Groups[0].Value})
			Result = [int]::Parse($parse[0])
		}
	}
}

BeforeAll {
. "$PSScriptRoot\Day5Problem2.ps1"
}

Describe "Microwave" {
	Context "Button Mapping" {
		Context "Type Matching" {
			It "Maps a basic digit button" {
				$result = [Microwave]::New("[3]")

				$result.ButtonMap[0].Type | Should -Be "Digit"
				$result.ButtonMap[0].Values | Should -Be 3
			}

			It "Maps a multiplication button" {
				$result = [Microwave]::New("[*3]")

				$result.ButtonMap[0].Type | Should -Be "Mult"
				$result.ButtonMap[0].Values | Should -Be 3
			}

			It "Maps a division button" {
				$result = [Microwave]::New("[/3]")

				$result.ButtonMap[0].Type | Should -Be "Div"
				$result.ButtonMap[0].Values | Should -Be 3
			}

			It "Maps a convert button" {
				$result = [Microwave]::New("[1->3]")

				$result.ButtonMap[0].Type | Should -Be "Convert"
				$result.ButtonMap[0].Values | Should -Be @(1,3)
			}

			It "Maps an oct button" {
				$result = [Microwave]::New("[oct]")

				$result.ButtonMap[0].Type | Should -Be "oct"
			}

			It "Maps a backspace button" {
				$result = [Microwave]::New("[bksp]")

				$result.ButtonMap[0].Type | Should -Be "Bksp"
			}
		}
	}

	Context "Button Functionality" {
		Context "Digit Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[3]")
			}

			It "Sets the result to the displayed digit if current value is 0" {
				$sequence = 0

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 3
			}

			It "Adds the digit to the end of the current value" {
				$sequence = @(0,0)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 33
			}
		}

		Context "Multiply Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[3] [*3]")
			}

			It "Multiplies the current value with the displayed value on the button" {
				$sequence = @(0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 9
			}

			It "Returns zero if current value is zero" {
				$sequence = 1

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 0
			}
		}

		Context "Divide Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[9] [/3]")
			}

			It "Divides the current value with the displayed value on the button" {
				$sequence = @(0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 3
			}

			It "Returns zero if current value is zero" {
				$sequence = 1

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 0
			}
			
			It "Always rounds down in imperfect division cases" {
				$testSetup = [Microwave]::New("[1] [/6]")
				$sequence = @(0,0,1)

				$result = $testSetup.PressButtons($sequence)

				$result | Should -Be 1
			}
		}

		Context "Convert Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[2] [2->9] [*2]")
			}

			It "Replaces the first displayed digit with the 2nd displayed digit within the current value" {
				$sequence = @(0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 9
			}

			It "Replaces multiple occurrences" {
				$sequence = @(0,0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 99
			}

			It "Does not replace non-matching digits in value" {
				$sequence = @(0,2,0,1)
				# 2 -> 4 -> 42 to test conversion

				$result = $microwave.PressButtons($sequence)
				
				$result | Should -Be 49
			}
		}

		Context "Oct Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[9] [oct]")
			}

			It "Returns the octal representation of the current value" {
				$sequence = @(0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 11
			}

			It "Works on multi-digit values" {
				$sequence = @(0,0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 143
			}

			It "Handles multiple oct button presses" {
				$sequence = @(0,1,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 13
			}
		}

		Context "Backspace Button" {
			BeforeAll {
				$microwave = [Microwave]::New("[9] [bksp]")
			}

			It "Removes the last digit from the current value" {
				$sequence = @(0,0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 9
			}

			It "Sets the value to zero if there's only one digit in the current value" {
				$sequence = @(0,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 0
			}

			It "Keeps the value at zero if it's already at zero" {
				$sequence = 1

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 0
			}

			It "Handles multiple backspace presses" {
				$sequence = @(0,0,0,0,1,1)

				$result = $microwave.PressButtons($sequence)

				$result | Should -Be 99
			}
		}

		It "Handles no buttons being pressed" -Skip { #TODO:
			$sequence = @()

			$result = $microwave.PressButtons($sequence)

			$result | Should -Be 0
		}
	}

	Context "Digit Limit" {
		BeforeAll {
			$microwave = [Microwave]::New("[*2]")
		}

		It "Doesn't change the value if the resulting value exceeds 4 digits" {
			$result = $microwave.PressButton(8192,0)

			$result | Should -Be 8192
		}

		It "Allows the value to change if the resulting value is at 4 digits" {
			$result = $microwave.PressButton(4096,0)

			$result | Should -Be 8192
		}

		It "Allows the value to change if the resulting value is less than 4 digits" {
			$result = $microwave.PressButton(32,0)

			$result | Should -Be 64
		}
	}

	Context "Demo Sequence Examples" {
		BeforeAll {
			$testSetup = Get-Content -Path "$PSScriptRoot\..\demo inputs.txt"
			$microwave = [Microwave]::new($testSetup)
		}

		It "Returns <Result> for <Sequence>" -ForEach $demoButtonExamples {
			$sequence = foreach ($entry in $_.Sequence) {
				($microwave.ButtonMap.GetEnumerator().Where({$_.Value.Display -eq $entry})).Key
			}

			$result = $microwave.PressButtons($sequence)

			$result | Should -Be $_.Result
		}
	}
}

Describe "Day5Problem2" {
	Context "Demo Input Testing" {
		It "Gets the correct answer with the demo inputs" {
			$inputPath = "$PSScriptRoot\..\demo inputs.txt"

			$result = Day5Problem2 -InputPath $inputPath

			$result | Should -Be 35332647
		}
	}

	Context "Script Analyzer" {
		It "Passes PSScriptAnalyzer" {
			$results = Invoke-ScriptAnalyzer -Path "$PSScriptRoot\Day5Problem2.ps1"
			
			$results | Should -BeNullOrEmpty
		}
	}
}
