"
A bisection setup whose background work is done at once, or when it is asked, and can fail.
"
Class {
	#name : 'PhLTestBisectionSetupPresenter',
	#superclass : 'PhLBisectionSetupPresenter',
	#instVars : [
		'pendingBlocks',
		'failing'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'private' }
PhLTestBisectionSetupPresenter >> doInBackground: aBlock [

	pendingBlocks
		ifNil: [ aBlock value ]
		ifNotNil: [ pendingBlocks add: aBlock ]
]

{ #category : 'private' }
PhLTestBisectionSetupPresenter >> doInUI: aBlock [

	aBlock value
]

{ #category : 'configuring' }
PhLTestBisectionSetupPresenter >> delayBackground [

	pendingBlocks := OrderedCollection new
]

{ #category : 'configuring' }
PhLTestBisectionSetupPresenter >> pendingBlocks [

	^ pendingBlocks
]

{ #category : 'configuring' }
PhLTestBisectionSetupPresenter >> failing: aBoolean [

	failing := aBoolean
]

{ #category : 'private' }
PhLTestBisectionSetupPresenter >> fetch: aBlock thenDo: uiBlock retry: retryBlock [

	super
		fetch: [
			failing == true ifTrue: [ PhLDownloadError signalUrl: 'http://foo' message: 'no network' ].
			aBlock value ]
		thenDo: uiBlock
		retry: retryBlock
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> firstBadInput [

	^ firstBadInput
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> lastGoodInput [

	^ lastGoodInput
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> retryButton [

	^ retryButton
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> scriptList [

	^ scriptList
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> startButton [

	^ startButton
]

{ #category : 'accessing' }
PhLTestBisectionSetupPresenter >> versionList [

	^ versionList
]

{ #category : 'private' }
PhLTestBisectionSetupPresenter >> newSessionOn: anImageFinder [

	^ PhLTestBisectionSession imageFinder: anImageFinder
]
