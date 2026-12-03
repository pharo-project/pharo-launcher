"
I represent a source for templates used by Pharo Launcher to create an image.
	type could be a value between: jenkins, URL, http listing, cache, etc.

I'm just a state holder easily serializable with Ston 
"
Class {
	#name : 'PhLTemplateSource',
	#superclass : 'Object',
	#instVars : [
		'type',
		'name',
		'shortName',
		'url',
		'filterPattern',
		'templates',
		'expanded',
		'username',
		'password',
		'templateNameFormat'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'types' }
PhLTemplateSource class >> urlType [
	^ #URL
]

{ #category : 'comparing' }
PhLTemplateSource >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ name = anObject name
		and: [ type = anObject type 
		and: [ url = anObject url
		and: [ filterPattern = anObject filterPattern
		and: [ templates = anObject templates
		and: [ self expanded = anObject expanded ] ] ] ] ]
]

{ #category : 'converting' }
PhLTemplateSource >> asBasicTemplateGroup [

	^ self groupClass
		  ifNil: [ self error: 'Group type not supported!' ]
		  ifNotNil: [ :class | class fromSource: self ]
]

{ #category : 'converting' }
PhLTemplateSource >> asTemplate [
	type == self class urlType ifTrue: [ 
		^ PhLRemoteTemplate
			  name: name
			  shortName: shortName
			  url: url asZnUrl
			  username: username
			  password: password ].
	self error: 'Template type not supported!'
]

{ #category : 'converting' }
PhLTemplateSource >> asTemplateGroup [
	^ self asBasicTemplateGroup 
		isHighlighted: expanded;
		yourself
]

{ #category : 'accessing' }
PhLTemplateSource >> expanded [
	^ expanded isNotNil & expanded
]

{ #category : 'accessing' }
PhLTemplateSource >> expanded: aBoolean [
	"when source is a group, tell if it should be expanded as default"
	expanded := aBoolean
]

{ #category : 'accessing' }
PhLTemplateSource >> filterPattern [
	^ filterPattern
]

{ #category : 'accessing' }
PhLTemplateSource >> filterPattern: aString [ 
	filterPattern := aString
]

{ #category : 'ston-core' }
PhLTemplateSource >> fromSton: stonReader [
	"Ignore what newer versions of Pharo Launcher may add: unknown variables and templates of unknown classes"

	stonReader parseMapDo: [ :variableName :value |
		self class
			slotNamed: variableName
			ifFound: [ :slot | slot write: value to: self ]
			ifNone: [ "ignored" ] ].
	templates ifNotNil: [ templates := templates select: [ :each | each isKindOf: PhLTemplateSource ] ]
]

{ #category : 'private' }
PhLTemplateSource >> groupClass [

	^ PhLAbstractTemplateGroup forSourceType: type
]

{ #category : 'testing' }
PhLTemplateSource >> isSupportedGroup [
	"Sources files are shared by all versions of Pharo Launcher: they may have types I do not know"

	^ self groupClass isNotNil
]

{ #category : 'testing' }
PhLTemplateSource >> isSupportedTemplate [

	^ type == self class urlType
]

{ #category : 'accessing' }
PhLTemplateSource >> name [
	^ name
]

{ #category : 'accessing' }
PhLTemplateSource >> name: aString [ 
	name := aString
]

{ #category : 'accessing' }
PhLTemplateSource >> password [
	^ password
]

{ #category : 'accessing' }
PhLTemplateSource >> password: anObject [
	password := anObject
]

{ #category : 'printing' }
PhLTemplateSource >> printOn: aStream [
	super printOn: aStream.
	aStream 
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'accessing' }
PhLTemplateSource >> shortName [
	^ shortName
]

{ #category : 'accessing' }
PhLTemplateSource >> templateNameFormat [
	^ templateNameFormat
]

{ #category : 'accessing' }
PhLTemplateSource >> templateNameFormat: anObject [
	templateNameFormat := anObject
]

{ #category : 'accessing' }
PhLTemplateSource >> templates [
	^ templates
]

{ #category : 'accessing' }
PhLTemplateSource >> templates: aListOfTemplates [
	templates := aListOfTemplates.
]

{ #category : 'iterating' }
PhLTemplateSource >> templatesDo: aBlockClosure [ 
	templates ifNotNil: [ templates do: aBlockClosure ]
]

{ #category : 'accessing' }
PhLTemplateSource >> type [
	^ type
]

{ #category : 'accessing' }
PhLTemplateSource >> type: aString [ 
	type := aString
]

{ #category : 'accessing' }
PhLTemplateSource >> url [
	^ url
]

{ #category : 'accessing' }
PhLTemplateSource >> url: aString [ 
	url := aString
]

{ #category : 'accessing' }
PhLTemplateSource >> username [
	^ username
]

{ #category : 'accessing' }
PhLTemplateSource >> username: anObject [
	username := anObject
]
