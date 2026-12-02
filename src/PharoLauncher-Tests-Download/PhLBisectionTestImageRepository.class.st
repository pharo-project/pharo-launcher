"
An image repository that remembers the templates to extract instead of downloading them.
"
Class {
	#name : 'PhLBisectionTestImageRepository',
	#superclass : 'PhLTestImageRepository',
	#instVars : [
		'extractedTemplates',
		'shouldFail'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'action' }
PhLBisectionTestImageRepository >> extractTemplate: aTemplate to: anImageName [

	self ensureNoImageWithName: anImageName.
	shouldFail ifTrue: [
		shouldFail := false.
		PhLDownloadError signalUrl: aTemplate url ].
	extractedTemplates add: aTemplate.
	^ PhLImage location: ((self createImageNamed: anImageName)
		   in: [ :file | (file parent / PhLImage versionFileName) ensureDelete. "templates do not provide it"
			   file ])
]

{ #category : 'accessing' }
PhLBisectionTestImageRepository >> extractedTemplates [

	^ extractedTemplates
]

{ #category : 'configuring' }
PhLBisectionTestImageRepository >> failNextExtraction [

	shouldFail := true
]

{ #category : 'initialization' }
PhLBisectionTestImageRepository >> initialize [

	super initialize.
	extractedTemplates := OrderedCollection new.
	shouldFail := false
]
