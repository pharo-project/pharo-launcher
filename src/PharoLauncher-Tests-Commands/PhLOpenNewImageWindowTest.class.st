Class {
	#name : 'PhLOpenNewImageWindowTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter',
		'imagesPresenter',
		'fs'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'private' }
PhLOpenNewImageWindowTest >> performTest [ 

	SpWindowForceOpenNonModal during: [ super performTest ]
]

{ #category : 'running' }
PhLOpenNewImageWindowTest >> setUp [
	| imagesDirectory app repository |
	super setUp.
	fs := FileSystem memory.
	imagesDirectory := (fs root / 'images') ensureCreateDirectory.
	repository := PhLDirectoryBasedImageRepository forDirectory: imagesDirectory.
	app := PharoLauncherApplication new
		imageRepository: repository;
		yourself.
	imagesPresenter := PhLImagesPresenter newApplication: app model: repository
]

{ #category : 'running' }
PhLOpenNewImageWindowTest >> tearDown [
	presenter ifNotNil: [ presenter window close ].
	super tearDown
]

{ #category : 'tests' }
PhLOpenNewImageWindowTest >> testOfficialTemplatesCategoryIsSelectedWhenOpeningPresenter [
	presenter := (PhLOpenNewImageWindowCommand new 
		context: imagesPresenter;
		execute) presenter.

	self 
		assert: presenter selectedTemplateCategory name
		equals: 'Official distributions'
]

{ #category : 'tests' }
PhLOpenNewImageWindowTest >> testTemplatesPresenterOpenWhenClickingOnNewImage [
	presenter := (PhLOpenNewImageWindowCommand new 
		context: imagesPresenter;
		execute) presenter.

	self 
		assert: presenter className
		equals: #PhLTemplatesPresenter.
]

{ #category : 'tests' }
PhLOpenNewImageWindowTest >> testPullRequestsAreProposed [

	| shouldShow |
	shouldShow := PhLPullRequestTemplateGroup shouldShow.
	PhLPullRequestTemplateGroup shouldShow: true.
	[ presenter := (PhLOpenNewImageWindowCommand new
		               context: imagesPresenter;
		               execute) presenter ] ensure: [ PhLPullRequestTemplateGroup shouldShow: shouldShow ].

	self assert: (presenter templateRepository roots anySatisfy: [ :each | each name = PhLPullRequestTemplateGroup new name ])
]

{ #category : 'tests' }
PhLOpenNewImageWindowTest >> testPullRequestsAreNotProposedWhenDisabled [

	| shouldShow |
	shouldShow := PhLPullRequestTemplateGroup shouldShow.
	PhLPullRequestTemplateGroup shouldShow: false.
	[ presenter := (PhLOpenNewImageWindowCommand new
		               context: imagesPresenter;
		               execute) presenter ] ensure: [ PhLPullRequestTemplateGroup shouldShow: shouldShow ].

	self deny: (presenter templateRepository roots anySatisfy: [ :each | each name = PhLPullRequestTemplateGroup new name ])
]
