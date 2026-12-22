"
I am a spawner as Subprocess gives one when its C library cannot be loaded: I refuse to spawn any command.
"
Class {
	#name : 'PhLMissingLibrarySpawner',
	#superclass : 'Object',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'spawning' }
PhLMissingLibrarySpawner >> spawn: aCommand [

	^ SPXLibraryNotFound signal: 'no C library'
]
