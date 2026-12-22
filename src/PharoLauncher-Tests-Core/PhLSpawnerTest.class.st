Class {
	#name : 'PhLSpawnerTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'tests' }
PhLSpawnerTest >> testCurrentIsTheDefaultSpawnerOfSubprocess [

	self assert: PhLSpawner current identicalTo: SPXSpawner default
]

{ #category : 'tests' }
PhLSpawnerTest >> testUseDuringGivesTheSpawnerBack [

	| spawner |
	spawner := Object new.
	PhLSpawner use: spawner during: [ self assert: PhLSpawner current identicalTo: spawner ].
	self assert: PhLSpawner current identicalTo: SPXSpawner default
]

{ #category : 'tests' }
PhLSpawnerTest >> testUseDuringGivesTheSpawnerBackOnError [

	[ PhLSpawner use: Object new during: [ Error signal ] ]
		on: Error
		do: [ :error | error return ].
	self assert: PhLSpawner current identicalTo: SPXSpawner default
]

{ #category : 'tests' }
PhLSpawnerTest >> testNoSystemUnzipWhenSubprocessCannotRunPrograms [

	PhLSpawner
		use: PhLMissingLibrarySpawner new
		during: [ self deny: PhLVirtualMachineManager canUseSytemZip ]
]
