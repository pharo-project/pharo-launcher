"
I am a bisection of the images of a Pharo version, to find the first build with a faulty behavior.

I list the builds of the Pharo version, and create and launch the image of the build to evaluate. The answers are given to my bisection (see `PhLImageBisection`), and it does not depend on how they are asked to the user.

	session := PhLBisectionSession pharoVersion: '14'.
	session builds. ""the user chooses the last good build and the first bad build""
	session from: 400 to: 420.
	session launchCurrentImage.
	session bisection markGood. ""or markBad, skip, undo""
	session bisection isDone.
	session cleanUp

Images are created in a temporary folder that is mine, not with the images of the user.
"
Class {
	#name : 'PhLBisectionSession',
	#superclass : 'PhLObject',
	#instVars : [
		'imageFinder',
		'builds',
		'bisection',
		'images',
		'imageRepository',
		'initializationScript'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLBisectionSession class >> imageFinder: anImageFinder [

	^ self new
		  imageFinder: anImageFinder;
		  yourself
]

{ #category : 'instance creation' }
PhLBisectionSession class >> pharoVersion: aString [

	^ self imageFinder: (PhLImageFinder pharoVersion: aString build: nil)
]

{ #category : 'accessing' }
PhLBisectionSession >> bisection [
	"Answer the bisection that takes the answers of the user, nil until I know where to start (see #from:to:)"

	^ bisection
]

{ #category : 'accessing' }
PhLBisectionSession >> builds [
	"Answer the sorted numbers of the builds available for the Pharo version.
	A PhLDownloadError is signaled if they cannot be downloaded"

	^ builds ifNil: [ builds := imageFinder buildNumbers ]
]

{ #category : 'action' }
PhLBisectionSession >> cleanUp [
	"Delete the images I created"

	imageRepository deleteImages: images values.
	images removeAll.
	imageRepository baseDirectory hasChildren
		ifFalse: [ imageRepository baseDirectory ensureDelete ]
]

{ #category : 'private' }
PhLBisectionSession >> createImageOfBuild: aBuildNumber [

	| url template image |
	url := (imageFinder findUrlOfBuild: aBuildNumber) asZnUrl.
	template := PhLRemoteTemplate name: (url lastPathSegment copyUpToLast: $.) url: url.
	image := imageRepository extractTemplate: template to: (self imageNameOfBuild: aBuildNumber).
	self ensureVersionFileOf: image.
	initializationScript ifNotNil: [ image initializationScript: initializationScript ].
	^ image
]

{ #category : 'accessing' }
PhLBisectionSession >> currentImage [
	"Answer the image of the build to evaluate. It is created the first time it is asked"

	^ self imageOfBuild: bisection current
]

{ #category : 'action' }
PhLBisectionSession >> from: lastGoodBuild to: firstBadBuild [
	"Start the bisection"

	{ lastGoodBuild. firstBadBuild } do: [ :each |
		(self builds includes: each) ifFalse: [
			PhLImageBisectionError signal: ('There is no build {1}!' format: { each }) ] ].
	bisection := PhLImageBisection on: self builds from: lastGoodBuild to: firstBadBuild
]

{ #category : 'initialization' }
PhLBisectionSession >> imageFinder: anImageFinder [

	imageFinder := anImageFinder
]

{ #category : 'private' }
PhLBisectionSession >> imageNameOfBuild: aBuildNumber [

	^ 'pharo{1}-build-{2}' format: { imageFinder pharoVersion. aBuildNumber }
]

{ #category : 'accessing' }
PhLBisectionSession >> imageOfBuild: aBuildNumber [

	^ images at: aBuildNumber ifAbsentPut: [ self createImageOfBuild: aBuildNumber ]
]

{ #category : 'accessing' }
PhLBisectionSession >> imageRepository [

	^ imageRepository
]

{ #category : 'configuring' }
PhLBisectionSession >> imageRepository: anImageRepository [

	imageRepository := anImageRepository
]

{ #category : 'accessing' }
PhLBisectionSession >> images [
	"Answer the images I created"

	^ images values
]

{ #category : 'initialization' }
PhLBisectionSession >> initialize [

	super initialize.
	images := Dictionary new.
	imageRepository := PhLDirectoryBasedImageRepository forDirectory: FileLocator temp asFileReference / ('pl-bisect-' , UUID new asString)
]

{ #category : 'configuring' }
PhLBisectionSession >> initializationScript: aFileReference [
	"The script run the first time each image is launched"

	initializationScript := aFileReference
]

{ #category : 'action' }
PhLBisectionSession >> launchCurrentImage [

	^ self currentImage launch
]

{ #category : 'private' }
PhLBisectionSession >> ensureVersionFileOf: anImage [
	"The Pharo version is known: no need to run the image with a compatible VM to determine it"

	anImage versionFile exists ifTrue: [ ^ self ].
	anImage versionFile writeStreamDo: [ :stream |
		stream
			nextPutAll: imageFinder pharoVersion;
			nextPutAll: '0' ]
]

{ #category : 'accessing' }
PhLBisectionSession >> changesUrl [
	"Answer the URL of the Pharo changes between the last good build and the first bad build"

	^ 'https://github.com/pharo-project/pharo/compare/{1}...{2}' format: {
			  (self shaOfBuild: bisection lastGood).
			  (self shaOfBuild: bisection firstBad) }
]

{ #category : 'accessing' }
PhLBisectionSession >> pharoVersion [

	^ imageFinder pharoVersion
]

{ #category : 'private' }
PhLBisectionSession >> shaOfBuild: aBuildNumber [
	"The file name looks like Pharo15.0-SNAPSHOT.build.192.sha.993d8c216c.arch.64bit.zip"

	^ ((imageFinder findUrlOfBuild: aBuildNumber) findBetweenSubstrings: #( '.sha.' '.arch.' )) second
]
