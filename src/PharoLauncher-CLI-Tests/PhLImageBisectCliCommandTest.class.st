Class {
	#name : 'PhLImageBisectCliCommandTest',
	#superclass : 'PhLImageCliCommandTest',
	#instVars : [
		'outputStream'
	],
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'running' }
PhLImageBisectCliCommandTest >> setUp [

	super setUp.
	outputStream := ZnBufferedWriteStream on:
		                (ZnCharacterWriteStream on: ByteArray new writeStream).
	self launcherModel consoleInputRequest outputStream: outputStream.
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testCanAskfFirstKnownFaultyImage [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: '1'.
	command builds: #(1 3 4 7 9).
	
	answer := command askForFirstKnownFaultyImage.
	
	self assert: answer equals: 1
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testCanAskfLastKnownCorrectImage [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: '1'.
	command builds: #(1 3 4 7 9).
	
	answer := command askForLastKnownCorrectImage.
	
	self assert: answer equals: 1
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testCanBisectWhenPharoVersionSpecified [
	"Builds 12 and 14 follow each other in the Pharo 10 listing: there is no image to create and evaluate"

	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '10' ).
	command := self context command.
	command imageFinderClass: PhLImageFinderStub.
	self addInputAnswer: '14'. "first known faulty image"
	self addInputAnswer: '12'. "last known correct image"

	self assert: command basicExecute equals: 14
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testCreatesAndLaunchesTheImagesToEvaluate [

	| command images |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '10' ).
	command := self context command.
	command imageFinderClass: PhLImageFinderStub.
	command session imageRepository: self imageRepository.
	self addInputAnswer: '16'. "first known faulty image"
	self addInputAnswer: '12'. "last known correct image"
	self addInputAnswer: 'n'. "build 15 does not have a correct behavior"
	self addInputAnswer: 'y'. "build 14 has a correct behavior"
	self addInputAnswer: 'n'. "keep the images"

	self assert: command basicExecute equals: 15.

	images := self imageRepository images.
	self assertCollection: (images collect: #name) hasSameElements: #( 'pharo10-build-15' 'pharo10-build-14' ).
	self assert: (images allSatisfy: #isLaunched).
	self assert: self nbInputAnswerRead equals: 5
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testCanSpecifyPharoVersion [
	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '11').
	command := context command.
	
	self assert: command pharoVersion equals: '11'
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testFirstKnownFaultyImageOnlyAcceptsValuesFromBuildValues [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: '2'.
	self addInputAnswer: '1'.
	command builds: #(1 3 4 7 9).
	
	answer := command askForFirstKnownFaultyImage.
	
	self assert: answer equals: 1.
	self assert: self nbInputAnswerRead equals: 2
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testFirstKnownFaultyImageTakesLastBuildValueIfNoInput [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: ''.
	command builds: #(3 4 7 9).
	
	answer := command askForFirstKnownFaultyImage.
	
	self assert: answer equals: 9
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testGetPharoDevVersionWhenNoVersionSpecified [
	| devTemplate |
	self launcherModel
		templateRepository: PhLTemplateTestRepository new.
	self addTemplateCategoryNamed: self defaultTemplateCategoryName.
	self addTemplateNamed: 'Pharo 9 64bit stable' inCategory: self defaultTemplateCategoryName.
	devTemplate := self addTemplateNamed: 'Pharo 10 64bit (development version, latest)' inCategory: self defaultTemplateCategoryName.
	devTemplate setName: devTemplate name url: 'https://files.pharo.org/image/100/latest-64.zip' asZnUrl.
	
	self context arguments: #( 'launcher' 'image' 'bisect' ).

	self
		assert: context command pharoVersion
		equals: '10'
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testLastKnownCorrectImageOnlyAcceptsValuesFromBuildValues [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: '2'.
	self addInputAnswer: '1'.
	command builds: #(1 3 4 7 9).
	
	answer := command askForLastKnownCorrectImage.
	
	self assert: answer equals: 1.
	self assert: self nbInputAnswerRead equals: 2
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testLastKnownCorrectImageTakesFirstBuildValueIfNoInput [
	| answer command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := context command.
	self addInputAnswer: ''.
	command builds: #(3 4 7 9).
	
	answer := command askForLastKnownCorrectImage.
	
	self assert: answer equals: 3
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testPrintsTheFolderOfTheImages [

	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '10' ).
	command := self context command.
	command imageFinderClass: PhLImageFinderStub.
	command session imageRepository: self imageRepository.
	self addInputAnswer: '14'.
	self addInputAnswer: '12'.

	command basicExecute.

	self assert: (self outputString includesSubstring: self imageRepository baseDirectory fullName)
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testDeletesTheImagesWhenTheUserAgrees [

	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '10' ).
	command := self context command.
	command imageFinderClass: PhLImageFinderStub.
	command session imageRepository: self imageRepository.
	self addImageNamed: 'imageOfTheUser'.
	self addInputAnswer: '16'.
	self addInputAnswer: '12'.
	self addInputAnswer: 'n'.
	self addInputAnswer: 'y'.
	self addInputAnswer: 'Y'. "delete the images"

	self assert: command basicExecute equals: 15.

	self assert: self imageRepository imagesName equals: #( 'imageOfTheUser' ) asSet
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testDoesNotAskToDeleteImagesWhenThereIsNone [

	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' '--pharoVersion' '10' ).
	command := self context command.
	command imageFinderClass: PhLImageFinderStub.
	command session imageRepository: self imageRepository.
	self addInputAnswer: '14'.
	self addInputAnswer: '12'.

	command basicExecute.

	self assert: self nbInputAnswerRead equals: 2.
	self deny: self imageRepository baseDirectory exists
]

{ #category : 'tests' }
PhLImageBisectCliCommandTest >> testEvaluationAnswerIsNotCaseSensitive [

	| command |
	self context arguments: #( 'launcher' 'image' 'bisect' ).
	command := self context command.
	#( 'y' 'Y' 'n' 'N' ) do: [ :each | self addInputAnswer: each ].

	self assert: (command askEvaluationResultToUser: 12).
	self assert: (command askEvaluationResultToUser: 12).
	self deny: (command askEvaluationResultToUser: 12).
	self deny: (command askEvaluationResultToUser: 12)
]
