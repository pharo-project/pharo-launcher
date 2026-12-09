"
I give the Subprocess spawner the launcher runs its processes with: the default one of Subprocess, unless a test asked for another one.

	(SPXCommand program: 'unzip') runIn: PhLSpawner current
"
Class {
	#name : 'PhLSpawner',
	#superclass : 'Object',
	#classVars : [
		'Current'
	],
	#category : 'PharoLauncher-Core-Processes',
	#package : 'PharoLauncher-Core',
	#tag : 'Processes'
}

{ #category : 'accessing' }
PhLSpawner class >> current [
	"Not kept: the default spawner of Subprocess is replaced at each start of the image"

	^ Current ifNil: [ SPXSpawner default ]
]

{ #category : 'testing' }
PhLSpawner class >> use: aSpawner during: aBlock [

	| previous |
	previous := Current.
	Current := aSpawner.
	^ aBlock ensure: [ Current := previous ]
]
