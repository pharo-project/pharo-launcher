"
A bisection evaluation that does not wait for the user interface, and remembers errors.
"
Class {
	#name : 'PhLTestBisectionEvaluationPresenter',
	#superclass : 'PhLBisectionEvaluationPresenter',
	#instVars : [
		'errors',
		'pendingBlocks'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'private' }
PhLTestBisectionEvaluationPresenter >> doInUI: aBlock [

	pendingBlocks
		ifNil: [ aBlock value ]
		ifNotNil: [ pendingBlocks add: aBlock ]
]

{ #category : 'configuring' }
PhLTestBisectionEvaluationPresenter >> delayUI [

	pendingBlocks := OrderedCollection new
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> pendingBlocks [

	^ pendingBlocks
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> errors [

	^ errors ifNil: [ errors := OrderedCollection new ]
]

{ #category : 'private' }
PhLTestBisectionEvaluationPresenter >> showError: anError [

	self errors add: anError
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> goodButton [

	^ goodButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> badButton [

	^ badButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> skipButton [

	^ skipButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> launchButton [

	^ launchButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> undoButton [

	^ undoButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> restartButton [

	^ restartButton
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> historyTable [

	^ historyTable
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> changesLink [

	^ changesLink
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> title [

	^ titleLabel label
]

{ #category : 'accessing' }
PhLTestBisectionEvaluationPresenter >> detail [

	^ detailLabel label
]
