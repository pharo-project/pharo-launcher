"
I'm used to simulate a launch of an image in Tests.
I run a command (external process) that will run fast on the Operating System to keep tests running fast: by default, one that does nothing.
"
Class {
	#name : 'PhLTestLaunchConfiguration',
	#superclass : 'PhLLaunchConfiguration',
	#instVars : [
		'launchCommand'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'testing' }
PhLTestLaunchConfiguration >> canBeLaunched [

	^ true
]

{ #category : 'querying' }
PhLTestLaunchConfiguration >> launchCommand [
	"A copy: launching changes the command. By default, one that does nothing, available on every Operating System. cd is not a program on Windows."

	launchCommand ifNotNil: [ ^ launchCommand copy ].
	^ OSPlatform current isWindows
		  ifTrue: [ SPXCommand program: 'cmd.exe' arguments: #( '/c' 'cd' ) ]
		  ifFalse: [ SPXCommand program: 'true' ]
]

{ #category : 'accessing' }
PhLTestLaunchConfiguration >> launchCommand: anSPXCommand [

	launchCommand := anSPXCommand
]
