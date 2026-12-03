Class {
	#name : 'PhLTemplateGroupsBuilderTest',
	#superclass : 'PhLTestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWhenNoSourceTemplate [
	| list sources |
	sources := PhLTemplateSources withTemplateList: #().
	
	list := PhLTemplateGroupsBuilder buildFrom: sources.
	
	self 
		assert: list size 
		equals: 0
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWithCacheGroup [
	| groups default |
	default := PhLDownloadedTemplateGroup default.
	[
	groups := PhLTemplateGroupsBuilder buildFrom:
		          (PhLTemplateSources withTemplateList: { PhLTemplateSourceFactory cacheGroup }).

	self assert: groups first class equals: PhLDownloadedTemplateGroup.
	self assert: groups first name equals: PhLTemplateSourceFactory cacheGroup name ] ensure: [
		PhLDownloadedTemplateGroup classVarNamed: #Default put: default ]
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWithFixedUrlGroup [
	| groups group sources |
	sources := PhLTemplateSources withTemplateList: { PhLTemplateSourceFactory urlGroup }.
	
	groups := PhLTemplateGroupsBuilder buildFrom: sources.
	
	self 
		assert: groups size
		equals: 1.
	group := groups anyOne.
	
	self assert: group isTemplateGroup.
	self 
		assert: group class
		equals: PhLFixedURLsTemplateGroup
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWithFixedUrlTemplate [
	| groups group sources |
	
	group := PhLTemplateSourceFactory urlGroup.
	group templates: { PhLTemplateSourceFactory urlTemplate }.
	sources := PhLTemplateSources withTemplateList: { group }.

	groups := PhLTemplateGroupsBuilder buildFrom: sources.
	
	self 
		assert: groups size
		equals: 1.
	group := groups anyOne.
	
	self assert: group templatesAndGroups size
		equals: 1.
	self assert: group templatesAndGroups first class
		equals: PhLRemoteTemplate.
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWithHttpListingGroup [
	| groups group sources |
	sources := PhLTemplateSources withTemplateList: { PhLTemplateSourceFactory httpListingGroup }.
	
	groups := PhLTemplateGroupsBuilder buildFrom: sources.
	
	self 
		assert: groups size
		equals: 1.
	group := groups anyOne.
	
	self assert: group isTemplateGroup.
	self 
		assert: group class
		equals: PhLHTTPListingTemplateGroup
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testCanBuildListWithJenkinsGroup [
	| groups group sources |
	sources := PhLTemplateSources withTemplateList: { PhLTemplateSourceFactory jenkinsGroup }.
		
	groups := PhLTemplateGroupsBuilder buildFrom: sources.
	
	self 
		assert: groups size
		equals: 1.
	group := groups anyOne.
	
	self assert: group isTemplateGroup.
	self 
		assert: group class
		equals: PhLJenkins2Server
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testSourceTypesAreUnique [
	| types |
	types := PhLAbstractTemplateGroup allSubclasses collect: [ :each | each sourceType ] thenSelect: [ :each | each isNotNil ].

	self assert: types asSet size equals: types size
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testSourceTypesDoNotChange [
	"They are written in the sources files"

	self assert: (PhLAbstractTemplateGroup forSourceType: #HttpListing) equals: PhLHTTPListingTemplateGroup.
	self assert: (PhLAbstractTemplateGroup forSourceType: #JenkinsServer) equals: PhLJenkins2Server.
	self assert: (PhLAbstractTemplateGroup forSourceType: #URLGroup) equals: PhLFixedURLsTemplateGroup.
	self assert: (PhLAbstractTemplateGroup forSourceType: #Cache) equals: PhLDownloadedTemplateGroup
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testUnknownGroupTypesAreIgnored [
	| groups sources |
	sources := PhLTemplateSources withTemplateList: {
			           PhLTemplateSourceFactory urlGroup.
			           (PhLTemplateSource new type: #FutureType; name: 'Future group'; yourself).
			           PhLTemplateSource new.
			           PhLTemplateSourceFactory httpListingGroup }.

	groups := PhLTemplateGroupsBuilder buildFrom: sources.

	self
		assert: (groups collect: [ :each | each name ]) asArray
		equals: { PhLTemplateSourceFactory urlGroup name. PhLTemplateSourceFactory httpListingGroup name }
]

{ #category : 'tests' }
PhLTemplateGroupsBuilderTest >> testUnknownTemplateTypesAreIgnored [
	| group groups |
	group := PhLTemplateSourceFactory urlGroup.
	group templates: {
			(PhLTemplateSource new type: #FutureType; name: 'Future template'; yourself).
			PhLTemplateSourceFactory urlTemplate }.

	groups := PhLTemplateGroupsBuilder buildFrom: (PhLTemplateSources withTemplateList: { group }).

	self
		assert: (groups first templatesAndGroups collect: [ :each | each name ]) asArray
		equals: { PhLTemplateSourceFactory urlTemplate name }
]
