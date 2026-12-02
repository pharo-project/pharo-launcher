"
A bisection window with a setup that does not use the network.
"
Class {
	#name : 'PhLTestBisectionPresenter',
	#superclass : 'PhLBisectionPresenter',
	#instVars : [
		'confirmations',
		'deletionAnswer',
		'testRepository'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'initialization' }
PhLTestBisectionPresenter >> newSetup [

	^ (self instantiate: PhLTestBisectionSetupPresenter)
		  imageFinderClass: PhLImageFinderStub;
		  yourself
]

{ #category : 'initialization' }
PhLTestBisectionPresenter >> newEvaluation [

	session imageRepository: self testRepository.
	^ self instantiate: PhLTestBisectionEvaluationPresenter on: session
]

{ #category : 'accessing' }
PhLTestBisectionPresenter >> testRepository [

	^ testRepository ifNil: [ testRepository := PhLBisectionTestImageRepository new ]
]

{ #category : 'private' }
PhLTestBisectionPresenter >> newCloseConfirmation [

	confirmations := self confirmations + 1.
	^ PhLTestConfirmation new
		  answer: deletionAnswer;
		  yourself
]

{ #category : 'accessing' }
PhLTestBisectionPresenter >> confirmations [

	^ confirmations ifNil: [ 0 ]
]

{ #category : 'configuring' }
PhLTestBisectionPresenter >> deletionAnswer: aBoolean [

	deletionAnswer := aBoolean
]
