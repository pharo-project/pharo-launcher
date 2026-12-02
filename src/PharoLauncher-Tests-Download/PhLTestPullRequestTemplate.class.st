"
A pull request template whose archive is known.
"
Class {
	#name : 'PhLTestPullRequestTemplate',
	#superclass : 'PhLPullRequestTemplate',
	#instVars : [
		'remoteTemplate'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'converting' }
PhLTestPullRequestTemplate >> asRemoteTemplate [

	^ remoteTemplate
]

{ #category : 'accessing' }
PhLTestPullRequestTemplate >> remoteTemplate: aTemplate [

	remoteTemplate := aTemplate
]
