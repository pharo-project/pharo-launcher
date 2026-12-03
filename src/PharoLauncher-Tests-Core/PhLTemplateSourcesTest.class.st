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

{ #category : 'running' }
PhLTemplateSourcesTest >> tearDown [ 
	PhLPharoTemplateSources basicSourcesUrl: pharoTemplateSourcesUrlBackup.
	PharoLauncherApplication default: defaultPharoLauncherApp.
	super tearDown 
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testAlmostIdenticalTemplateSourcesAreDifferent [
	| templatesSources1 templatesSources2 |
	templatesSources1 := (PhLPharoTemplateSources withTemplateList: PhLPharoTemplateSources defaultSources) sources.
	templatesSources2 := (PhLPharoTemplateSources withTemplateList: PhLPharoTemplateSources defaultSources) sources.
	templatesSources2 second templates first name: 'changed'.

	self deny: templatesSources1 equals: templatesSources2
]

{ #category : 'tests' }
PhLTemplateSourcesTest >> testCanCreateInstanceFromAListOfTemplateSource [
	| tplSources sources |
	
	tplSources := PhLTemplateSources withTemplateList: { PhLTemplateSource officialDistributionsGroup }.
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
	expectedSources := OrderedCollection with: PhLTemplateSource pharo60.
	
	self assert: templateSources sources equals: #().

	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: (STON toStringPretty: expectedSources).
		templateSources forceTemplateSourcesUpdate ].
	
	self assert: templateSources sources equals: expectedSources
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
PhLTemplateSourcesTest >> testFetchFailureWhenSourcesFileAbsentSignalsDownloadError [

	PhLPharoTemplateSources basicSourcesUrl: 'http://localhost:1/sources.list'.

	self
		should: [ (PhLPharoTemplateSources withFile: sourcesFile) ensureSourcesFile ]
		raise: PhLDownloadError.
	self deny: sourcesFile exists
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
	templatesSources1 := (PhLTemplateSources withTemplateList: PhLPharoTemplateSources defaultSources) sources.
	templatesSources2 := (PhLTemplateSources withTemplateList: PhLPharoTemplateSources defaultSources) sources.
	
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
PhLTemplateSourcesTest >> testUserTemplatesAreListedAfterPharoTemplates [
	| userSources pharoSources sources |
	userSources := PhLUserTemplateSources example.
	pharoSources := PhLPharoTemplateSources fromFile.
	
	sources := (PhLCompositeTemplateSources new initializeWith: { pharoSources . userSources }) sources.
	
	self 
		assert: sources size
		equals: pharoSources sources size + 1.
	self 
		assert: sources last
		equals: userSources sources last
]
