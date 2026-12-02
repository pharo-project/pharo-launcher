"
I represent a group of templates already downloaded from the network. I maintain a set of zip files in my baseDirectory and a cache.json which contains meta-data about these files.

IMPLEMENTATION

I don't cache anything as variables in the image. For each action, I read the cache.json and update it.
"
Class {
	#name : 'PhLDownloadedTemplateGroup',
	#superclass : 'PhLAbstractTemplateGroup',
	#instVars : [
		'name',
		'baseDirectory'
	],
	#classVars : [
		'Default'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhLDownloadedTemplateGroup class >> default [
	^ Default ifNil: [ Default := self new ]
]

{ #category : 'instance creation' }
PhLDownloadedTemplateGroup class >> fromSource: aTemplateSource [

	^ self named: aTemplateSource name
]

{ #category : 'instance creation' }
PhLDownloadedTemplateGroup class >> named: aName [
	^ Default := self new 	
		setName: aName;
		yourself
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup class >> sourceType [

	^ #Cache
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> baseDirectory [
	^ baseDirectory
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> baseDirectory: aDirectory [
	baseDirectory := aDirectory ensureCreateDirectory
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> cacheFile [	
	^ (self baseDirectory / 'cache', 'json') ensureCreateFile
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> dictionary [
	^ self cacheFile
		readStreamDo: [ :aStream | 
			aStream atEnd
				ifTrue: [ Dictionary new ]
				ifFalse: [ STONJSON fromStream: aStream ] ]
]

{ #category : 'action' }
PhLDownloadedTemplateGroup >> downloadAndStoreFile: anUrl forTemplate: aRemoteTemplate [
	"Download the file at anUrl (hopefully a zip archive), put it in my cache, and update the meta-data file (using information from aRemoteTemplate). If everything went well, a reference to the downloaded file is returned.
	The file is not downloaded again when the server tells it did not change since it was put in my cache (HTTP HEAD)."
	| destinationFile fileExtension stamp |
	"We want to keep the same extension..."
	fileExtension := anUrl lastPathSegment copyAfterLast: $..
	"...but change the file name to be the one of aRemoteTemplate"
	destinationFile := self baseDirectory / aRemoteTemplate name , fileExtension.
	stamp := self publishedStampOf: anUrl.
	(self hasFile: destinationFile of: aRemoteTemplate publishedWith: stamp) ifTrue: [ ^ destinationFile ].
	destinationFile ensureDelete.
	PhLDownloadManager default download: anUrl toFile: destinationFile.
	self register: aRemoteTemplate withZip: destinationFile stamp: stamp.
	^ destinationFile
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> hasFile: aFile of: aRemoteTemplate publishedWith: aStamp [
	"Answer whether aFile is the one the server publishes now for aRemoteTemplate"

	| description |
	aStamp ifNil: [ ^ false ].
	aFile exists ifFalse: [ ^ false ].
	description := self dictionary at: aRemoteTemplate name ifAbsent: [ ^ false ].
	(description at: 'url' ifAbsent: [ nil ]) = aRemoteTemplate url asString ifFalse: [ ^ false ].
	^ (PhLRemoteFileStamp fromDictionary: (description at: 'stamp' ifAbsent: [ Dictionary new ]))
		  identifiesSameFileAs: aStamp
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> icon [
	^ self iconNamed: #home
]

{ #category : 'initialization' }
PhLDownloadedTemplateGroup >> initialize [ 
	super initialize.
	baseDirectory := (FileLocator preferences / 'pharo' / 'templateCache') ensureCreateDirectory
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> name [
	^ name
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> pharoStableImagePath [
	| img |
	img := (self resourcesPath  / 'images' / 'pharo-stable.zip') asFileReference.
	^ img exists 
		ifTrue: [ img ]
		ifFalse: [ nil ]
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> publishedStampOf: anUrl [
	"Answer the stamp of the file published at anUrl, nil if the server does not answer"

	^ [ PhLDownloadManager default stampOf: anUrl ]
		  on: PhLDownloadError
		  do: [ nil ]
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> register: aTemplate withZip: aZipFile [
	"The zip file does not come from a server (e.g. a template created from an image): it never counts as an unchanged download"

	self register: aTemplate withZip: aZipFile stamp: nil
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> register: aRemoteTemplate withZip: aZipFile stamp: aStampOrNil [
	"Update my cache file by adding information about a new zip file as described in aRemoteTemplate, and the stamp the server published it with"
	| aDictionary templateDescription |
	aDictionary := self dictionary.
	templateDescription := aDictionary at: aRemoteTemplate name ifAbsentPut: [ Dictionary new ].
	self updateTemplateDescription: templateDescription with: aRemoteTemplate.
	aStampOrNil
		ifNil: [ templateDescription removeKey: 'stamp' ifAbsent: [ nil ] ]
		ifNotNil: [ templateDescription at: 'stamp' put: aStampOrNil asDictionary ].
	self saveToFile: aDictionary
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> resourcesPath [

	| vmDirectory |
	vmDirectory := Smalltalk vm binary parent.
	OSPlatform current isMacOSX ifTrue: [ ^ vmDirectory parent / 'Resources' ].
	OSPlatform current isUnix ifTrue: [ ^ vmDirectory parent / 'shared' ].
	OSPlatform current isWindows ifTrue: [ ^ vmDirectory ]
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> saveToFile: aDictionary [
	self cacheFile writeStreamDo: [ :aStream | 	STONJSON put: aDictionary onStream: aStream ] 
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> setName: aString [ 
	name := aString
]

{ #category : 'accessing' }
PhLDownloadedTemplateGroup >> templatesAndGroups [
	"Read the cache file to answer a list of already downloaded templates"
	| aDictionary templates |
	templates := SortedCollection sortBlock: [ :e1 :e2 | e1 name < e2 name ].
	aDictionary := self dictionary.
	aDictionary valuesDo: [ :value | 
		(self baseDirectory / (value at: #name), 'zip') exists 
			ifTrue: [ templates add:
			(PhLLocalTemplate 
				name: (value at: #name)
				zipFile: self baseDirectory / (value at: #name), 'zip')  ]
			ifFalse: [ self flag:'TODO remove non existing stuff' ].
		].
	self pharoStableImagePath ifNotNil: [:image | 
		templates add: 
			(PhLLocalTemplate 
				name: 'Pharo image (stable)'
				zipFile: image)
		].
	^ templates
]

{ #category : 'private' }
PhLDownloadedTemplateGroup >> updateTemplateDescription: templateDescription with: aRemoteTemplate [
	templateDescription at: 'url' put: aRemoteTemplate url asString.
	templateDescription at: 'name' put: aRemoteTemplate name.
	templateDescription at: 'downloadDate' put: DateAndTime now asString
]
