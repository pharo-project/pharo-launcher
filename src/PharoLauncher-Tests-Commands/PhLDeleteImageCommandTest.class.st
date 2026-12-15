Class {
	#name : 'PhLDeleteImageCommandTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'helper' }
PhLDeleteImageCommandTest >> createMoreImagesAndEnableSorting [

	presenter createImageNamed: 'Zoo'.
	presenter createImageNamed: 'Abc'.
	presenter application imageRepositoryChanged.
	presenter
		open;
		selectImageAt: 1.

	presenter
		clickOnColumnHeaderAt: 1;
		selectImageAt: 3 "Zoo"
]

{ #category : 'running' }
PhLDeleteImageCommandTest >> setUp [
	super setUp.
	presenter := PhLTestImagesPresenter new
]

{ #category : 'running' }
PhLDeleteImageCommandTest >> tearDown [
	presenter delete.
	super tearDown
]

{ #category : 'tests' }
PhLDeleteImageCommandTest >> testCanDeleteAnImage [
	| command images |
	command := PhLDeleteImageCommand new.
	command context: presenter.
	presenter 
		createImageNamed: 'Foo';
		selectImageAt: 1.
		
	command execute.
	
	images := command imagesPresenter imageNames.
	self
		assertCollection: images
		hasSameElements: #('Foo').
]

{ #category : 'tests' }
PhLDeleteImageCommandTest >> testDeleteTheRightImageIfImagesSortingIsNotTheDefaultOne [
	| command images |
	command := PhLDeleteImageCommand new.
	command context: presenter.
	self createMoreImagesAndEnableSorting. "xx image is selected"

	command execute.

	images := command imagesPresenter imageNames.
	self deny: (images includes: 'Zoo')
]

{ #category : 'tests' }
PhLDeleteImageCommandTest >> testImagesPresenterIsRefreshedWhenImageDeleted [

	| command images |
	command := PhLDeleteImageCommand new.
	command context: presenter.
	presenter
		open;
		selectImageAt: 1.

	command execute.

	images := command imagesPresenter imageNames.
	self
		assertEmpty: images;
		assert: (presenter imageLabel beginsWith: 'No image selected')
]

{ #category : 'tests' }
PhLDeleteImageCommandTest >> testWarningMessageWhenDeletingManyImages [
	"Images created in a row may have the same date, e.g. on Windows: their order in the table is not known"

	| command images names lines |
	command := PhLDeleteImageCommand new.
	command context: presenter.
	presenter 
		createImageNamed: 'Foo';
		createImageNamed: 'Bar';
		createImageNamed: 'baz';
		refresh.
	names := presenter imageNames.
	presenter selectImagesAt: { names indexOf: 'baz'. names indexOf: 'Foo' }.
		
	command execute.
	
	images := command imagesPresenter imageNames.
	self
		assertCollection: images
		hasSameElements: #('Bar' 'TestImage').
	lines := presenter request message lines.
	self assert: lines first equals: 'Are you sure you want to delete 2 images?'.
	self assertCollection: lines allButFirst hasSameElements: #('baz' 'Foo')
]
