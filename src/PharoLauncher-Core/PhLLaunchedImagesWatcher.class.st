"
I watch a launched image to tell when it stops with an error soon after its launch: it is likely the launch went wrong.
I am called back by Subprocess when the image ends: nothing waits for it.

	PhLLaunchedImagesWatcher
		watch: aChildProcess
		image: aPhLImage
		onEarlyExit: [ :aPhLEarlyExitError | ... ]
"
Class {
	#name : 'PhLLaunchedImagesWatcher',
	#superclass : 'Object',
	#instVars : [
		'child',
		'image',
		'launchTime',
		'earlyExitDelay'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhLLaunchedImagesWatcher class >> defaultEarlyExitDelay [
	"An image stopping with an error within this delay is reported"

	^ 10 seconds
]

{ #category : 'watching' }
PhLLaunchedImagesWatcher class >> watch: anSPXChildProcess image: aPhLImage onEarlyExit: aBlock [
	"aBlock gets a PhLEarlyExitError, in a Pharo process of Subprocess"

	^ self new
		  setChild: anSPXChildProcess image: aPhLImage;
		  watchOnEarlyExit: aBlock;
		  yourself
]

{ #category : 'accessing' }
PhLLaunchedImagesWatcher >> earlyExitDelay [

	^ earlyExitDelay ifNil: [ self class defaultEarlyExitDelay ]
]

{ #category : 'accessing' }
PhLLaunchedImagesWatcher >> earlyExitDelay: aDuration [

	earlyExitDelay := aDuration
]

{ #category : 'testing' }
PhLLaunchedImagesWatcher >> isEarlyFailure: anSPXExitStatus [

	^ anSPXExitStatus isSuccess not and: [ DateAndTime now - launchTime <= self earlyExitDelay ]
]

{ #category : 'initialization' }
PhLLaunchedImagesWatcher >> setChild: anSPXChildProcess image: aPhLImage [

	child := anSPXChildProcess.
	image := aPhLImage
]

{ #category : 'watching' }
PhLLaunchedImagesWatcher >> watchOnEarlyExit: aBlock [

	launchTime := DateAndTime now.
	child onExit: [ :exitStatus |
		(self isEarlyFailure: exitStatus) ifTrue: [
			aBlock value: (PhLEarlyExitError image: image exitStatus: exitStatus) ] ]
]
