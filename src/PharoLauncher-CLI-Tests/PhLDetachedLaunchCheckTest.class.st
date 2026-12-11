"
I check what a detached launch of the command line tells: an image that stops with an error before the check delay.
"
Class {
	#name : 'PhLDetachedLaunchCheckTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'image',
		'child'
	],
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'running' }
PhLDetachedLaunchCheckTest >> earlyExitOfImageRunning: aShellCommand [

	child := (SPXCommand program: '/bin/sh' arguments: { '-c'. aShellCommand })
		         stdin: SPXStreamWiring null;
		         stdoutTo: image outputFile;
		         mergeStderr;
		         spawnIn: PhLSpawner current.
	^ PhLImageCliCommand new earlyExitOf: child image: image
]

{ #category : 'running' }
PhLDetachedLaunchCheckTest >> setUp [

	super setUp.
	directory := (FileLocator temp / ('PhLDetachedLaunchCheckTest-' , UUID new asString)) asFileReference ensureCreateDirectory.
	(directory / 'Foo.image') ensureCreateFile.
	image := PhLImage location: directory / 'Foo.image'
]

{ #category : 'running' }
PhLDetachedLaunchCheckTest >> tearDown [

	(child isNotNil and: [ child isRunning ]) ifTrue: [ child kill ].
	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStillRunningIsNotTold [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self assert: (self earlyExitOfImageRunning: 'sleep 10') isNil
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStoppingWithAnErrorIsTold [

	| error |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	error := self earlyExitOfImageRunning: 'echo "cannot open the image"; exit 3'.

	self assert: error exitStatus exitCode equals: 3.
	self assert: (error longDescription includesSubstring: 'cannot open the image')
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStoppingWithoutErrorIsNotTold [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self assert: (self earlyExitOfImageRunning: 'exit 0') isNil
]
