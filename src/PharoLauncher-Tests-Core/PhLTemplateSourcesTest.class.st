Class {
	#name : 'PhLTemplateSourcesTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'sourcesFile',
		'defaultPharoLauncherApp',
		'pharoTemplateSourcesUrlBackup'
	],
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'running' }
PhLTemplateSourcesTest >> setUp [
	super setUp.
	sourcesFile := FileSystem memory / 'templates-sources.test'.
	pharoTemplateSourcesUrlBackup := PhLPharoTemplateSources sourcesUrl.
	"Avoid blocking modal dialogs when a source update is available"
	defaultPharoLauncherApp := PharoLauncherApplication default.
	PharoLauncherApplication default: PhLTestApplication new.
]

{ #category : 'helpers' }
PhLTemplateSourcesTest >> sourceNames [

	^ (self sources collect: [ :each | each name ]) asArray
]

{ #category : 'helpers' }
PhLTemplateSourcesTest >> sources [

	^ (PhLTemplateSources withFile: sourcesFile) sources
]

{ #category : 'running' }
PhLTemplateSourcesTest >> tearDown [ 
	PhLPharoTemplateSources basicSourcesUrl: pharoTemplateSourcesUrlBackup.
	PharoLauncherApplication default: defaultPharoLauncherApp.
	super tearDown 
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testAlmostIdenticalTemplateSourcesAreDifferent [
	| templatesSources1 templatesSources2 |
	templatesSources1 := (PhLPharoTemplateSources withTemplateList: PhLUserTemplateSources exampleSources) sources.
	templatesSources2 := (PhLPharoTemplateSources withTemplateList: PhLUserTemplateSources exampleSources) sources.
	templatesSources2 last templates first name: 'changed'.

	self deny: templatesSources1 equals: templatesSources2
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCanCreateInstanceFromAListOfTemplateSource [
	| tplSources sources |
	
	tplSources := PhLTemplateSources withTemplateList: { PhLTemplateSourceFactory urlGroup }.
	sources := tplSources sources.
	
	self 
		assert: sources size
		equals: 1
	
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCanFetchSourcesFileWhenAbsent [
	self deny: sourcesFile exists.
	
	(PhLPharoTemplateSources withFile: sourcesFile) ensureSourcesFile. 
	
	self assert: sourcesFile exists
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCanForceTemplateSourcesUpdateWhenSourcesAlreadySet [
	| templateSources downloadedSourcesFile expectedSources |
	sourcesFile ensureCreateFile.
	templateSources := PhLPharoTemplateSources withFile: sourcesFile. 
	downloadedSourcesFile := sourcesFile copyWithPath: templateSources downloadedSourcesFile path.
	downloadedSourcesFile  writeStreamDo: [ :stream | stream nextPutAll: '''downloaded sources''' ].
	expectedSources := OrderedCollection with: PhLTemplateSourceFactory httpListingGroup.
	
	self assert: templateSources sources equals: #().

	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: (STON toStringPretty: expectedSources).
		templateSources forceTemplateSourcesUpdate ].
	
	self assert: templateSources sources equals: expectedSources
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCanGenerateExampleOfUserSources [

	PhLTemplateSources useLauncherCoreDir: FileSystem memory root during: [
		| sources |
		PhLUserTemplateSources generateExampleFile.

		sources := PhLUserTemplateSources fromFile sources.
		self assert: sources asArray equals: PhLUserTemplateSources exampleSources.
		self assert: (sources allSatisfy: [ :each | each isSupportedGroup ]).
		self
			assert: (PhLTemplateGroupsBuilder buildFrom: PhLUserTemplateSources fromFile) size
			equals: sources size ]
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCheckForUpdatesDoesNotShowTheDownloadOfSources [
	"The check runs in the background: the user did not ask for this download"

	| runner |
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: (STON toString: true) ].
	runner := PhLRecordingProgressRunner new.

	ZnClientTest new withServerDo: [ :server |
		server onRequestRespond: [ :request | ZnResponse ok: (ZnEntity text: (STON toString: true)) ].
		PhLPharoTemplateSources basicSourcesUrl: server localUrl.

		ITProgressRunner use: runner during: [ (PhLPharoTemplateSources withFile: sourcesFile) checkForUpdates ] ].

	self assertEmpty: runner titles
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCheckForUpdatesDoesNotShowTheFirstDownloadOfSources [
	"No sources file yet: the check fetches it, still in the background"

	| runner |
	runner := PhLRecordingProgressRunner new.

	ZnClientTest new withServerDo: [ :server |
		server onRequestRespond: [ :request | ZnResponse ok: (ZnEntity text: (STON toString: true)) ].
		PhLPharoTemplateSources basicSourcesUrl: server localUrl.

		ITProgressRunner use: runner during: [ (PhLPharoTemplateSources withFile: sourcesFile) checkForUpdates ] ].

	self assert: sourcesFile exists.
	self assertEmpty: runner titles
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCompleteEntriesOfATruncatedFileAreRead [

	self writeSources: '[
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''first''
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''last''
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#na'.

	self assert: self sourceNames equals: #( 'first' 'last' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testDownloadedEntriesOfUnknownClassesAreIgnored [
	| sources |
	sources := PhLPharoTemplateSources withFile: sourcesFile.
	sources downloadedSourcesFile writeStreamDo: [ :stream |
		stream nextPutAll: '[
	FutureSource {
		#type : #Future,
		#list : [ 1, 2 ]
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''first''
	}
]' ].

	self
		assert: (sources downloadedSources collect: [ :each | each name ]) asArray
		equals: #( 'first' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testDownloadedSourcesThatCannotBeReadAreNotProposedAsAnUpdate [
	"E.g. the login page of a network"
	| sources |
	sources := PhLPharoTemplateSources withFile: sourcesFile.
	sources downloadedSourcesFile writeStreamDo: [ :stream | stream nextPutAll: '<html>[]</html>' ].

	self should: [ sources downloadedSources ] raise: STONReaderError
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testEntriesOfUnknownClassesAreIgnored [

	self writeSources: '[
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''first''
	},
	FutureSource {
		#type : #Future,
		#list : [ 1, 2 ]
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''last''
	}
]'.

	self assert: self sourceNames equals: #( 'first' 'last' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testEntriesThatCannotBeReadAreIgnored [

	self writeSources: 'OrderedCollection [
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''first'',
		#templates : [
			PhLTemplateSource {
				#type : #URL,
				#name : ''template''
			}
		]
	},
	FutureSource [ 1, 2, 3 ],
	PhLTemplateSource {
		#type : #URLGroup,,
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''with ], } and \'' inside''
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''last''
	}
]'.

	self assert: self sourceNames equals: #( 'first' 'with ], } and '' inside' 'last' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testFailingForcedUpdateKeepsSourcesFile [
	"Without network, the sources already there must not be lost"

	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: 'current sources' ].
	PhLPharoTemplateSources basicSourcesUrl: 'http://localhost:1/sources.list'.

	self
		should: [ (PhLPharoTemplateSources withFile: sourcesFile) forceTemplateSourcesUpdate ]
		raise: PhLDownloadError.
	self assert: sourcesFile contents equals: 'current sources'
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testFetchFailureWhenSourcesFileAbsentSignalsDownloadError [

	PhLPharoTemplateSources basicSourcesUrl: 'http://localhost:1/sources.list'.

	self
		should: [ (PhLPharoTemplateSources withFile: sourcesFile) ensureSourcesFile ]
		raise: PhLDownloadError.
	self deny: sourcesFile exists
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testGenerateExampleDoesNotOverwriteUserSources [

	PhLTemplateSources useLauncherCoreDir: FileSystem memory root during: [
		PhLUserTemplateSources sourcesFile writeStreamDo: [ :stream | stream nextPutAll: '[]' ].

		self should: [ PhLUserTemplateSources generateExampleFile ] raise: Error.

		self assert: PhLUserTemplateSources sourcesFile contents equals: '[]' ]
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testGivenUserSourcesFileAbsentWhenAskingUserSourcesThenGetEmptyCollection [
	| sources |
	self deny: sourcesFile exists.

	sources := (PhLUserTemplateSources withFile: sourcesFile) sources.

	self assertEmpty: sources
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testGivenUserSourcesFileWithErrorsWhenAskingUserSourcesThenGetEmptyCollection [
	| sources |
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: 'foobar' ].

	sources := (PhLTemplateSources withFile: sourcesFile) sources.

	self assertEmpty: sources
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testGivenUserSourcesFileWithReferencesToUnknownVariablesWhenAskingUserSourcesThenGetEmptyCollection [
	| sources |
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: '[PhLHTTPListingTemplateGroup{#nonexistingiv:''http://foo.org'',#name:''foo''}]' ].

	self shouldnt: [ sources := (PhLTemplateSources withFile: sourcesFile) sources ] raise: InstanceVariableNotFound.

	self assertEmpty: sources
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testIdenticalTemplateSourcesAreEquals [
	| templatesSources1 templatesSources2 |
	templatesSources1 := (PhLTemplateSources withTemplateList: PhLUserTemplateSources exampleSources) sources.
	templatesSources2 := (PhLTemplateSources withTemplateList: PhLUserTemplateSources exampleSources) sources.
	
	self 
		assert: templatesSources1
		equals: templatesSources2
	
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testNoUpdateNotifiedWhenDownloadedSourcesIsSameAsSources [
	| nbNotifications sources subscription |
	
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: (STON toString: true) ].
	nbNotifications := 0.
	subscription := PhLTemplateSourcesAnnouncer default
		when: PhLTemplateSourcesUpdateAvailable do: [ nbNotifications := nbNotifications + 1 ] for: self.

	ZnClientTest new
		withServerDo: [ :server | 
			server onRequestRespond: [ :request | ZnResponse ok: (ZnEntity text: (STON toString: true)) ].

			sources := PhLPharoTemplateSources withFile: sourcesFile.
			PhLPharoTemplateSources basicSourcesUrl: server localUrl.

			sources checkForUpdates ].

	PhLTemplateSourcesAnnouncer default removeSubscription: subscription.
 	self assert: nbNotifications equals: 0
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testNoUpdateNotifiedWhenDownloadedSourcesFileIsLocked [
	| nbNotifications sources subscription |
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: (STON toString: true) ].
	sources := PhLPharoTemplateSources withFile: sourcesFile.
	"Another Pharo Launcher is downloading the sources"
	sources downloadedSourcesFileLockFile writeStreamDo: [ :stream | stream nextPutAll: DateAndTime now asString ].
	nbNotifications := 0.
	subscription := PhLTemplateSourcesAnnouncer default
		when: PhLTemplateSourcesUpdateAvailable do: [ nbNotifications := nbNotifications + 1 ] for: self.

	sources checkForUpdates.

	PhLTemplateSourcesAnnouncer default removeSubscription: subscription.
	self assert: nbNotifications equals: 0
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testSourcesFileNotFetchIfPresentWhenCallingEnsureSourcesFile [
	sourcesFile ensureCreateFile.	
	
	(PhLPharoTemplateSources withFile: sourcesFile) ensureSourcesFile. 
	
	self 
		assert: sourcesFile parent children size
		equals: 1
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testSourcesFileNotUpdatedWhenDownloadedSourcesFileIsAbsent [
	| sources sourcesFileModificationTime |
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: 'foobar' ].
	sourcesFileModificationTime := sourcesFile modificationTime.

	sources := PhLPharoTemplateSources withFile: sourcesFile.
	sources downloadedSourcesFile ensureDelete.
	
	sources updateSourcesFile.
	
	self 
		assert: sources file modificationTime 
		equals: sourcesFileModificationTime
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testSourcesFileUpdateAvailableIsNotifiedWhenDownloadedSourcesDifferentFromSources [
	| nbNotifications sources subscription |
	
	nbNotifications := 0.
	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: (STON toString: true) ].
	subscription := PhLTemplateSourcesAnnouncer default
		when: PhLTemplateSourcesUpdateAvailable do: [ nbNotifications := nbNotifications + 1 ] for: self.

	ZnClientTest new 
	withServerDo: [ :server |
		server onRequestRespond: [ :request | 
			ZnResponse ok: (ZnEntity text: (STON toString: false)) ].
		
		sources := PhLPharoTemplateSources withFile: sourcesFile.
		PhLPharoTemplateSources basicSourcesUrl: server localUrl.	
	
		sources checkForUpdates ].
		
	PhLTemplateSourcesAnnouncer default removeSubscription: subscription.
	self 
		assert: nbNotifications
		equals: 1
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testTemplatesOfUnknownClassesAreIgnored [

	self writeSources: '[
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''group'',
		#templates : [
			FutureTemplate {
				#a : 1
			},
			PhLTemplateSource {
				#type : #URL,
				#name : ''template''
			}
		]
	}
]'.

	self assert: self sourceNames equals: #( 'group' ).
	self
		assert: (self sources first templates collect: [ :each | each name ]) asArray
		equals: #( 'template' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testUnknownVariablesOfEntriesAreIgnored [

	self writeSources: '[
	PhLTemplateSource {
		#type : #URLGroup,
		#futureVariable : { #a : [ 1 ] },
		#name : ''first''
	},
	PhLTemplateSource {
		#type : #URLGroup,
		#name : ''last''
	}
]'.

	self assert: self sourceNames equals: #( 'first' 'last' )
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testUserTemplatesAreListedAfterPharoTemplates [
	| userSources pharoSources sources |
	userSources := PhLUserTemplateSources example.
	pharoSources := PhLPharoTemplateSources fromFile.
	
	sources := (PhLCompositeTemplateSources new initializeWith: { pharoSources . userSources }) sources.
	
	self 
		assert: sources size
		equals: pharoSources sources size + userSources sources size.
	self 
		assert: sources last
		equals: userSources sources last
]

{ #category : 'helpers' }
PhLTemplateSourcesTest >> writeSources: aString [

	sourcesFile writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
