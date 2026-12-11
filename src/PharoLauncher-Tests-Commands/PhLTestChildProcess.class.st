"
I stand for the child process of a launched image in tests: I keep the block to call when the image ends, and call it when a test ends me.
"
Class {
	#name : 'PhLTestChildProcess',
	#superclass : 'Object',
	#instVars : [
		'exitBlocks'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'simulating' }
PhLTestChildProcess >> exitWith: anSPXExitStatus [

	exitBlocks do: [ :each | each value: anSPXExitStatus ]
]

{ #category : 'testing' }
PhLTestChildProcess >> hasExitBlock [

	^ exitBlocks notEmpty
]

{ #category : 'initialization' }
PhLTestChildProcess >> initialize [

	super initialize.
	exitBlocks := OrderedCollection new
]

{ #category : 'accessing' }
PhLTestChildProcess >> onExit: aBlock [

	exitBlocks add: aBlock
]
