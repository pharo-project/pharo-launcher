"
I am a template whose download always fails. A test can run code during the download:

```
PhLFailingTemplate new
	whileDownloadingDo: [ Transcript show: 'downloading' ];
	zipArchive ""signals a PhLDownloadError""
```
"
Class {
	#name : 'PhLFailingTemplate',
	#superclass : 'PhLAbstractTemplate',
	#instVars : [
		'downloadBlock'
	],
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'initialization' }
PhLFailingTemplate >> initialize [

	super initialize.
	downloadBlock := [  ]
]

{ #category : 'configuring' }
PhLFailingTemplate >> whileDownloadingDo: aBlock [

	downloadBlock := aBlock
]

{ #category : 'accessing' }
PhLFailingTemplate >> zipArchive [

	downloadBlock value.
	^ PhLDownloadError signalUrl: 'https://example.org/Foo.zip' message: 'no network'
]
