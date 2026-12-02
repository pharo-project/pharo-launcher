"
I allow to choose where to start a bisection of Pharo images: the Pharo version, the last build known to be good and the first build known to be bad.

I fetch the Pharo versions and their builds in background. When the user starts the bisection, I evaluate my start block with the started session (see `PhLBisectionSession`).
"
Class {
	#name : 'PhLBisectionSetupPresenter',
	#superclass : 'SpPresenter',
	#traits : 'TPhLInteractionTrait',
	#classTraits : 'TPhLInteractionTrait classTrait',
	#instVars : [
		'imageFinderClass',
		'versionList',
		'lastGoodInput',
		'firstBadInput',
		'scriptList',
		'statusLabel',
		'retryButton',
		'startButton',
		'preferredVersion',
		'session',
		'startBlock'
	],
	#category : 'PharoLauncher-Spec2-View',
	#package : 'PharoLauncher-Spec2',
	#tag : 'View'
}

{ #category : 'private' }
PhLBisectionSetupPresenter >> buildFrom: aString [
	"Answer the build number the user typed, nil if it is not a number"

	| text |
	text := aString asString trimBoth.
	^ (text isNotEmpty and: [ text isAllDigits ]) ifTrue: [ text asInteger ]
]

{ #category : 'initialization' }
PhLBisectionSetupPresenter >> connectPresenters [

	versionList whenSelectedItemChangedDo: [ :version | version ifNotNil: [ self loadBuildsOf: version ] ].
	lastGoodInput whenTextChangedDo: [ self update ].
	firstBadInput whenTextChangedDo: [ self update ]
]

{ #category : 'layout' }
PhLBisectionSetupPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: 'Find the first Pharo build with a problem, by evaluating builds between a good one and a bad one.' expand: false;
		  add: (SpGridLayout build: [ :builder |
				   builder
					   beRowNotHomogeneous;
					   beColumnNotHomogeneous;
					   borderWidth: 0;
					   column: 1 withConstraints: [ :c | c hAlignEnd ];
					   column: 2 withConstraints: [ :c | c beExpand ];
					   add: 'Pharo version:'; add: versionList; nextRow;
					   add: 'Last good build:'; add: lastGoodInput; nextRow;
					   add: 'First bad build:'; add: firstBadInput; nextRow;
					   add: 'Initialization script:'; add: scriptList ]);
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: statusLabel;
				   add: retryButton expand: false;
				   yourself)
		  expand: false;
		  addLast: (SpBoxLayout newLeftToRight
				   addLast: startButton expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> doInBackground: aBlock [
	"Downloads must not block the user interface"

	[ aBlock value ] fork
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> doInUI: aBlock [

	self application defer: aBlock
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> enableInputs: aBoolean [

	lastGoodInput enabled: aBoolean.
	firstBadInput enabled: aBoolean
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> fetch: aBlock thenDo: uiBlock retry: retryBlock [
	"Evaluate aBlock in background, then uiBlock with the result in the UI. If the download fails, propose to evaluate retryBlock"

	retryButton hide.
	self doInBackground: [
		[
		| result |
		result := aBlock value.
		self doInUI: [ uiBlock value: result ] ]
			on: PhLDownloadError
			do: [ :error | | description |
				description := error longDescription.
				self doInUI: [ self showError: description retry: retryBlock ] ] ]
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> firstBadBuild [

	^ self buildFrom: firstBadInput text
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> imageFinderClass [

	^ imageFinderClass ifNil: [ PhLImageFinder ]
]

{ #category : 'configuring' }
PhLBisectionSetupPresenter >> imageFinderClass: aClass [

	imageFinderClass := aClass
]

{ #category : 'initialization' }
PhLBisectionSetupPresenter >> initializePresenters [

	versionList := self newDropList
		               display: [ :version | 'Pharo ' , version ];
		               yourself.
	lastGoodInput := self newTextInput.
	firstBadInput := self newTextInput.
	scriptList := self newDropList
		              display: [ :script | script basename ];
		              items: self application initializationScripts;
		              yourself.
	statusLabel := self newLabel.
	retryButton := self newButton
		               label: 'Retry';
		               hide;
		               yourself.
	startButton := self newButton
		               label: 'Start';
		               icon: (self iconNamed: #smallDoIt);
		               action: [ self start ];
		               disable;
		               yourself.
	self enableInputs: false
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> lastGoodBuild [

	^ self buildFrom: lastGoodInput text
]

{ #category : 'actions' }
PhLBisectionSetupPresenter >> loadBuildsOf: aVersion [

	| newSession |
	session := nil.
	self enableInputs: false.
	startButton disable.
	statusLabel label: ('Fetching the builds of Pharo {1}...' format: { aVersion }).
	newSession := self newSessionOn: (self imageFinderClass pharoVersion: aVersion build: nil).
	self
		fetch: [ newSession builds. newSession ]
		thenDo: [ :loadedSession |
			"The user may have selected another version in the meantime"
			versionList selectedItem = aVersion ifTrue: [ self session: loadedSession ] ]
		retry: [ self loadBuildsOf: aVersion ]
]

{ #category : 'actions' }
PhLBisectionSetupPresenter >> loadVersions [

	statusLabel label: 'Fetching the Pharo versions...'.
	self
		fetch: [ self imageFinderClass availablePharoVersions ]
		thenDo: [ :versions | self versions: versions ]
		retry: [ self loadVersions ]
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> numberOfSteps [

	^ (PhLImageBisection on: session builds from: self lastGoodBuild to: self firstBadBuild) remainingSteps
]

{ #category : 'configuring' }
PhLBisectionSetupPresenter >> preferredVersion: aStringOrNil [
	"The Pharo version to select first, if it is available (e.g. '14'). The latest one is selected otherwise"

	preferredVersion := aStringOrNil
]

{ #category : 'validation' }
PhLBisectionSetupPresenter >> problem [
	"Answer the description of what prevents to start, nil if there is no problem"

	{ lastGoodInput. firstBadInput } do: [ :input |
		| build |
		build := self buildFrom: input text.
		build ifNil: [ ^ 'Please provide build numbers.' ].
		(session builds includes: build) ifFalse: [
			^ 'There is no build {1}: builds are between {2} and {3}.' format: {
					  build.
					  session builds first.
					  session builds last } ] ].
	self lastGoodBuild < self firstBadBuild ifFalse: [ ^ 'The last good build must be before the first bad one.' ].
	self numberOfSteps = 0 ifTrue: [
		^ 'There is no build in between: build {1} is the first bad one.' format: { self firstBadBuild } ].
	^ nil
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> session [
	"Answer the session on the selected Pharo version, nil until its builds are known"

	^ session
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> session: aBisectionSession [

	session := aBisectionSession.
	session builds ifEmpty: [
		session := nil.
		^ statusLabel label: 'There is no build for this Pharo version.' ].
	self enableInputs: true.
	lastGoodInput text: session builds first asString.
	firstBadInput text: session builds last asString.
	self update
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> showError: aString retry: aBlock [

	statusLabel label: aString.
	retryButton
		action: aBlock;
		show
]

{ #category : 'actions' }
PhLBisectionSetupPresenter >> start [

	session ifNil: [ ^ self ].
	self problem ifNotNil: [ ^ self update ].
	session initializationScript: (scriptList selectedItem ifNotNil: [ :script | script asFileReference ]).
	session from: self lastGoodBuild to: self firstBadBuild.
	startBlock ifNotNil: [ startBlock value: session ]
]

{ #category : 'accessing' }
PhLBisectionSetupPresenter >> status [

	^ statusLabel label
]

{ #category : 'updating' }
PhLBisectionSetupPresenter >> update [

	| problem |
	session ifNil: [ ^ self ].
	problem := self problem.
	startButton enabled: problem isNil.
	statusLabel label: (problem ifNil: [ self workDescription ])
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> versions: someVersions [

	versionList items: someVersions.
	versionList selectItem: ((someVersions includes: preferredVersion)
			 ifTrue: [ preferredVersion ]
			 ifFalse: [ someVersions first ])
]

{ #category : 'events' }
PhLBisectionSetupPresenter >> whenStartDo: aBlock [
	"aBlock is evaluated with the started session"

	startBlock := aBlock
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> workDescription [

	| builds steps |
	builds := (session builds indexOf: self firstBadBuild) - (session builds indexOf: self lastGoodBuild) - 1.
	steps := self numberOfSteps.
	^ '{1} to search: at most {2} to evaluate.' format: {
			  (self pluralize: builds).
			  (self pluralize: steps) }
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> pluralize: aNumber [

	^ aNumber = 1
		  ifTrue: [ '1 build' ]
		  ifFalse: [ aNumber asString , ' builds' ]
]

{ #category : 'private' }
PhLBisectionSetupPresenter >> newSessionOn: anImageFinder [

	^ PhLBisectionSession imageFinder: anImageFinder
]
