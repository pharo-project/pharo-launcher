"
I check which ends of a launched image are reported: the errors right after its launch only.
The image is a shell command launched in a folder of its own, so that its output file is real.
"
Class {
	#name : 'PhLLaunchedImagesWatcherTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'image',
		'reported',
		'reportedSemaphore',
		'child'
	],
	#category : 'PharoLauncher-Tests-Functional',
	#package : 'PharoLauncher-Tests-Functional'
}

{ #category : 'running' }
PhLLaunchedImagesWatcherTest >> launchRunning: aShellCommand [
	"Answer the watcher of the launched image"

	| configuration |
	configuration := PhLTestLaunchConfiguration withImage: image.
	configuration launchCommand: (SPXCommand program: '/bin/sh' arguments: { '-c'. aShellCommand }).
	child := image basicLaunchWithConfiguration: configuration detached: true.
	^ PhLLaunchedImagesWatcher
		  watch: child
		  image: image
		  onEarlyExit: [ :error |
			  reported := error.
			  reportedSemaphore signal ]
]

{ #category : 'running' }
PhLLaunchedImagesWatcherTest >> reportedAfterExit [
	"Answer the reported error, nil if none was reported once the image has ended"

	child waitForExitFor: 5 seconds.
	reportedSemaphore waitTimeoutMilliseconds: 500.
	^ reported
]

{ #category : 'running' }
PhLLaunchedImagesWatcherTest >> setUp [

	super setUp.
	directory := (FileLocator temp / ('PhLLaunchedImagesWatcherTest-' , UUID new asString)) asFileReference ensureCreateDirectory.
	(directory / 'Foo.image') ensureCreateFile.
	image := PhLImage location: directory / 'Foo.image'.
	reportedSemaphore := Semaphore new
]

{ #category : 'running' }
PhLLaunchedImagesWatcherTest >> tearDown [

	(child isNotNil and: [ child isRunning ]) ifTrue: [ child kill ].
	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhLLaunchedImagesWatcherTest >> testAFailureAfterTheDelayIsNotReported [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	(self launchRunning: 'sleep 1; exit 3') earlyExitDelay: 200 milliSeconds.

	self assert: self reportedAfterExit isNil
]

{ #category : 'tests' }
PhLLaunchedImagesWatcherTest >> testAKilledImageIsReported [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self launchRunning: 'kill -9 $$'.

	self assert: self reportedAfterExit exitStatus terminationSignal equals: 9.
	self assert: (reported longDescription includesSubstring: 'killed by signal 9')
]

{ #category : 'tests' }
PhLLaunchedImagesWatcherTest >> testAnEarlyFailureIsReportedWithTheOutputOfTheImage [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self launchRunning: 'echo "cannot open the image"; exit 3'.

	self assert: self reportedAfterExit exitStatus exitCode equals: 3.
	self assert: reported image equals: image.
	self assert: (reported longDescription includesSubstring: 'Foo').
	self assert: (reported longDescription includesSubstring: 'exit code 3').
	self assert: (reported longDescription includesSubstring: 'cannot open the image').
	self deny: (reported longDescription includes: Character cr)
]

{ #category : 'tests' }
PhLLaunchedImagesWatcherTest >> testASuccessIsNotReported [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self launchRunning: 'exit 0'.

	self assert: self reportedAfterExit isNil
]

{ #category : 'tests' }
PhLLaunchedImagesWatcherTest >> testOnlyTheLastLinesOfTheOutputAreReported [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self launchRunning: 'for i in $(seq 1 30); do echo "line $i"; done; exit 1'.

	self assert: self reportedAfterExit lastOutputLines size equals: PhLEarlyExitError maximumOutputLines.
	self assert: reported lastOutputLines last equals: 'line 30'
]
