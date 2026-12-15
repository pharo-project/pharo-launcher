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

	child := (SPXCommand shellCommand: aShellCommand)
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

	"Waits rather than kills: on Windows, killing cmd.exe would leave the program it runs writing to the output file, which cannot be deleted then"
	(child isNotNil and: [ (child waitForExitFor: 10 seconds) isNil ]) ifTrue: [ child kill ].
	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStillRunningIsNotTold [

	"Runs a bit longer than the check delay"
	self assert: (self earlyExitOfImageRunning: (OSPlatform current isWindows
				  ifTrue: [ 'ping -n 4 127.0.0.1 >nul' ]
				  ifFalse: [ 'sleep 3' ])) isNil
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStoppingWithAnErrorIsTold [

	| error |
	error := self earlyExitOfImageRunning: (OSPlatform current isWindows
			          ifTrue: [ 'echo cannot open the image& exit 3' ]
			          ifFalse: [ 'echo "cannot open the image"; exit 3' ]).

	self assert: error exitStatus exitCode equals: 3.
	self assert: (error longDescription includesSubstring: 'cannot open the image')
]

{ #category : 'tests' }
PhLDetachedLaunchCheckTest >> testAnImageStoppingWithoutErrorIsNotTold [

	self assert: (self earlyExitOfImageRunning: 'exit 0') isNil
]
