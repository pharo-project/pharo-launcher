"
Error raised when the launcher cannot run a program with Subprocess: its C library cannot be loaded, the program cannot be started...
I carry the error of Subprocess, whose message tells what went wrong.
"
Class {
	#name : 'PhLSubprocessError',
	#superclass : 'PhLError',
	#instVars : [
		'cause'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'signalling' }
PhLSubprocessError class >> signalFor: anSPXError [

	^ self new
		  cause: anSPXError;
		  signal
]

{ #category : 'accessing' }
PhLSubprocessError >> cause [

	^ cause
]

{ #category : 'initialization' }
PhLSubprocessError >> cause: anSPXError [

	cause := anSPXError
]

{ #category : 'accessing' }
PhLSubprocessError >> longDescription [

	^ 'The program could not be run: {1}' format: { cause messageText }
]

{ #category : 'accessing' }
PhLSubprocessError >> name [

	^ 'Cannot run the program'
]
