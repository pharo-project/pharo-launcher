"
I test the command that opens the bisection window.
"
Class {
	#name : 'PhLFindFirstBadBuildCommandTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'imagesPresenter',
		'repository',
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLFindFirstBadBuildCommandTest >> openBisection [

	presenter := (PhLTestFindFirstBadBuildCommand new
		              context: imagesPresenter;
		              execute) presenter
]

{ #category : 'running' }
PhLFindFirstBadBuildCommandTest >> setUp [

	| application |
	super setUp.
	repository := PhLTestImageRepository new.
	application := PharoLauncherApplication new
		               imageRepository: repository;
		               scriptsDirectory: (FileSystem identifiableMemory: #ScriptsStore) root;
		               yourself.
	imagesPresenter := PhLImagesPresenter newApplication: application model: repository.
	imagesPresenter refresh
]

{ #category : 'running' }
PhLFindFirstBadBuildCommandTest >> tearDown [

	presenter ifNotNil: [ presenter window close ].
	super tearDown
]

{ #category : 'tests' }
PhLFindFirstBadBuildCommandTest >> testCommandIsInTheContextMenu [

	| commands |
	commands := (imagesPresenter rootCommandsGroup / imagesPresenter contextMenuCommandGroupName) allCommands.

	self assert: (commands anySatisfy: [ :each | each decoratedCommand isKindOf: PhLFindFirstBadBuildCommand ])
]

{ #category : 'tests' }
PhLFindFirstBadBuildCommandTest >> testCommandIsInTheToolbar [

	| command |
	command := (imagesPresenter toolbarGroup / 'Create') allCommands detect: [ :each | each decoratedCommand isKindOf: PhLFindFirstBadBuildCommand ].

	self assert: command name equals: 'Bisect'
]

{ #category : 'tests' }
PhLFindFirstBadBuildCommandTest >> testOpensTheWindowWithTheVersionOfTheSelectedImage [

	imagesPresenter selectImageAt: 1. "a Pharo 7 image"

	self openBisection.

	self assert: presenter window isOpen.
	self assert: presenter setup versionList selectedItem equals: '7'
]

{ #category : 'tests' }
PhLFindFirstBadBuildCommandTest >> testOpensTheWindowWithTheLatestVersionWhenNoImageIsSelected [

	self openBisection.

	self assert: presenter setup versionList selectedItem equals: '10'
]

{ #category : 'tests' }
PhLFindFirstBadBuildCommandTest >> testOpensTheWindowWithTheLatestVersionWhenTheOneOfTheImageIsUnknown [

	imagesPresenter selectImageAt: 1.
	imagesPresenter singleImage versionFile ensureDelete.
	imagesPresenter refresh.
	imagesPresenter selectImageAt: 1.

	self openBisection.

	self assert: presenter setup versionList selectedItem equals: '10'
]
