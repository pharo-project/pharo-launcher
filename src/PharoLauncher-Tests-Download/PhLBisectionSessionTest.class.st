Class {
	#name : 'PhLBisectionSessionTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'session',
		'finder',
		'repository'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'running' }
PhLBisectionSessionTest >> setUp [

	super setUp.
	finder := PhLImageFinderStub pharoVersion: '10' build: nil.
	repository := PhLBisectionTestImageRepository new.
	session := PhLBisectionSession imageFinder: finder.
	session imageRepository: repository
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testBuildsAreTheOnesOfThePharoVersion [

	self assert: session builds size equals: 87.
	self assert: session builds isSorted
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCleanUpDeletesOnlyTheImagesOfTheSession [

	session from: 12 to: 15.
	session currentImage.
	self assert: repository images size equals: 2.

	session cleanUp.

	self assert: repository imageNames asArray equals: { repository singleImageName }.
	self assertEmpty: session images
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCleanUpDeletesTheTemporaryFolder [

	| folder |
	session := PhLBisectionSession imageFinder: finder.
	folder := session imageRepository baseDirectory.
	self assert: folder exists.

	session cleanUp.

	self deny: folder exists
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCurrentImageIsCreatedFromTheCurrentBuild [

	| image |
	session from: 12 to: 15.
	self assert: session bisection current equals: 14.

	image := session currentImage.

	self assert: image name equals: 'pharo10-build-14'.
	self
		assert: repository extractedTemplates first url asString
		equals: 'https://files.pharo.org/image/100/Pharo10-SNAPSHOT.build.14.sha.18e80dd.arch.64bit.zip'
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCurrentImageIsCreatedOnce [

	session from: 12 to: 15.

	self assert: session currentImage identicalTo: session currentImage.
	self assert: repository extractedTemplates size equals: 1
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCurrentImageChangesWithTheAnswer [

	session from: 12 to: 16.
	self assert: session currentImage name equals: 'pharo10-build-15'.

	session bisection markBad.

	self assert: session currentImage name equals: 'pharo10-build-14'.
	self assert: session images size equals: 2
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testImageIsCreatedAgainWhenItsCreationFailed [

	session from: 12 to: 15.
	repository failNextExtraction.
	self should: [ session currentImage ] raise: PhLDownloadError.

	self assert: session currentImage name equals: 'pharo10-build-14'
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testInitializationScriptIsSetOnImages [

	| script |
	script := (FileSystem memory root / 'script.st') ensureCreateFile.
	session initializationScript: script.
	session from: 12 to: 15.

	self assert: session currentImage initializationScript equals: script
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testListingIsDownloadedOnce [

	session from: 12 to: 16.
	session currentImage.
	session bisection markBad.
	session currentImage.

	self assert: finder listingDownloads equals: 1
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testCannotStartFromUnknownBuild [

	self should: [ session from: 13 to: 15 ] raise: PhLImageBisectionError.
	self should: [ session from: 12 to: 100000 ] raise: PhLImageBisectionError.
	self assert: session bisection isNil
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testPharoVersionOfImagesIsKnown [

	session from: 12 to: 15.

	self assert: session currentImage pharoVersion equals: '100'
]

{ #category : 'tests' }
PhLBisectionSessionTest >> testChangesUrl [

	session from: 14 to: 15.

	self assert: session changesUrl equals: 'https://github.com/pharo-project/pharo/compare/18e80dd...580e77e'
]
