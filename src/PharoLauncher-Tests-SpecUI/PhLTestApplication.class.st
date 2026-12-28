"
A spec application used for test purposes.
I can answer pre-arranged responses to UI requests.
"
Class {
	#name : 'PhLTestApplication',
	#superclass : 'PharoLauncherApplication',
	#instVars : [
		'requestAnswer',
		'requestAttributes',
		'text',
		'templateSourcesUpdateRequests',
		'whileAskingTemplateSourcesUpdate'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'confirmation' }
PhLTestApplication >> confirm [
	^ true
]

{ #category : 'accessing' }
PhLTestApplication >> error [
	^ requestAttributes at: #error
]

{ #category : 'testing' }
PhLTestApplication >> hasError [
	^ requestAttributes includesKey: #error
]

{ #category : 'testing' }
PhLTestApplication >> hasLaunchedNewImage [
	^ requestAttributes includesKey: #newImageCreated
]

{ #category : 'accessing' }
PhLTestApplication >> imageRepository [
	^ 	imageRepository ifNil: [ imageRepository := PhLTestImageRepository new ]
]

{ #category : 'accessing' }
PhLTestApplication >> imagesPresenter: aPhLImagesPresenter [
	imagesPresenter := aPhLImagesPresenter
]

{ #category : 'request' }
PhLTestApplication >> inform [
	"do nothing"
]

{ #category : 'initialization' }
PhLTestApplication >> initialize [ 

	requestAttributes := OrderedDictionary new.
]

{ #category : 'confirmation' }
PhLTestApplication >> label: aString [

	requestAttributes at: #label put: aString
]

{ #category : 'events' }
PhLTestApplication >> launchConfigurationEdited: aPhLLaunchConfiguration [ 
	
	imagesPresenter ifNotNil: [ super launchConfigurationEdited: aPhLLaunchConfiguration ]
]

{ #category : 'confirmation' }
PhLTestApplication >> message: aString [ 
	
	requestAttributes at: #message put: aString
]

{ #category : 'confirmation' }
PhLTestApplication >> newConfirm [
	
	requestAnswer := true
]

{ #category : 'confirmation' }
PhLTestApplication >> newConfirmation [
	^ PhLTestConfirmation new
]

{ #category : 'events' }
PhLTestApplication >> newImageCreated [

	requestAttributes at: #newImageCreated put: true.
	super newImageCreated
]

{ #category : 'confirmation' }
PhLTestApplication >> newInform [
	"polymorphism with spec app"
	
	self newInformation 
]

{ #category : 'confirmation' }
PhLTestApplication >> newInformation [
	"do nothing"
]

{ #category : 'request' }
PhLTestApplication >> newRequest [
	"do nothing"
]

{ #category : 'ui' }
PhLTestApplication >> openModalWithParent: aWindow [

	^ requestAnswer 
]

{ #category : 'confirmation' }
PhLTestApplication >> parentWindow: aWindow [

	requestAttributes at: #parentWindow put: aWindow
]

{ #category : 'ui' }
PhLTestApplication >> pushProgress: aString with: aFullBlockClosure [ 
	"do not display progress, only evaluate the block"
	aFullBlockClosure value: DummySystemProgressItem new
]

{ #category : 'request' }
PhLTestApplication >> request [
	^ requestAnswer
]

{ #category : 'accessing' }
PhLTestApplication >> requestAnswer: aString [
	requestAnswer := aString
]

{ #category : 'running' }
PhLTestApplication >> runUpdateChecker [
	"Do not check for updates over the network"
]

{ #category : 'accessing' }
PhLTestApplication >> scriptsDirectory [

	^ scriptsDirectory ifNil: [ scriptsDirectory := (FileSystem identifiableMemory: #ScriptsStore) root ]
]

{ #category : 'asserting' }
PhLTestApplication >> shouldUpdateTemplateSources [
	"Evaluate the block given with #whileAskingTemplateSourcesUpdateDo: once, as if it happened while the user is asked"

	templateSourcesUpdateRequests := self templateSourcesUpdateRequests + 1.
	whileAskingTemplateSourcesUpdate ifNotNil: [ :block |
		whileAskingTemplateSourcesUpdate := nil.
		block value ].
	^ false
]

{ #category : 'accessing' }
PhLTestApplication >> templateSourcesUpdateRequests [
	^ templateSourcesUpdateRequests ifNil: [ 0 ]
]

{ #category : 'configuring' }
PhLTestApplication >> whileAskingTemplateSourcesUpdateDo: aBlock [
	whileAskingTemplateSourcesUpdate := aBlock
]

{ #category : 'ui' }
PhLTestApplication >> showError: anError [

	requestAttributes at: #error put: anError
]

{ #category : 'running' }
PhLTestApplication >> startFull [
	"Do not replace the world of the running tests"
]

{ #category : 'accessing' }
PhLTestApplication >> templateRepository [
	^ 	templateRepository ifNil: [ templateRepository := PhLTemplateTestRepository new ] 
]

{ #category : 'accessing' }
PhLTestApplication >> text: aString [ 
	text := aString
]

{ #category : 'request' }
PhLTestApplication >> title: aString [ 
	
	requestAttributes at: #title put: aString
]

{ #category : 'request' }
PhLTestApplication >> validateAnswer: aBlockClosure [ 
	"do nothing"
]
