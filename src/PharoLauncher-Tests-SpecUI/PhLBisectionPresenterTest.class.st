"
I test the bisection window.
"
Class {
	#name : 'PhLBisectionPresenterTest',
	#superclass : 'TestCase',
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
