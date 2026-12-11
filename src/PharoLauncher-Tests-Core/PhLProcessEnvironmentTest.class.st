"
I check that a process launched by Pharo Launcher gets non-ASCII text UTF-8 encoded, in its environment variables and its arguments, e.g. from a path with diacritics.
See https://github.com/pharo-project/pharo-launcher/issues/620
"
Class {
	#name : 'PhLProcessEnvironmentTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'private' }
PhLProcessEnvironmentTest >> bytesPrintedBy: aCommand [
	"The bytes the shell command prints, in hexadecimal"

	^ (aCommand runIn: PhLSpawner current) stdoutString trimBoth
]

{ #category : 'private' }
PhLProcessEnvironmentTest >> printBytesOf: aShellExpression [

	^ 'printf %s "' , aShellExpression , '" | od -An -v -tx1 | tr -d " \n"'
]

{ #category : 'tests' }
PhLProcessEnvironmentTest >> testNonAsciiArgumentIsEncoded [
	"Check the bytes received by the process: é fits in a byte but must be UTF-8 encoded too"

	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	#( 'Yann-Gaël Bérès' 'łçōî' ) do: [ :value |
		| command |
		command := SPXCommand program: '/bin/sh' arguments: {
				           '-c'.
				           self printBytesOf: '$1'.
				           'sh'.
				           value }.
		self assert: (self bytesPrintedBy: command) equals: value utf8Encoded hex ]
]

{ #category : 'tests' }
PhLProcessEnvironmentTest >> testNonAsciiVariableIsEncoded [
	"Check the bytes received by the process: é fits in a byte but must be UTF-8 encoded too"

	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	#( 'été' 'łçōî' ) do: [ :value |
		| command |
		command := SPXCommand program: '/bin/sh' arguments: {
				           '-c'.
				           self printBytesOf: '${PHL_TEST_VARIABLE}' }.
		command environmentAt: 'PHL_TEST_VARIABLE' put: value.
		self assert: (self bytesPrintedBy: command) equals: value utf8Encoded hex ]
]
