"
I test the setup of a bisection, with the builds known by `PhLImageFinderStub`.
"
Class {
	#name : 'PhLBisectionSetupPresenterTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLBisectionSetupPresenterTest >> setUp [

	super setUp.
	presenter := PhLTestBisectionSetupPresenter newApplication: (PharoLauncherApplication new
			             scriptsDirectory: (FileSystem identifiableMemory: #ScriptsStore) root;
			             yourself).
	presenter imageFinderClass: PhLImageFinderStub
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartBeforeBuildsAreKnown [

	presenter delayBackground.
	presenter loadVersions.

	self deny: presenter startButton isEnabled.
	self assert: presenter status equals: 'Fetching the Pharo versions...'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testLatestVersionIsSelected [

	presenter loadVersions.

	self assert: presenter versionList selectedItem equals: '10'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testPreferredVersionIsSelected [

	presenter preferredVersion: '9'.
	presenter loadVersions.

	self assert: presenter versionList selectedItem equals: '9'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testLatestVersionIsSelectedWhenPreferredOneIsNotAvailable [

	presenter preferredVersion: '6'.
	presenter loadVersions.

	self assert: presenter versionList selectedItem equals: '10'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testAllBuildsAreProposedByDefault [

	presenter loadVersions.

	self assert: presenter lastGoodBuild equals: presenter session builds first.
	self assert: presenter firstBadBuild equals: presenter session builds last.
	self assert: presenter startButton isEnabled
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testStatusTellsTheWork [

	presenter loadVersions.
	presenter lastGoodInput text: '12'.
	presenter firstBadInput text: '16'.
	self assert: presenter status equals: '2 builds to search: at most 2 builds to evaluate.'.

	presenter firstBadInput text: '15'.
	self assert: presenter status equals: '1 build to search: at most 1 build to evaluate.'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartFromBuildThatIsNotANumber [

	presenter loadVersions.
	#( '' 'foo' '12.5' '-1' ) do: [ :text |
		presenter lastGoodInput text: text.
		self deny: presenter startButton isEnabled.
		self assert: presenter status equals: 'Please provide build numbers.' ]
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartFromUnknownBuild [

	presenter loadVersions.
	presenter lastGoodInput text: '13'.

	self deny: presenter startButton isEnabled.
	self assert: (presenter status beginsWith: 'There is no build 13')
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartWhenGoodBuildIsNotBeforeBadOne [

	presenter loadVersions.
	presenter firstBadInput text: '14'.
	#( '14' '16' ) do: [ :text |
		presenter lastGoodInput text: text.
		self deny: presenter startButton isEnabled.
		self assert: presenter status equals: 'The last good build must be before the first bad one.' ]
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartWhenThereIsNoBuildInBetween [

	presenter loadVersions.
	presenter lastGoodInput text: '12'.
	presenter firstBadInput text: '14'.

	self deny: presenter startButton isEnabled.
	self assert: presenter status equals: 'There is no build in between: build 14 is the first bad one.'
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testStart [

	| started |
	presenter whenStartDo: [ :session | started := session ].
	presenter loadVersions.
	presenter lastGoodInput text: ' 12 '.
	presenter firstBadInput text: '16'.

	presenter startButton click.

	self assert: started identicalTo: presenter session.
	self assert: started bisection lastGood equals: 12.
	self assert: started bisection firstBad equals: 16
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testRetryAfterDownloadError [

	presenter failing: true.
	presenter loadVersions.
	self assert: presenter retryButton isVisible.
	self assert: (presenter status includesSubstring: 'no network').
	self deny: presenter startButton isEnabled.

	presenter failing: false.
	presenter retryButton click.

	self deny: presenter retryButton isVisible.
	self assert: presenter startButton isEnabled
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testBuildsOfAVersionNoMoreSelectedAreIgnored [

	presenter loadVersions.
	presenter delayBackground.
	presenter versionList selectItem: '9'.
	presenter versionList selectItem: '8'.

	presenter pendingBlocks second value.
	presenter pendingBlocks first value. "the builds of Pharo 9 come late"

	self assert: presenter session builds equals: (PhLImageFinderStub buildsForPharoVersion: '8')
]

{ #category : 'tests' }
PhLBisectionSetupPresenterTest >> testCannotStartWhileBuildsOfAnotherVersionAreFetched [

	presenter loadVersions.
	presenter delayBackground.

	presenter versionList selectItem: '9'.

	self deny: presenter startButton isEnabled.
	presenter lastGoodInput text: '14'.
	self deny: presenter startButton isEnabled
]
