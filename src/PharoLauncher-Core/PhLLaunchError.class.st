"
Error raised when the launch of an image failed!
"
Class {
	#name : 'PhLLaunchError',
	#superclass : 'PhLError',
	#instVars : [
		'image'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhLLaunchError >> longDescription [
	^ 'An error occured while launching {1} image' format: { image name }
]

{ #category : 'accessing' }
PhLLaunchError >> name [
	^ 'Launch error'
]

{ #category : 'initialization' }
PhLLaunchError >> image: aPhLImage [

	image := aPhLImage
]
