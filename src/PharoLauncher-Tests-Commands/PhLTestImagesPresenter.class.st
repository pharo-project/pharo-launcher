"
A presenter for Pharo Launcher images used for test purposes.

When you instantiate me, I set a PhLTestApplication that uses a PhLTestImageRepository (memory file system backed).
I also create a default image named `self singleImageName`
"
Class {
	#name : 'PhLTestImagesPresenter',
	#superclass : 'PhLImagesPresenter',
	#instVars : [
		'request',
		'selection',
		'confirmationAnswer',
		'choiceAnswerIndex',
		'information',
		'earlyExit'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'accessing' }
PhLTestImagesPresenter >> earlyExit [

	^ earlyExit
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> showEarlyExit: aPhLEarlyExitError [

	earlyExit := aPhLEarlyExitError
]

{ #category : 'configuring' }
PhLTestImagesPresenter >> choiceAnswerIndex: anIndex [
	choiceAnswerIndex := anIndex
]

{ #category : 'sorting' }
PhLTestImagesPresenter >> clickOnColumnHeaderAt: anIndex [
	imageTable clickOnColumnHeaderAt: anIndex
]

{ #category : 'configuring' }
PhLTestImagesPresenter >> confirmationAnswer: aBoolean [
	confirmationAnswer := aBoolean
]

{ #category : 'image creation' }
PhLTestImagesPresenter >> createImageNamed: aString [
	^ self model createImageNamed: aString 
]

{ #category : 'image creation' }
PhLTestImagesPresenter >> createImageNamed: aString in: aPathString [
	^ self model createImageNamed: aString in: aPathString
]

{ #category : 'testing' }
PhLTestImagesPresenter >> hasAlternateRowsColor [

	^ (imageTable adapter widget container instVarNamed: #rowColors) isNotNil
]

{ #category : 'api - selection' }
PhLTestImagesPresenter >> hasSingleImageSelected [
	^ super hasSingleImageSelected or: [ selection isNotNil ]
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> imageActionButtons [
	
	^ descriptionPanel imageActionButtons
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> imageLabel [
	^ descriptionPanel imageLabel label
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> imageNames [
	^ imageTable items collect: #name
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> information [
	^ information
]

{ #category : 'initialization' }
PhLTestImagesPresenter >> initialize [
	self application:
			(PhLTestApplication new
				imagesPresenter: self;
				yourself).
	self model: self application imageRepository.
	super initialize.

	self createImageNamed: self singleImageName.
	request := PhLTestRequest new.
	choiceAnswerIndex := 1.
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> launchConfigurations [
	^ descriptionPanel launchConfigurations
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> newChoice [
	^ PhLTestChoice new
		answerIndex: choiceAnswerIndex;
		yourself
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> newConfirmation [
	^ request := PhLTestConfirmation new
		answer: confirmationAnswer;
		yourself
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> newFileRequest [
	^ request
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> newInformation [
	self flag: 'TODO: spec should offer a way to open the inform dialog and accept it.'.

	^ information := PhLTestConfirmation new
]

{ #category : 'user interaction' }
PhLTestImagesPresenter >> newRequest [
	^ request
]

{ #category : 'accessing' }
PhLTestImagesPresenter >> request [

	^ request
]

{ #category : 'configuring' }
PhLTestImagesPresenter >> requestAnswer: answer [
	request answer: answer
]

{ #category : 'selection' }
PhLTestImagesPresenter >> selectLaunchConfiguration: aLaunchConfiguration [
	
	^ descriptionPanel selectLaunchConfiguration: aLaunchConfiguration
]

{ #category : 'api - selection' }
PhLTestImagesPresenter >> selectSingleImage [

	self selectImageAt: 1
]

{ #category : 'configuring' }
PhLTestImagesPresenter >> selection: aListOfImages [
	selection := aListOfImages
]

{ #category : 'api - accessing' }
PhLTestImagesPresenter >> singleImage [ 
	^ [ super singleImage ]
		on: SubscriptOutOfBounds "no selection in real presenter"
		do: [ :error |
			 selection 
				ifNil: [ error pass ]
				ifNotNil: [ selection first ] ]
]

{ #category : 'api - selection' }
PhLTestImagesPresenter >> singleImageName [
	^ self model singleImageName
]

{ #category : 'api - selection' }
PhLTestImagesPresenter >> unselectAll [
	imageTable unselectAll.
]

{ #category : 'updating' }
PhLTestImagesPresenter >> updateImageDetails [

	descriptionPanel model: descriptionPanel model
]
