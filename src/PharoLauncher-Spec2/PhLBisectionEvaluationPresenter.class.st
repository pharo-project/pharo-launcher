"
I launch the builds of a bisection one after the other and ask the user whether they are good or bad, until the first bad build is found.

My model is a started session, see `PhLBisectionSession`.
"
Class {
	#name : 'PhLBisectionEvaluationPresenter',
	#superclass : 'SpPresenterWithModel',
	#traits : 'TPhLInteractionTrait',
	#classTraits : 'TPhLInteractionTrait classTrait',
	#instVars : [
		'titleLabel',
		'detailLabel',
		'goodButton',
		'badButton',
		'skipButton',
		'launchButton',
		'undoButton',
		'restartButton',
		'historyTable',
		'changesLink',
		'busy',
		'stopped',
		'restartBlock'
	],
	#category : 'PharoLauncher-Spec2-View',
	#package : 'PharoLauncher-Spec2',
	#tag : 'View'
}

{ #category : 'accessing' }
PhLBisectionEvaluationPresenter >> bisection [

	^ self session bisection
]

{ #category : 'private' }
PhLBisectionEvaluationPresenter >> answer: aSymbol [
	"Give the answer to the bisection and go on with the next build"

	(busy or: [ self bisection isDone ]) ifTrue: [ ^ self ].
	self bisection perform: aSymbol.
	self update.
	self bisection isDone ifFalse: [ self launch ]
]

{ #category : 'initialization' }
PhLBisectionEvaluationPresenter >> connectPresenters [

	goodButton action: [ self answer: #markGood ].
	badButton action: [ self answer: #markBad ].
	skipButton action: [ self answer: #skip ].
	launchButton action: [ self launch ].
	undoButton action: [ self undo ].
	restartButton action: [ restartBlock ifNotNil: #value ]
]

{ #category : 'layout' }
PhLBisectionEvaluationPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: titleLabel expand: false;
		  add: detailLabel expand: false;
		  add: changesLink expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: goodButton;
				   add: badButton;
				   add: skipButton;
				   add: launchButton;
				   yourself)
		  expand: false;
		  add: historyTable;
		  addLast: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: restartButton expand: false;
				   addLast: undoButton expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'private' }
PhLBisectionEvaluationPresenter >> doInUI: aBlock [
	"Let the window be displayed before the download of an image"

	self application defer: aBlock
]

{ #category : 'initialization' }
PhLBisectionEvaluationPresenter >> initialize [

	busy := false.
	stopped := false.
	super initialize
]

{ #category : 'initialization' }
PhLBisectionEvaluationPresenter >> initializePresenters [

	titleLabel := self newLabel.
	detailLabel := self newLabel.
	changesLink := self newLink.
	changesLink hide.
	goodButton := self newButton
		              label: 'Good';
		              icon: (self iconNamed: #smallOk);
		              help: 'The problem is not in this build';
		              yourself.
	badButton := self newButton
		             label: 'Bad';
		             icon: (self iconNamed: #smallCancel);
		             help: 'The problem is in this build';
		             yourself.
	skipButton := self newButton
		              label: 'Skip';
		              help: 'This build cannot be evaluated (e.g. it does not start): evaluate another one';
		              yourself.
	launchButton := self newButton
		                label: 'Launch again';
		                icon: (self iconNamed: #smallDoIt);
		                yourself.
	undoButton := self newButton
		              label: 'Undo';
		              help: 'Forget the last answer';
		              icon: (self iconNamed: #smallUndo);
		              yourself.
	restartButton := self newButton
		                 label: 'Change builds';
		                 help: 'Choose other good and bad builds';
		                 yourself.
	historyTable := self newTable
		                addColumn: (SpStringTableColumn title: 'Build' evaluated: [ :answer | answer key asString ]);
		                addColumn: (SpStringTableColumn title: 'Answer' evaluated: [ :answer | answer value asString ]);
		                yourself
]

{ #category : 'actions' }
PhLBisectionEvaluationPresenter >> launch [
	"Create the image of the current build if needed, and launch it"

	busy ifTrue: [ ^ self ].
	busy := true.
	self update.
	self doInUI: [
		[ self launchCurrentImage ] ensure: [
			busy := false.
			stopped ifFalse: [ self update ] ] ]
]

{ #category : 'private' }
PhLBisectionEvaluationPresenter >> launchCurrentImage [

	[ PhLCurrentContext use: self during: [
		  stopped ifTrue: [ ^ self ].
		  self session currentImage.
		  "The window may be closed during the download"
		  stopped ifFalse: [ self session launchCurrentImage ] ] ]
		on: PhLError
		do: [ :error | self showError: error ]
]

{ #category : 'accessing' }
PhLBisectionEvaluationPresenter >> progressDescription [

	^ 'Last good build: {1}. First bad build: {2}. At most {3} to evaluate.' format: {
			  self bisection lastGood.
			  self bisection firstBad.
			  (self bisection remainingSteps = 1
				   ifTrue: [ '1 build' ]
				   ifFalse: [ self bisection remainingSteps asString , ' builds' ]) }
]

{ #category : 'accessing' }
PhLBisectionEvaluationPresenter >> question [

	busy ifTrue: [ ^ 'Launching build {1} of Pharo {2}...' format: { self bisection current. self session pharoVersion } ].
	^ 'Is build {1} of Pharo {2} good or bad?' format: { self bisection current. self session pharoVersion }
]

{ #category : 'accessing' }
PhLBisectionEvaluationPresenter >> result [

	| suspects |
	suspects := self bisection suspects.
	^ suspects size = 1
		  ifTrue: [ 'Build {1} of Pharo {2} is the first bad build.' format: { self bisection firstBad. self session pharoVersion } ]
		  ifFalse: [ 'The first bad build of Pharo {1} is one of {2} (builds were skipped).' format: {
					  self session pharoVersion.
					  (', ' join: (suspects collect: [ :each | each asString ])) } ]
]

{ #category : 'accessing' }
PhLBisectionEvaluationPresenter >> session [

	^ self model
]

{ #category : 'private' }
PhLBisectionEvaluationPresenter >> showError: anError [

	self application showError: anError
]

{ #category : 'actions' }
PhLBisectionEvaluationPresenter >> stop [
	"The user leaves: do not launch the image being downloaded"

	stopped := true
]

{ #category : 'actions' }
PhLBisectionEvaluationPresenter >> undo [

	(busy or: [ self bisection canUndo not ]) ifTrue: [ ^ self ].
	self bisection undo.
	self update
]

{ #category : 'updating' }
PhLBisectionEvaluationPresenter >> modelChanged [

	self session ifNotNil: [ self update ]
]

{ #category : 'updating' }
PhLBisectionEvaluationPresenter >> update [

	| isDone |
	isDone := self bisection isDone.
	titleLabel label: (isDone ifTrue: [ self result ] ifFalse: [ self question ]).
	detailLabel label: (isDone
			 ifTrue: [ 'Last good build: {1}.' format: { self bisection lastGood } ]
			 ifFalse: [ self progressDescription ]).
	{ goodButton. badButton. skipButton. launchButton } do: [ :each | each enabled: (isDone or: [ busy ]) not ].
	undoButton enabled: (self bisection canUndo and: [ busy not ]).
	restartButton enabled: busy not.
	historyTable items: self bisection answers reversed.
	self updateChangesLink
]

{ #category : 'updating' }
PhLBisectionEvaluationPresenter >> updateChangesLink [

	self bisection isDone ifFalse: [ ^ changesLink hide ].
	changesLink
		label: 'Pharo changes since the last good build';
		url: self session changesUrl;
		show
]

{ #category : 'events' }
PhLBisectionEvaluationPresenter >> whenRestartDo: aBlock [
	"aBlock is evaluated when the user wants to choose other builds"

	restartBlock := aBlock
]
