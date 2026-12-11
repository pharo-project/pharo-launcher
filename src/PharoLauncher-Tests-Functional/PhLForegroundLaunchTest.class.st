"
I check what a launch that waits for the image tells when the image stops with an error.
"
Class {
	#name : 'PhLForegroundLaunchTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'image'
	],
	#category : 'PharoLauncher-Tests-Functional',
	#package : 'PharoLauncher-Tests-Functional'
}

{ #category : 'running' }
PhLForegroundLaunchTest >> launchRunning: aShellCommand [

	| configuration |
	configuration := PhLTestLaunchConfiguration withImage: image.
	configuration launchCommand: (SPXCommand program: '/bin/sh' arguments: { '-c'. aShellCommand }).
	^ image basicLaunchWithConfiguration: configuration detached: false
]

{ #category : 'running' }
PhLForegroundLaunchTest >> setUp [

	super setUp.
	directory := (FileLocator temp / ('PhLForegroundLaunchTest-' , UUID new asString)) asFileReference ensureCreateDirectory.
	(directory / 'Foo.image') ensureCreateFile.
	image := PhLImage location: directory / 'Foo.image'
]

{ #category : 'running' }
PhLForegroundLaunchTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhLForegroundLaunchTest >> testAnImageStoppingWithAnErrorSignalsItsExitStatus [

	| error |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	error := [ self launchRunning: 'exit 4'. nil ]
		         on: PhLImageExitError
		         do: [ :exception | exception return: exception ].

	self assert: error exitStatus exitCode equals: 4.
	self assert: error longDescription equals: 'The image Foo stopped: exit code 4.'
]

{ #category : 'tests' }
PhLForegroundLaunchTest >> testAnImageStoppingWithoutErrorSignalsNothing [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	self shouldnt: [ self launchRunning: 'exit 0' ] raise: Error
]
