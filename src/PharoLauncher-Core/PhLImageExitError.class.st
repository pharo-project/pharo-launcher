"
I tell that an image stopped with an error: with an exit code other than 0, or killed by a signal.
"
Class {
	#name : 'PhLImageExitError',
	#superclass : 'PhLLaunchError',
	#instVars : [
		'exitStatus'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLImageExitError class >> image: aPhLImage exitStatus: anSPXExitStatus [

	^ self new
		  process: nil image: aPhLImage;
		  exitStatus: anSPXExitStatus;
		  yourself
]

{ #category : 'accessing' }
PhLImageExitError >> exitDescription [

	^ exitStatus wasTerminatedBySignal
		  ifTrue: [ 'killed by signal ' , exitStatus terminationSignal printString ]
		  ifFalse: [ 'exit code ' , exitStatus exitCode printString ]
]

{ #category : 'accessing' }
PhLImageExitError >> exitStatus [

	^ exitStatus
]

{ #category : 'initialization' }
PhLImageExitError >> exitStatus: anSPXExitStatus [

	exitStatus := anSPXExitStatus
]

{ #category : 'accessing' }
PhLImageExitError >> image [

	^ image
]

{ #category : 'accessing' }
PhLImageExitError >> longDescription [

	^ 'The image {1} stopped: {2}.' format: {
			  image name.
			  self exitDescription }
]

{ #category : 'accessing' }
PhLImageExitError >> name [

	^ 'Image stopped'
]
