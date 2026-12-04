"
I check that a process launched by Pharo Launcher gets the environment variables with non-ASCII characters, e.g. from a path with diacritics.
See https://github.com/pharo-project/pharo-launcher/issues/620
"
Class {
	#name : 'PhLProcessEnvironmentTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'tests' }
PhLProcessEnvironmentTest >> testNonAsciiVariableIsEncoded [
	"Check the bytes received by the process: é fits in a byte but must be UTF-8 encoded too"

	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	#( 'été' 'łçōî' ) do: [ :value |
		OSSUnixSubprocess new
			shellCommand: 'printf %s "${PHL_TEST_VARIABLE}" | od -An -v -tx1 | tr -d " \n"';
			environmentAt: 'PHL_TEST_VARIABLE' put: value;
			redirectStdout;
			runAndWaitOnExitDo: [ :command :outString |
				self assert: outString trimBoth equals: value utf8Encoded hex ] ]
]
