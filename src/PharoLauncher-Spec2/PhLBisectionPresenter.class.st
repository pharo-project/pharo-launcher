"
I am the window to find the first Pharo build with a problem. I show the setup of the bisection first (see `PhLBisectionSetupPresenter`), then the evaluation of the builds (see `PhLBisectionEvaluationPresenter`).
When I am closed, I propose to delete the images created for the bisection.

To open me:
	self example
"
Class {
	#name : 'PhLBisectionPresenter',
	#superclass : 'SpPresenter',
	#traits : 'TPhLInteractionTrait',
	#classTraits : 'TPhLInteractionTrait classTrait',
	#instVars : [
		'setup',
		'evaluation',
		'session',
		'sessions'
	],
	#category : 'PharoLauncher-Spec2-View',
	#package : 'PharoLauncher-Spec2',
	#tag : 'View'
}

{ #category : 'example' }
PhLBisectionPresenter class >> example [
	^ (self newApplication: PharoLauncherApplication new) open
]

{ #category : 'layout' }
PhLBisectionPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: setup;
		  yourself
]

{ #category : 'configuring' }
PhLBisectionPresenter >> image: aPhLImage [
	"The Pharo version of the image is proposed first, if it is known"

	| version |
	version := aPhLImage pharoVersion asString.
	version ifEmpty: [ ^ self ].
	self setup preferredVersion: version allButLast "remove the minor version"
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initialExtent [

	^ 700 @ 400
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initializePresenters [

	self addStyle: 'launcher'.
	sessions := IdentitySet new.
	setup := self newSetup.
	setup whenStartDo: [ :aSession | self startBisection: aSession ]
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Pharo Launcher - Find the first bad build';
		initialExtent: self initialExtent;
		centered.
	aWindowPresenter
		whenOpenedDo: [ setup loadVersions ];
		whenClosedDo: [ self closed ]
]

{ #category : 'initialization' }
PhLBisectionPresenter >> newSetup [

	^ self instantiate: PhLBisectionSetupPresenter
]

{ #category : 'accessing' }
PhLBisectionPresenter >> session [
	"Answer the started session, nil until the user starts the bisection"

	^ session
]

{ #category : 'accessing' }
PhLBisectionPresenter >> setup [

	^ setup
]

{ #category : 'actions' }
PhLBisectionPresenter >> startBisection: aBisectionSession [

	session := aBisectionSession.
	sessions add: session. "the same one if the user only changed the builds"
	evaluation := self newEvaluation.
	evaluation whenRestartDo: [ self showSetup ].
	self layout replace: setup with: evaluation.
	evaluation launch
]

{ #category : 'events' }
PhLBisectionPresenter >> closed [

	evaluation ifNotNil: [ evaluation stop ].
	(self images isEmpty or: [ self shouldDeleteImages ]) ifFalse: [ ^ self ].
	[ sessions do: [ :each | each cleanUp ] ]
		on: FileException
		do: [ :error | self showDeletionError: error ]
]

{ #category : 'accessing' }
PhLBisectionPresenter >> evaluation [

	^ evaluation
]

{ #category : 'accessing' }
PhLBisectionPresenter >> images [
	"Answer the images created for the bisections"

	^ sessions flatCollect: [ :each | each images ] as: OrderedCollection
]

{ #category : 'initialization' }
PhLBisectionPresenter >> newEvaluation [

	^ self instantiate: PhLBisectionEvaluationPresenter on: session
]

{ #category : 'private' }
PhLBisectionPresenter >> newCloseConfirmation [
	"My window is closed: it cannot be the parent of the dialog"

	^ ITConfirmation new
		  application: self application;
		  parentWindow: self application topWindow;
		  yourself
]

{ #category : 'private' }
PhLBisectionPresenter >> shouldDeleteImages [

	^ self newCloseConfirmation
		  title: 'Delete images?';
		  message: ('Delete the {1} created to find the first bad build? Quit them first if they are still open.' format: {
					   (self images size = 1 ifTrue: [ 'image' ] ifFalse: [ self images size asString , ' images' ]) });
		  confirm
]

{ #category : 'private' }
PhLBisectionPresenter >> showDeletionError: anError [
	"E.g. Windows does not delete the files of a running image"

	ITInformation new
		application: self application;
		parentWindow: self application topWindow;
		title: 'Images not deleted';
		message: ('Some images could not be deleted: {1}' format: { anError messageText });
		inform
]

{ #category : 'actions' }
PhLBisectionPresenter >> showSetup [
	"Let the user choose other builds. Created images are kept: they may be evaluated again"

	self layout replace: evaluation with: setup.
	evaluation := nil
]
