"
I am the window to find the first Pharo build with a problem. I show the setup of the bisection first (see `PhLBisectionSetupPresenter`).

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
		'session'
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
	"The Pharo version of the image is proposed first"

	self setup preferredVersion: (aPhLImage pharoVersion ifNotNil: [ :version | version asString allButLast "remove the minor version" ])
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initialExtent [

	^ 700 @ 350
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initializePresenters [

	self addStyle: 'launcher'.
	setup := self newSetup.
	setup whenStartDo: [ :aSession | self startBisection: aSession ]
]

{ #category : 'initialization' }
PhLBisectionPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Pharo Launcher - Find the first bad build';
		initialExtent: self initialExtent;
		centered.
	aWindowPresenter whenOpenedDo: [ setup loadVersions ]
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

	session := aBisectionSession
]
