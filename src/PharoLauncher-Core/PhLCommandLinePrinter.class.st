"
I write a Subprocess command as a command line to paste in a terminal of the platform I am made for: a POSIX shell on Linux and macOS, cmd.exe on Windows.
The working directory comes first, then the environment variables the command leaves out and those it sets, then the program and its arguments, quoted when they need it.

	(PhLCommandLinePrinter forPlatform: OSPlatform current) print: aCommand
"
Class {
	#name : 'PhLCommandLinePrinter',
	#superclass : 'Object',
	#instVars : [
		'isWindows'
	],
	#category : 'PharoLauncher-Core-Processes',
	#package : 'PharoLauncher-Core',
	#tag : 'Processes'
}

{ #category : 'instance creation' }
PhLCommandLinePrinter class >> forPlatform: anOSPlatform [

	^ self new setWindows: anOSPlatform isWindows
]

{ #category : 'accessing' }
PhLCommandLinePrinter >> unsetArgumentsOf: aCommand [
	"The arguments of env that leave out the variables aCommand removes: env -u NAME -u OTHER"

	| names |
	names := self removedVariablesOf: aCommand.
	names ifEmpty: [ ^ #(  ) ].
	^ { 'env' } , (names flatCollect: [ :each | { '-u'. each } ])
]

{ #category : 'accessing' }
PhLCommandLinePrinter >> environmentAssignmentsOf: aCommand [
	"The variables aCommand sets, 'NAME=value' sorted by name. An empty image environment leaves only them."

	^ ((aCommand environmentFrom: Dictionary new) ifNil: [ #(  ) ]) asSortedCollection asArray
]

{ #category : 'printing' }
PhLCommandLinePrinter >> print: aCommand [

	^ String streamContents: [ :stream |
		  aCommand workingDirectory ifNotNil: [ :directory |
			  stream
				  nextPutAll: (isWindows ifTrue: [ 'cd /d ' ] ifFalse: [ 'cd ' ]);
				  nextPutAll: (self quote: directory);
				  nextPutAll: ' && ' ].
		  self printRemovedVariablesOf: aCommand on: stream.
		  (self environmentAssignmentsOf: aCommand) do: [ :assignment |
			  self printAssignment: assignment on: stream ].
		  stream nextPutAll: (self quoteAll: aCommand argumentVector) ]
]

{ #category : 'printing' }
PhLCommandLinePrinter >> printAssignment: aString on: aStream [
	"aString is 'NAME=value'. cmd.exe keeps in the value the spaces before &&, unless the assignment is quoted."

	isWindows
		ifTrue: [
			aStream
				nextPutAll: 'set "';
				nextPutAll: aString;
				nextPutAll: '" && ' ]
		ifFalse: [
			aStream
				nextPutAll: (aString copyUpTo: $=);
				nextPut: $=;
				nextPutAll: (self quote: (aString copyAfter: $=));
				space ]
]

{ #category : 'printing' }
PhLCommandLinePrinter >> printRemovedVariablesOf: aCommand on: aStream [
	"With env -u in a POSIX shell. cmd.exe removes a variable set to nothing."

	| names |
	names := self removedVariablesOf: aCommand.
	names ifEmpty: [ ^ self ].
	isWindows ifTrue: [
		^ names do: [ :each |
			  aStream
				  nextPutAll: 'set "';
				  nextPutAll: each;
				  nextPutAll: '=" && ' ] ].
	aStream nextPutAll: (self quoteAll: (self unsetArgumentsOf: aCommand)).
	aStream space
]

{ #category : 'quoting' }
PhLCommandLinePrinter >> quote: aString [
	"aString as one word of the command line: unchanged when it is safe as it is"

	^ isWindows
		  ifTrue: [ self quoteForWindows: aString ]
		  ifFalse: [ self quoteForPosixShell: aString ]
]

{ #category : 'quoting' }
PhLCommandLinePrinter >> quoteAll: someStrings [

	^ Character space join: (someStrings collect: [ :each | self quote: each ])
]

{ #category : 'quoting' }
PhLCommandLinePrinter >> quoteForPosixShell: aString [
	"Single quotes keep every character as it is; a single quote itself closes them, is escaped, and opens them again"

	(aString notEmpty and: [ aString allSatisfy: [ :each | each isAlphaNumeric or: [ '_-./:=,+@%' includes: each ] ] ])
		ifTrue: [ ^ aString ].
	^ '''' , (aString copyReplaceAll: '''' with: '''\''''') , ''''
]

{ #category : 'quoting' }
PhLCommandLinePrinter >> quoteForWindows: aString [
	"Double quotes, with the double quotes inside escaped as the C runtime of the program expects them"

	(aString notEmpty and: [ aString noneSatisfy: [ :each | each isSeparator or: [ '"&|<>^()%!' includes: each ] ] ])
		ifTrue: [ ^ aString ].
	^ '"' , (aString copyReplaceAll: '"' with: '\"') , '"'
]

{ #category : 'accessing' }
PhLCommandLinePrinter >> removedVariablesOf: aCommand [
	"The variables of the environment aCommand leaves out, sorted by name"

	^ aCommand removedEnvironmentVariables asSortedCollection asArray
]

{ #category : 'initialization' }
PhLCommandLinePrinter >> setWindows: aBoolean [

	isWindows := aBoolean
]
