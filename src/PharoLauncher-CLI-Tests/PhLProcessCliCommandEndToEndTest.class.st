"
I run the process commands of the command line as a user does, against a process of the operating system: they go through the real ps and kill.

The process is a fake image started by the test: a shell script named pharo, given an image path of its own. Its name is unique, so that the commands find no other process.
A test kills nothing but that process: the kill test first checks that the command would kill this process only.
"
Class {
	#name : 'PhLProcessCliCommandEndToEndTest',
	#superclass : 'PhLProcessCliCommandTest',
	#instVars : [
		'directory',
		'imageName',
		'fakeImage'
	],
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'running' }
PhLProcessCliCommandEndToEndTest >> setUp [

	super setUp.
	OSPlatform current isWindows ifTrue: [ ^ self ].
	imageName := 'PhLProcessEndToEndTest-' , UUID new asString.
	directory := (FileLocator temp / imageName) asFileReference ensureCreateDirectory.
	fakeImage := self startFakeImage.
	self waitUntilListed
]

{ #category : 'running' }
PhLProcessCliCommandEndToEndTest >> startFakeImage [
	"Listed by ps as: /bin/sh <directory>/pharo <directory>/<imageName>.image"

	| script |
	script := directory / 'pharo'.
	script writeStreamDo: [ :stream |
		stream
			nextPutAll: 'while true; do sleep 1; done';
			lf ].
	^ (SPXCommand program: '/bin/sh' arguments: {
			   script fullName.
			   (directory / (imageName , '.image')) fullName })
		  stdin: SPXStreamWiring null;
		  stdout: SPXStreamWiring null;
		  stderr: SPXStreamWiring null;
		  spawnIn: PhLSpawner current
]

{ #category : 'running' }
PhLProcessCliCommandEndToEndTest >> tearDown [
	"Only the process started by the test is stopped"

	fakeImage ifNotNil: [
		fakeImage isRunning ifTrue: [ fakeImage kill ].
		fakeImage waitForExitFor: 5 seconds ].
	directory ifNotNil: [ directory ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests' }
PhLProcessCliCommandEndToEndTest >> testKillStopsTheImage [

	| pids |
	self skipOnWindows.
	pids := (PhLProcessKillCliCommand asCliCommand activationWith: {
			         'kill'.
			         imageName }) command pidsOfImagesToKill.
	"Stops here, before killing anything, if the command would kill another process"
	self assert: pids asArray equals: { fakeImage pid printString }.

	self runCommand: {
			'launcher'.
			'process'.
			'kill'.
			imageName }.

	self assertSuccess.
	self assert: (fakeImage waitForExitFor: 5 seconds) notNil.
	self assert: fakeImage exitStatus wasTerminatedBySignal
]

{ #category : 'tests' }
PhLProcessCliCommandEndToEndTest >> testListShowsTheImage [

	self skipOnWindows.

	self runCommand: #( 'launcher' 'process' 'list' ).

	self assertSuccess.
	self assert: (self outputString includesSubstring: imageName).
	self assert: (self outputString includesSubstring: fakeImage pid printString)
]

{ #category : 'tests' }
PhLProcessCliCommandEndToEndTest >> testListShowsTheStartDateOfTheImage [

	| entry imageProcess |
	self skipOnWindows.
	entry := PhLProcessListCliCommand new runningImageEntries detect: [ :each | each commandLineIncludes: imageName ].

	imageProcess := PhLProcessListCliCommand new imageProcessFrom: entry.

	self assert: imageProcess pid equals: fakeImage pid printString.
	self assert: (imageProcess imagePath endsWith: imageName , '.image').
	self assert: (DateAndTime fromString: imageProcess startDateTime) <= DateAndTime now
]

{ #category : 'running' }
PhLProcessCliCommandEndToEndTest >> waitUntilListed [

	10 timesRepeat: [
		(PhLProcessCliCommand new runningImageEntries anySatisfy: [ :entry | entry commandLineIncludes: imageName ])
			ifTrue: [ ^ self ].
		(Delay forMilliseconds: 200) wait ].
	self fail: 'The fake image is not listed by ps'
]
