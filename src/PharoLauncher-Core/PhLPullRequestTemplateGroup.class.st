"
I am the images built by the Pharo CI for the open pull requests of Pharo.

I ask Jenkins for all the pull requests at once: their title, author and last builds. The most recent pull request is the first one.
Closed pull requests and the ones without any build are not shown.
"
Class {
	#name : 'PhLPullRequestTemplateGroup',
	#superclass : 'PhLAbstractTemplateGroup',
	#classVars : [
		'ShouldShow'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'settings' }
PhLPullRequestTemplateGroup class >> settingsOn: aBuilder [

	<systemsettings>
	<pharoLauncherSettings>
	(aBuilder setting: #shouldShowPullRequests)
		label: 'Show Pharo pull requests?';
		groupName: #pharoLauncher;
		target: self;
		getSelector: #shouldShow;
		setSelector: #shouldShow:;
		order: 58;
		description:
			'Propose the images built by the Pharo CI for the open pull requests of Pharo, when creating an image. These images run code that may not have been reviewed yet'
]

{ #category : 'settings' }
PhLPullRequestTemplateGroup class >> shouldShow [

	^ ShouldShow ifNil: [ ShouldShow := true ]
]

{ #category : 'settings' }
PhLPullRequestTemplateGroup class >> shouldShow: aBoolean [

	ShouldShow := aBoolean
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroup class >> url [

	^ 'https://ci.inria.fr/pharo-ci-jenkins2/job/Test%20pending%20pull%20request%20and%20branch%20Pipeline/view/change-requests'
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> action: aKey of: aJob [
	"Jenkins gives what it knows about a job as a list of actions, most of them empty"

	^ (aJob at: 'actions' ifAbsent: [ #(  ) ])
		  detect: [ :action | action isDictionary and: [ action includesKey: aKey ] ]
		  ifFound: [ :action | action at: aKey ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> buildOf: aJob [
	"The last build with an image for sure, else the last one: it has an image when only its tests failed"

	^ (aJob at: 'lastSuccessfulBuild' ifAbsent: [ nil ]) ifNil: [ aJob at: 'lastCompletedBuild' ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroup >> icon [

	^ self iconNamed: #remote
]

{ #category : 'testing' }
PhLPullRequestTemplateGroup >> isOpen: aJob [

	^ (aJob at: 'property' ifAbsent: [ #(  ) ]) noneSatisfy: [ :property |
		  | branch |
		  branch := property at: 'branch' ifAbsent: [ nil ].
		  branch isNotNil and: [ (branch at: '_class' ifAbsent: [ '' ]) endsWith: '$Dead' ] ]
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> jobs [

	| url stream |
	url := self class url asZnUrl / 'api' / 'json' ? ('tree' -> self jobsQuery).
	stream := PhLDownloadManager default downloadToPositionableStream: url mimeType: ZnMimeType applicationJson.
	^ (STONJSON fromStream: stream) at: 'jobs'
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> jobsQuery [

	^ 'jobs[name,url,lastSuccessfulBuild[number],lastCompletedBuild[number],property[branch[_class]],actions[objectDisplayName,contributorDisplayName]]'
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroup >> name [

	^ 'Pharo pull requests'
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> noteFor: aJob [
	"Tell the user when the image is not the one of the last build"

	| successful completed |
	successful := aJob at: 'lastSuccessfulBuild' ifAbsent: [ nil ].
	completed := aJob at: 'lastCompletedBuild' ifAbsent: [ nil ].
	successful ifNil: [ ^ 'failed build' ].
	^ (completed isNotNil and: [ (completed at: 'number') > (successful at: 'number') ]) ifTrue: [ 'not the last build' ]
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> numberOf: aJob [
	"Answer the number of the pull request, nil if the job is not the one of a pull request"

	| name |
	name := aJob at: 'name'.
	^ ((name beginsWith: 'PR-') and: [ (name allButFirst: 3) isNotEmpty and: [ (name allButFirst: 3) isAllDigits ] ]) ifTrue: [ (name allButFirst: 3) asInteger ]
]

{ #category : 'private' }
PhLPullRequestTemplateGroup >> templateOf: aJob [

	^ PhLPullRequestTemplate
		  number: (self numberOf: aJob)
		  title: ((self action: 'objectDisplayName' of: aJob) ifNil: [ aJob at: 'name' ])
		  author: (self action: 'contributorDisplayName' of: aJob)
		  buildUrl: (aJob at: 'url') , ((self buildOf: aJob) at: 'number') asString
		  note: (self noteFor: aJob)
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroup >> templatesAndGroups [

	| jobs |
	jobs := self jobs select: [ :job | (self numberOf: job) isNotNil and: [ (self isOpen: job) and: [ (self buildOf: job) isNotNil ] ] ].
	^ ((jobs collect: [ :job | self templateOf: job ]) sorted: #number descending) asOrderedCollection
]
