"
I'm the view displayed to create an image from a template.

Implementation points:

To give feedback to the user, we display an icon helping the user to know if he already has an image of the same name or not.
At each keystroke in the image title field we check if we already have an image with this name. If we have, we display a red cross to the user.
"
Class {
	#name : 'PhLImageCreationPresenter',
	#superclass : 'SpPresenterWithModel',
	#traits : 'TPhLInteractionTrait',
	#classTraits : 'TPhLInteractionTrait classTrait',
	#instVars : [
		'reservedImagesNamesCache',
		'imageName',
		'createButton',
		'descriptionText',
		'imageNameCheck',
		'isNameValid',
		'creating',
		'initializationScriptList',
		'initializationScriptEdit'
	],
	#category : 'PharoLauncher-Spec2-View',
	#package : 'PharoLauncher-Spec2',
	#tag : 'View'
}

{ #category : 'example' }
PhLImageCreationPresenter class >> example [
	(self 
		newApplication: PharoLauncherApplication new
		model: {PhLRemoteTemplate example}) open
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> checkNewName: name [
	"If the image name is taken we display a red cross. Else we display a validation sign. 
	I am called to validate the image displayed is in the right state. If not, I update it. 
	I use a variable to know the state during the last validation."

	| isValid |
	isValid := (PhLImage isValidName: name) 
						and: [ reservedImagesNamesCache ifNotNil: [ (reservedImagesNamesCache includes: name asLowercase) not ] ].

	"Image already in the right state. We skip."
	isNameValid = isValid ifTrue: [ ^ self ].

	(isNameValid := isValid ) ifTrue: [ self showNameOk ] ifFalse: [ self showNameError ]
]

{ #category : 'closing' }
PhLImageCreationPresenter >> close [ 

	self withWindowDo: [ :window | window close ]
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> connectPresenters [

	imageName whenTextChangedDo: [ :aName | self checkNewName: aName ]
]

{ #category : 'action' }
PhLImageCreationPresenter >> createImage [
		
	createButton click
]

{ #category : 'action' }
PhLImageCreationPresenter >> createImageWithCommand: createCommand [
	
	[ createCommand execute.
		"The command shows the error of a failed creation and returns: another image is then selected, do not launch it"
		(self owner imageRepository hasImageNamed: self owner imageName)
			ifTrue: [ self application newImageCreated ].
		self close ] 
	on: PhLNameNotAvailableError
	do: [
		self refreshReservedImageNames.
		isNameValid := nil. "force the name check to update the create button"
		self checkNewName: self imageName.
		self newInformation
			message: 'An image with the same name already exists! Please choose a new one.';
			beAlert;
			inform ] 
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> creatingWhile: aBlock [

	creating ifTrue: [ ^ self ].
	creating := true.
	createButton enabled: false.
	aBlock ensure: [ creating := false ]
]

{ #category : 'layout' }
PhLImageCreationPresenter >> defaultLayout [

	^ SpBoxLayout newVertical
		borderWidth: 5;
		spacing: 5;
		add: 'Image name:' expand: false;
		add: (SpBoxLayout newHorizontal 
				spacing: 5;
				add: imageName;
				add: imageNameCheck expand: false;
				yourself)
			expand: false;
		add: 'Image description:' expand: false;
		add: descriptionText;
		add: 'Initialization script' expand: false; 
		add: (SpBoxLayout newLeftToRight
					add: initializationScriptList; 
					add: initializationScriptEdit expand: false;
					yourself)
			expand: false;
		add: (self newPresenter
				addStyle: 'action_area';
				layout: (SpBoxLayout newHorizontal
					add: createButton;
					yourself);
				yourself) 
			expand: false;
		yourself
]

{ #category : 'accessing' }
PhLImageCreationPresenter >> description [
	^ descriptionText text asString
]

{ #category : 'configuring' }
PhLImageCreationPresenter >> disable [
	createButton disable.	
	imageName text: ''
]

{ #category : 'private' }
PhLImageCreationPresenter >> ifValidTemplate: aBlock [
	"execute the block if the template isValid "

	self template ifNil: [ ^ self ].
	self template isTemplate
		ifTrue: [ aBlock value ]
]

{ #category : 'accessing' }
PhLImageCreationPresenter >> imageName [
	^ imageName text
]

{ #category : 'accessing' }
PhLImageCreationPresenter >> initializationScript [
	^ initializationScriptList selectedItem
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> initializationScriptItems [
	^ self application initializationScripts
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> initialize [

	creating := false.
	super initialize.
	self refreshReservedImageNames
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> initializePresenters [
	| createCommand |

	imageName := self newTextInput.
	imageNameCheck := self newImage.
	descriptionText := self newText.
	initializationScriptList := self newDropList
		display: [ :item | item basename ];
		items: self initializationScriptItems;
		yourself.
	initializationScriptEdit := self newButton
		addStyle: 'small';
		addStyle: 'flat';
		action: [ self openScriptPresenter ];
		icon: (self iconNamed: #edit);
		yourself.
	
	createCommand := PhLCreateImageFromTemplateCommand forSpecContext: self owner.
	(createButton := createCommand asButtonPresenter)
		action: [ 
			self creatingWhile: [ 
				self createImageWithCommand: createCommand ] ].
	createButton disable
]

{ #category : 'testing' }
PhLImageCreationPresenter >> isNameValid [
	^ isNameValid
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> modelChanged [ 

	self template ifNil: [ ^ self ].
	
	self template isTemplate
		ifTrue: [ imageName text: self template suggestedImageName ]
		ifFalse: [ self disable ]
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> noInitializationScriptItem [
	^ (FileSystem memory root / 'No initialization script') ensureCreateFile
]

{ #category : 'accessing' }
PhLImageCreationPresenter >> okIcon [
	^ self application iconNamed: #smallOk
]

{ #category : 'action' }
PhLImageCreationPresenter >> openScriptPresenter [

	^ (self 
			instantiate: PhLScriptPresenter 
			on: self application scriptsDirectory)
		  whenScriptListChanged: [ self refreshInitializationScriptList ];
		  openModal;
		yourself
]

{ #category : 'refreshing' }
PhLImageCreationPresenter >> refreshReservedImageNames [

	reservedImagesNamesCache := self application imageRepository imageNames collect: #asLowercase
]

{ #category : 'refreshing' }
PhLImageCreationPresenter >> refreshInitializationScriptList [
	initializationScriptList items: self initializationScriptItems.
]

{ #category : 'private' }
PhLImageCreationPresenter >> showNameError [

	createButton disable.
	imageNameCheck 
		image: (self application iconNamed: #smallCancel);
		help: 'An image with the same name already exists!'
]

{ #category : 'private' }
PhLImageCreationPresenter >> showNameOk [

	self ifValidTemplate: [ createButton enable ].
	imageNameCheck 
		image: self okIcon;
		help: 'Image name is valid!'
]

{ #category : 'configuring' }
PhLImageCreationPresenter >> takeKeyboardFocus [ 

	imageName takeKeyboardFocus.
	imageName selectAll
]

{ #category : 'initialization' }
PhLImageCreationPresenter >> template [
	"Multiple selection is allowed in templates pane => we get a list of templates"
	
	^ self model
]
