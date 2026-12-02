"
I test the template of a pull request, without network.
"
Class {
	#name : 'PhLPullRequestTemplateTest',
	#superclass : 'TestCase',
	#instVars : [
		'template'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'running' }
PhLPullRequestTemplateTest >> setUp [

	super setUp.
	template := PhLPullRequestTemplate
		            number: 20390
		            title: 'ISO test stage: a/b'
		            author: 'Ada'
		            buildUrl: 'https://ci.org/job/PR-20390/7'
		            note: nil
]

{ #category : 'accessing' }
PhLPullRequestTemplateTest >> artifacts [

	^ '{
	"artifacts": [
		{
			"fileName": "metacello.zip",
			"relativePath": "build/bootstrap-cache/metacello.zip"
		},
		{
			"fileName": "Pharo15.0-PR-bootstrap-64bit-22f7a2a445.zip",
			"relativePath": "build/bootstrap-cache/Pharo15.0-PR-bootstrap-64bit-22f7a2a445.zip"
		},
		{
			"fileName": "Pharo15.0-PR-64bit-22f7a2a445.zip",
			"relativePath": "build/bootstrap-cache/Pharo15.0-PR-64bit-22f7a2a445.zip"
		},
		{
			"fileName": "Pharo15.0-PR-metacello-64bit-22f7a2a445.zip",
			"relativePath": "build/bootstrap-cache/Pharo15.0-PR-metacello-64bit-22f7a2a445.zip"
		}
	]
}'
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testName [

	self assert: template name equals: '20390 - ISO test stage: a/b (Ada)'.
	template := PhLPullRequestTemplate number: 1 title: 'foo' author: nil buildUrl: 'https://ci.org/1' note: 'failed build'.
	self assert: template name equals: '1 - foo [failed build]'
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testSuggestedImageNameIsValid [

	self assert: template suggestedImageName equals: 'Pharo-PR-20390'.
	self assert: (PhLImage isValidName: template suggestedImageName)
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testIsATemplate [

	self assert: template isTemplate.
	self deny: template isLocalTemplate
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testDescription [

	self assert: template description lines asArray equals: {
			'Pharo pull request 20390: ISO test stage: a/b'.
			'https://github.com/pharo-project/pharo/pull/20390' }
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testAsRemoteTemplate [

	| remote |
	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: self artifacts.
		remote := template asRemoteTemplate ].

	self assert: remote class equals: PhLRemoteTemplate.
	self assert: remote name equals: 'Pharo15.0-PR-20390-64bit-22f7a2a445'.
	self
		assert: remote url asString
		equals: 'https://ci.org/job/PR-20390/7/artifact/build/bootstrap-cache/Pharo15.0-PR-64bit-22f7a2a445.zip'
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testErrorWhenTheBuildHasNoImage [

	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: '{"artifacts":[]}'.
		self
			should: [ template asRemoteTemplate ]
			raise: PhLDownloadError
			withExceptionDo: [ :error | self assert: (error longDescription includesSubstring: 'no Pharo image') ] ]
]

{ #category : 'tests' }
PhLPullRequestTemplateTest >> testExtractSetsTheDescriptionAndTheTemplateOfTheArchive [

	| image archive folder remote |
	folder := (FileSystem memory root / 'Pharo-PR-20390') ensureCreateDirectory.
	archive := folder parent / 'archive.zip'.
	archive binaryWriteStreamDo: [ :stream |
		ZipArchive new
			addDeflateString: 'foo' as: 'bar.image';
			addDeflateString: 'foo' as: 'bar.changes';
			writeTo: stream ].
	remote := PhLLocalTemplate name: 'archive' zipFile: archive.
	template := PhLTestPullRequestTemplate new
		            setNumber: 20390 title: 'foo' author: 'Ada' buildUrl: 'https://ci.org/7' note: nil;
		            remoteTemplate: remote;
		            yourself.

	image := template extractTo: folder.

	self assert: image file exists.
	self assert: image originTemplate identicalTo: remote.
	self assert: image description equals: template description
]
