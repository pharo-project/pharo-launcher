Class {
	#name : 'PhLTemplatesPresenterTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLTemplatesPresenterTest >> setUp [
	"Hooks that subclasses may override to define the fixture of test."
	super setUp.
	presenter := PhLTestTemplatesPresenter new.

]

{ #category : 'running' }
PhLTemplatesPresenterTest >> tearDown [
	presenter window ifNotNil: #close.
	super tearDown
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testCanCreateImageIfOneTemplateSelected [
	presenter 
		createLocalTemplateNamed: 'Foo';
		selectCategory: 1;
		selectTemplateNamed: 'Foo';
		imageName: 'foo'.
		
	self assert: presenter createButtonEnabled.
	
	presenter clickOnCreateButton
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testCanCreateImageAfterNameNotAvailable [
	| template openAlerts |
	template := presenter createLocalTemplateNamed: 'Foo'.
	presenter
		selectCategory: 1;
		selectTemplateNamed: 'Foo'.
	presenter imageRepository extractTemplate: template to: presenter imageName.
	openAlerts := SpModalWindowPresenter allInstances select: #isOpen.
	SpWindowForceOpenNonModal during: [ presenter clickOnCreateButton ]. "name already taken"
	((SpModalWindowPresenter allInstances select: #isOpen) copyWithoutAll: openAlerts) do: #close.

	presenter imageRepository deleteImageNamed: presenter imageName.
	presenter imageName: 'another name'.
	self assert: presenter createButtonEnabled.
	presenter clickOnCreateButton.

	self assert: (presenter imageRepository hasImageNamed: presenter imageName)
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testCannotCreateImageIfNoTemplateSelected [
	presenter imageName: 'foo'.
	
	presenter clickOnCreateButton.
	
	self deny: presenter createButtonEnabled.
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testCreatedImageIsLaunched [

	presenter
		createLocalTemplateNamed: 'Foo';
		selectLocalGroup;
		selectTemplateNamed: 'Foo';
		clickOnCreateButton.

	self assert: presenter application hasLaunchedNewImage
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testFailedCreationLaunchesNoImage [

	presenter remoteTemplatesGroup addTemplate: (PhLFailingTemplate new renameTo: 'Foo').
	presenter
		refresh;
		selectRemoteGroup;
		selectTemplateNamed: 'Foo';
		clickOnCreateButton.

	self assert: presenter application error class equals: PhLDownloadError.
	self deny: presenter application hasLaunchedNewImage
]

{ #category : 'tests' }
PhLTemplatesPresenterTest >> testTemplatesPresenterClosesWhenClickingOnCreateImage [

	presenter
		createLocalTemplateNamed: 'Foo';
		selectCategory: 1;
		selectTemplateNamed: 'Foo';
		open.

	self assert: presenter window isOpen.
	presenter clickOnCreateButton.

	self deny: presenter window isOpen
]
