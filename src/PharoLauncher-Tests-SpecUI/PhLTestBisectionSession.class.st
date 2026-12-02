"
A session that remembers the builds to launch instead of launching them.
"
Class {
	#name : 'PhLTestBisectionSession',
	#superclass : 'PhLBisectionSession',
	#instVars : [
		'launchedBuilds',
		'failing'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'action' }
PhLTestBisectionSession >> launchCurrentImage [

	self launchedBuilds add: bisection current
]

{ #category : 'accessing' }
PhLTestBisectionSession >> launchedBuilds [

	^ launchedBuilds ifNil: [ launchedBuilds := OrderedCollection new ]
]
