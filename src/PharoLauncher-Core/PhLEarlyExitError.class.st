"
I tell that an image stopped with an error soon after its launch: with an exit code other than 0, or killed by a signal.
I give the last lines it wrote, from its output file.
"
Class {
	#name : 'PhLEarlyExitError',
	#superclass : 'PhLLaunchError',
	#instVars : [
		'exitStatus'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLEarlyExitError class >> image: aPhLImage exitStatus: anSPXExitStatus [

	^ self new
		  process: nil image: aPhLImage;
		  exitStatus: anSPXExitStatus;
		  yourself
]

{ #category : 'accessing' }
PhLEarlyExitError >> exitDescription [

	^ exitStatus wasTerminatedBySignal
		  ifTrue: [ 'killed by signal ' , exitStatus terminationSignal printString ]
		  ifFalse: [ 'exit code ' , exitStatus exitCode printString ]
]

{ #category : 'accessing' }
PhLEarlyExitError >> exitStatus [

	^ exitStatus
]

{ #category : 'initialization' }
PhLEarlyExitError >> exitStatus: anSPXExitStatus [

	exitStatus := anSPXExitStatus
]

{ #category : 'accessing' }
PhLEarlyExitError >> image [

	^ image
]

{ #category : 'accessing' }
PhLEarlyExitError >> lastOutputLines [
	"The end of what the image wrote, empty when it wrote nothing"

	| lines |
	image outputFile exists ifFalse: [ ^ #(  ) ].
	lines := image outputFile contents lines.
	^ lines last: (self class maximumOutputLines min: lines size)
]

{ #category : 'accessing' }
PhLEarlyExitError >> longDescription [

	^ String streamContents: [ :stream |
		  stream nextPutAll: ('The image {1} stopped right after its launch: {2}.' format: {
					   image name.
					   self exitDescription }).
		  self lastOutputLines ifNotEmpty: [ :lines |
			  stream
				  cr;
				  cr;
				  nextPutAll: ('It wrote, last lines of {1}:' format: { image outputFile fullName }).
			  lines do: [ :each |
				  stream
					  cr;
					  nextPutAll: each ] ] ]
]

{ #category : 'accessing' }
PhLEarlyExitError >> name [

	^ 'Image stopped'
]

{ #category : 'accessing' }
PhLEarlyExitError class >> maximumOutputLines [

	^ 20
]
