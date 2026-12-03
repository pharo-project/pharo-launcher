"
I test the bisection window.
"
Class {
	#name : 'PhLBisectionPresenterTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLBisectionPresenterTest >> setUp [

	super setUp.
	presenter := PhLTestBisectionPresenter newApplication: (PharoLauncherApplication new
			             scriptsDirectory: (FileSystem identifiableMemory: #ScriptsStore) root;
			             yourself)
]

{ #category : 'running' }
PhLBisectionPresenterTest >> tearDown [

	presenter deletionAnswer: true.
	presenter withWindowDo: [ :window | window close ].
	super tearDown
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testVersionsAreLoadedWhenOpened [

	presenter open.

	self assert: presenter setup versionList selectedItem equals: '10'
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testVersionOfTheImageIsProposed [

	| image |
	image := PhLImage location: (PhLTestImageRepository new createImageNamed: 'foo').
	image file parent / PhLImage versionFileName writeStreamDo: [ :stream | stream nextPutAll: '90' ].
	presenter image: image.
	presenter open.

	self assert: presenter setup versionList selectedItem equals: '9'
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testStartKeepsTheSession [

	presenter open.
	self assert: presenter session isNil.

	presenter setup startButton click.

	self assert: presenter session identicalTo: presenter setup session.
	self deny: presenter session bisection isNil
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testStartShowsTheEvaluationAndLaunchesTheFirstBuild [

	presenter open.
	presenter setup startButton click.

	self assert: presenter evaluation session identicalTo: presenter session.
	self assert: (presenter layout presenters includes: presenter evaluation).
	self deny: (presenter layout presenters includes: presenter setup).
	self assert: presenter session launchedBuilds size equals: 1
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testRestartShowsTheSetupAgain [

	presenter open.
	presenter setup startButton click.

	presenter evaluation restartButton click.

	self assert: (presenter layout presenters includes: presenter setup).
	self assert: presenter evaluation isNil.
	self assert: presenter images size equals: 1.

	presenter setup startButton click.
	self assert: (presenter layout presenters includes: presenter evaluation)
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testImagesOfAllSessionsAreDeletedOnClose [

	presenter open.
	presenter deletionAnswer: true.
	presenter setup startButton click.
	presenter evaluation restartButton click.
	presenter setup versionList selectItem: '9'.
	presenter setup startButton click.
	self assert: presenter images size equals: 2.

	presenter window close.

	self assert: presenter confirmations equals: 1.
	self assertEmpty: presenter images.
	self assert: presenter testRepository imageNames asArray equals: { presenter testRepository singleImageName }
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testImagesAreKeptOnCloseWhenTheUserWantsTo [

	presenter open.
	presenter deletionAnswer: false.
	presenter setup startButton click.

	presenter window close.

	self assert: presenter images size equals: 1.
	self assert: presenter testRepository images size equals: 2
]

{ #category : 'tests' }
PhLBisectionPresenterTest >> testDoesNotAskOnCloseWhenThereIsNoImage [

	presenter open.

	presenter window close.

	self assert: presenter confirmations equals: 0
]
