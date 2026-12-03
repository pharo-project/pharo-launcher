Class {
	#name : 'PhLImageCreationPresenterTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLImageCreationPresenterTest >> setUp [
	super setUp.
	presenter := PhLImageCreationPresenter
		newApplication:
			(PharoLauncherApplication new
				scriptsDirectory: FileSystem memory root;
				yourself)
]

{ #category : 'tests' }
PhLImageCreationPresenterTest >> testImageNameIsNotValidWhenContainingFileSeparator [ 

	presenter checkNewName: 'foo/'.
	
	self deny: presenter isNameValid.
]

{ #category : 'tests' }
PhLImageCreationPresenterTest >> testImageNameIsValid [

	presenter checkNewName: 'nonExistingImageName'.
	
	self assert: presenter isNameValid.
]

{ #category : 'tests' }
PhLImageCreationPresenterTest >> testInitializationScriptListUpdatedWhenScriptPresenterDoChange [
	| scriptPresenter |
	self
		assert: presenter initializationScriptItems size
		equals: 1. "No script"
		
	SpWindowForceOpenNonModal during: [ scriptPresenter := presenter openScriptPresenter ].
	scriptPresenter newScriptNamed: 'foo.st'.
		
	self
		assert: presenter initScriptPresenter listItems size
		equals: 2.
	self
		assert: presenter initScriptPresenter listItems second basename
		equals: 'foo.st'.
		
	scriptPresenter withWindowDo: #close.
]
