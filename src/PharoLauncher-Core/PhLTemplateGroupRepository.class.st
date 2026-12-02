"
I maintain a collection of PhLTemplateGroup. I take care of adding a cache to each group.
"
Class {
	#name : 'PhLTemplateGroupRepository',
	#superclass : 'PhLRepository',
	#instVars : [
		'groupCaches'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLTemplateGroupRepository class >> default [
	^ self newFromGroups: PhLTemplateGroupsBuilder build
]

{ #category : 'instance creation' }
PhLTemplateGroupRepository class >> defaultWithPullRequests [
	"The category is not in the sources file: the file is shared with older versions, that do not know it"

	| repository |
	repository := self default.
	PhLPullRequestTemplateGroup shouldShow ifTrue: [ repository addGroup: PhLPullRequestTemplateGroup new ].
	^ repository
]

{ #category : 'instance creation' }
PhLTemplateGroupRepository class >> newFromFile: aTemplateSourcesFileReference [
	| sources |
	sources := PhLTemplateSources withFile: aTemplateSourcesFileReference.
	^ self newFromGroups: (PhLTemplateGroupsBuilder buildFrom: sources)
]

{ #category : 'instance creation' }
PhLTemplateGroupRepository class >> newFromGroups: aCollection [
	^ self new
		setGroups: aCollection;
		yourself
]

{ #category : 'private' }
PhLTemplateGroupRepository >> addGroup: aGroup [
	| cache |
	cache := PhLCacheTemplateGroup group: aGroup.	"wrap all groups inside a cache."
	groupCaches addLast: cache
]

{ #category : 'querying' }
PhLTemplateGroupRepository >> categoryNamed: aTemplateCategoryName [
	^ self roots
		detect: [ :aCategory | aCategory name = aTemplateCategoryName ]
		ifNone: [ NotFound
				signal:
					aTemplateCategoryName asString
						, ' not found, please enter a correct category name' ]
]

{ #category : 'action' }
PhLTemplateGroupRepository >> createLocalTemplateFrom: anImage named: aString [
	aString ifEmpty: [ PhLCommandError signal: 'Cannot give an empty name to a template' ].
	(self hasLocalTemplateNamed: aString)
		ifTrue: [ PhLError signal: 'A local template with the same name already exists' ].
	self createZipArchiveFrom: anImage named: aString.
	self createLocalTemplateNamed: aString.
	self refresh
]

{ #category : 'action' }
PhLTemplateGroupRepository >> createLocalTemplateNamed: aString [
	| localTemplate |
	localTemplate := PhLLocalTemplate name: aString zipFile: self localTemplatesDirectory / aString , 'zip'.
	self localTemplatesGroup register: localTemplate withZip: localTemplate zipArchive
]

{ #category : 'action' }
PhLTemplateGroupRepository >> createZipArchiveFrom: anImage named: aString [
	| archive |
	archive := ZipArchive new.
	archive
		addFile: anImage imageFile as: aString , '.image';
		addFile: anImage changesFile as: aString , '.changes'.
	[ archive addFile: anImage sourcesFile as: anImage sourcesFile basename ]
		on: NotFound 
		do: [ :e | "ignore the file" ].
	anImage versionFile exists
		ifTrue: [ archive addFile: anImage versionFile as: anImage versionFile basename ].
	archive writeToFile: (self localTemplatesDirectory / aString , 'zip')
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> defaultTemplateCategory [
	^ self categoryNamed: self defaultTemplateCategoryName
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> defaultTemplateCategoryName [
	^ 'Official distributions'
]

{ #category : 'action' }
PhLTemplateGroupRepository >> deleteTemplate: aTemplate [ 
	aTemplate zipArchive delete.
	self refresh.
]

{ #category : 'action' }
PhLTemplateGroupRepository >> deleteTemplates: someTemplates [ 
	self dontNotifyDuring: [ someTemplates do: [ :template | self deleteTemplate: template ] ].
	self refresh
]

{ #category : 'testing' }
PhLTemplateGroupRepository >> hasLocalTemplateNamed: aString [
	^ self localTemplates
		anySatisfy: [ :each | each name = aString ]
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> localTemplateNamed: aString [
	^ self localTemplates detect: [ :each | each name = aString ]
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> localTemplateNames [
	^ self localTemplates collect: #name
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> localTemplates [
	^ self localTemplatesGroup templatesAndGroups
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> localTemplatesDirectory [
	^ self localTemplatesGroup baseDirectory
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> localTemplatesGroup [
	^ PhLDownloadedTemplateGroup default
]

{ #category : 'action' }
PhLTemplateGroupRepository >> makeUniqueTemplateName: aString [
	^ self makeUniqueTemplateName: aString among: self localTemplateNames
]

{ #category : 'action' }
PhLTemplateGroupRepository >> makeUniqueTemplateName: baseTemplateName among: existingTemplateNames [
	"Provide a reasonable default template name using the next incremental count for images with similar basenames"

	"See #testMakeUniqueImageName for samples"

	^ self makeUniqueName: baseTemplateName among: existingTemplateNames
]

{ #category : 'action' }
PhLTemplateGroupRepository >> refresh [
	groupCaches do: #refresh.
	self contentsChanged.
]

{ #category : 'updating' }
PhLTemplateGroupRepository >> rename: aPhLLocalTemplate to: aString [
	aPhLLocalTemplate renameTo: aString.
	self localTemplatesGroup register: aPhLLocalTemplate withZip: aPhLLocalTemplate zipArchive.
]

{ #category : 'accessing' }
PhLTemplateGroupRepository >> roots [
	^ groupCaches
]

{ #category : 'initialization' }
PhLTemplateGroupRepository >> setGroups: aCollection [
	| names |
	names := Set new.
	groupCaches := OrderedCollection new.
	aCollection
		do: [ :group | 
			(names includes: group name)
				ifTrue: [ PhLError signal: '2 groups must not have the same name' ]
				ifFalse: [ self addGroup: group ] ]
]

{ #category : 'querying' }
PhLTemplateGroupRepository >> templateNamed: aTemplateName inCategoryNamed: aCategoryName [
	| category |
	category := self categoryNamed: aCategoryName.
	^ category templateNamed: aTemplateName
]

{ #category : 'querying' }
PhLTemplateGroupRepository >> templateShortNamed: aTemplateName inCategoryNamed: aCategoryName [
	| category |
	category := self categoryNamed: aCategoryName.
	^ category templateShortNamed: aTemplateName
]
