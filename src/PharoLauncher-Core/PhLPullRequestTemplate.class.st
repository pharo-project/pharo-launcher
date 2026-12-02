"
I am the image built by the Pharo CI for a pull request.

The archive of a build is only looked for when an image is created from me (see #asRemoteTemplate): it would take too much time to do it for all pull requests.
The template stored in the metadata of the image is the one of the archive: I am not stored, as older versions of Pharo Launcher do not know me.
"
Class {
	#name : 'PhLPullRequestTemplate',
	#superclass : 'PhLRemoteTemplate',
	#instVars : [
		'number',
		'title',
		'author',
		'buildUrl',
		'note'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLPullRequestTemplate class >> number: anInteger title: aString author: anAuthorString buildUrl: aBuildUrlString note: aNoteStringOrNil [

	^ self new
		  setNumber: anInteger title: aString author: anAuthorString buildUrl: aBuildUrlString note: aNoteStringOrNil;
		  yourself
]

{ #category : 'converting' }
PhLPullRequestTemplate >> asRemoteTemplate [
	"Answer the template of the archive. The name has the pull request number and the commit: the downloaded archives of several builds are not mixed"

	| artifact name |
	artifact := self imageArtifact.
	name := (artifact at: 'fileName') copyUpToLast: $..
	^ PhLRemoteTemplate
		  name: (name copyReplaceAll: '-PR-' with: ('-PR-{1}-' format: { number }))
		  url: (buildUrl , '/artifact/' , (artifact at: 'relativePath')) asZnUrl
]

{ #category : 'accessing' }
PhLPullRequestTemplate >> description [

	^ 'Pharo pull request {1}: {2}
{3}' format: { number. title. self pullRequestUrl }
]

{ #category : 'actions' }
PhLPullRequestTemplate >> extractTo: targetDirectory [

	| image |
	image := self asRemoteTemplate extractTo: targetDirectory.
	image description: self description.
	^ image
]

{ #category : 'private' }
PhLPullRequestTemplate >> imageArtifact [

	| url stream |
	url := buildUrl asZnUrl / 'api' / 'json' ? ('tree' -> 'artifacts[fileName,relativePath]').
	stream := PhLDownloadManager default downloadToPositionableStream: url mimeType: ZnMimeType applicationJson.
	^ ((STONJSON fromStream: stream) at: 'artifacts')
		  detect: [ :artifact | self isImageArchive: (artifact at: 'fileName') ]
		  ifNone: [ PhLDownloadError signalUrl: buildUrl message: 'This build has no Pharo image.' ]
]

{ #category : 'testing' }
PhLPullRequestTemplate >> isImageArchive: aFileName [
	"e.g. Pharo15.0-PR-64bit-22f7a2a445.zip but not Pharo15.0-PR-bootstrap-64bit-22f7a2a445.zip"

	^ 'Pharo[0-9.]+-PR-64bit-[0-9a-f]+\.zip' asRegex matches: aFileName
]

{ #category : 'accessing' }
PhLPullRequestTemplate >> number [

	^ number
]

{ #category : 'accessing' }
PhLPullRequestTemplate >> pullRequestUrl [

	^ 'https://github.com/pharo-project/pharo/pull/' , number asString
]

{ #category : 'initialization' }
PhLPullRequestTemplate >> setNumber: anInteger title: aString author: anAuthorString buildUrl: aBuildUrlString note: aNoteStringOrNil [

	number := anInteger.
	title := aString.
	author := anAuthorString.
	buildUrl := aBuildUrlString.
	note := aNoteStringOrNil.
	url := buildUrl asZnUrl.
	name := String streamContents: [ :stream |
		        stream
			        print: number;
			        nextPutAll: ' - ';
			        nextPutAll: title.
		        author ifNotNil: [ stream nextPutAll: ' (' , author , ')' ].
		        note ifNotNil: [ stream nextPutAll: ' [' , note , ']' ] ]
]

{ #category : 'querying' }
PhLPullRequestTemplate >> suggestedImageName [

	^ 'Pharo-PR-' , number asString
]

{ #category : 'accessing' }
PhLPullRequestTemplate >> zipArchive [

	^ self asRemoteTemplate zipArchive
]
