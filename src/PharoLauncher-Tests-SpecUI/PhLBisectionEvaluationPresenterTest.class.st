"
I test the evaluation of the builds of a bisection, with the builds known by `PhLImageFinderStub`.
"
Class {
	#name : 'PhLBisectionEvaluationPresenterTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter',
		'session'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLBisectionEvaluationPresenterTest >> setUp [

	super setUp.
	session := PhLTestBisectionSession imageFinder: (PhLImageFinderStub pharoVersion: '10' build: nil).
	session imageRepository: PhLBisectionTestImageRepository new.
	session from: 12 to: 16.
	presenter := PhLTestBisectionEvaluationPresenter newApplication: PharoLauncherApplication new model: session
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testAsksAboutTheCurrentBuild [

	self assert: presenter title equals: 'Is build 15 of Pharo 10 good or bad?'.
	self assert: presenter detail equals: 'Last good build: 12. First bad build: 16. At most 2 builds to evaluate.'
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testLaunch [

	presenter launch.

	self assert: session launchedBuilds asArray equals: #( 15 ).
	self assert: session images size equals: 1
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testLaunchAgain [

	presenter launch.
	presenter launchButton click.

	self assert: session launchedBuilds asArray equals: #( 15 15 ).
	self assert: session images size equals: 1
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testNextBuildIsLaunchedAfterAnAnswer [

	presenter badButton click.

	self assert: session launchedBuilds asArray equals: #( 14 ).
	self assert: presenter title equals: 'Is build 14 of Pharo 10 good or bad?'
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testResult [

	presenter badButton click.
	presenter goodButton click.

	self assert: presenter title equals: 'Build 15 of Pharo 10 is the first bad build.'.
	self assert: presenter detail equals: 'Last good build: 14.'.
	self assert: presenter changesLink isVisible.
	self assert: session launchedBuilds asArray equals: #( 14 )
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testResultWhenBuildsWereSkipped [

	presenter skipButton click. "15"
	presenter goodButton click. "14"

	self assert: presenter title equals: 'The first bad build of Pharo 10 is one of 15, 16 (builds were skipped).'
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testCannotAnswerWhenDone [

	presenter goodButton click.

	{ presenter goodButton. presenter badButton. presenter skipButton. presenter launchButton } do: [ :each | self deny: each isEnabled ].
	self assert: presenter undoButton isEnabled
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testUndo [

	self deny: presenter undoButton isEnabled.
	presenter goodButton click.

	presenter undoButton click.

	self assert: presenter title equals: 'Is build 15 of Pharo 10 good or bad?'.
	self assert: presenter goodButton isEnabled.
	self deny: presenter undoButton isEnabled.
	self deny: presenter changesLink isVisible.
	self assertEmpty: session launchedBuilds
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testHistoryShowsTheLastAnswerFirst [

	presenter skipButton click.
	presenter goodButton click.

	self assert: (presenter historyTable items collect: [ :each | each key ]) asArray equals: #( 14 15 ).
	self assert: (presenter historyTable items collect: [ :each | each value ]) asArray equals: #( good skipped )
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testCannotAnswerWhileLaunching [

	presenter delayUI.
	presenter launch.

	self assert: presenter title equals: 'Launching build 15 of Pharo 10...'.
	{ presenter goodButton. presenter badButton. presenter skipButton. presenter launchButton. presenter undoButton. presenter restartButton } do: [ :each | self deny: each isEnabled ].
	presenter pendingBlocks first value.
	self assert: presenter goodButton isEnabled
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testErrorWhenImageCannotBeCreated [

	session imageRepository failNextExtraction.
	presenter launch.

	self assert: presenter errors size equals: 1.
	self assertEmpty: session launchedBuilds.
	self assert: presenter skipButton isEnabled.

	presenter launchButton click.
	self assert: session launchedBuilds asArray equals: #( 15 )
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testImageIsNotLaunchedWhenStopped [

	presenter delayUI.
	presenter launch.
	presenter stop.

	presenter pendingBlocks first value.

	self assertEmpty: session launchedBuilds
]

{ #category : 'tests' }
PhLBisectionEvaluationPresenterTest >> testRestart [

	| restarted |
	restarted := false.
	presenter whenRestartDo: [ restarted := true ].

	presenter restartButton click.

	self assert: restarted
]
