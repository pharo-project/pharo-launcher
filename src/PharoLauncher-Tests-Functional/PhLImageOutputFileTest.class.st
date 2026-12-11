"
I check where a detached image writes: to the output file of its folder, standard output and error together, replaced at each launch.
"
Class {
	#name : 'PhLImageOutputFileTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'image'
	],
	#category : 'PharoLauncher-Tests-Functional',
	#package : 'PharoLauncher-Tests-Functional'
}

{ #category : 'running' }
PhLImageOutputFileTest >> launchDetachedRunning: aShellCommand [

	| configuration |
	configuration := PhLTestLaunchConfiguration withImage: image.
	configuration launchCommand: (SPXCommand program: '/bin/sh' arguments: { '-c'. aShellCommand }).
	(image basicLaunchWithConfiguration: configuration detached: true) waitForExitFor: 5 seconds
]

{ #category : 'running' }
PhLImageOutputFileTest >> setUp [

	super setUp.
	directory := (FileLocator temp / ('PhLImageOutputFileTest-' , UUID new asString)) asFileReference ensureCreateDirectory.
	(directory / 'Foo.image') ensureCreateFile.
	image := PhLImage location: directory / 'Foo.image'
]

{ #category : 'running' }
PhLImageOutputFileTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhLImageOutputFileTest >> testOutputFileIsReplacedAtEachLaunch [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	self launchDetachedRunning: 'echo first'.

	self launchDetachedRunning: 'echo second'.

	self assert: image outputFile contents lines asArray equals: #( 'second' )
]

{ #category : 'tests' }
PhLImageOutputFileTest >> testOutputFileIsTheImageFolder [

	self assert: image outputFile equals: directory / 'pharo-launcher-output.log'
]

{ #category : 'tests' }
PhLImageOutputFileTest >> testStandardOutputAndErrorGoToTheOutputFile [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self launchDetachedRunning: 'echo out; echo err >&2'.

	self assert: image outputFile contents lines asArray equals: #( 'out' 'err' )
]
