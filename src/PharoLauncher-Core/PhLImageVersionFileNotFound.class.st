"
Error thrown when Pharo Launcher cannot determine the Pharo version of an image: the image has no version file.
"
Class {
	#name : 'PhLImageVersionFileNotFound',
	#superclass : 'PhLError',
	#category : 'PharoLauncher-Core-Download',
	#package : 'PharoLauncher-Core',
	#tag : 'Download'
}

{ #category : 'accessing' }
PhLImageVersionFileNotFound >> longDescription [
	^ (messageText ifNil: [ 'Cannot determine image version: image version file ' , PhLImage versionFileName , ' not found!' ]) , '
Create this file next to the image, with the Pharo version of the image in it (e.g. 140 for Pharo 14), then try again.'
]

{ #category : 'accessing' }
PhLImageVersionFileNotFound >> messageText [ 

	^ self longDescription
]

{ #category : 'accessing' }
PhLImageVersionFileNotFound >> name [
	^ 'Image version file ', PhLImage versionFileName , ' not found!'
]
