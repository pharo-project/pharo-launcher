"
I represent a Pharo process sub-command of Pharo Launcher. My responsibility is to take care of Pharo process sub-commands.

I use:
- Pharo launcher root command to declare my other sub-commands.

I declare:

•	list, kill


I execute:

•	just printing help about my sub-commands relevant for Pharo templates
"
Class {
	#name : 'PhLProcessCliCommand',
	#superclass : 'PhLCliCommand',
	#category : 'PharoLauncher-CLI-Commands',
	#package : 'PharoLauncher-CLI',
	#tag : 'Commands'
}

{ #category : 'command line - converting' }
PhLProcessCliCommand class >> asCliCommand [
	^ self newLauncherCommandSpec: #process 
]

{ #category : 'command line - description' }
PhLProcessCliCommand class >> launcherCmdDescription [

	^ 'All sub-commands related to Pharo processes.'
]

{ #category : 'private' }
PhLProcessCliCommand >> checkOS [

	OSPlatform current isWindows ifTrue: [ self raiseOperationNotSupported ]
]

{ #category : 'accessing' }
PhLProcessCliCommand >> currentVMPid [

	^ LibC uniqueInstance currentProcessId
]

{ #category : 'private' }
PhLProcessCliCommand >> isPharoProcessLine: aString [
	"aString is a line printed by ps: a pid and the command line of the process"

	| words |
	words := aString substrings.
	^ words size > 1 and: [
		  (words first = self currentVMPid asString) not and: [
			  '.*pharo.*\.image.*' asRegexIgnoringCase matches: aString ] ]
]

{ #category : 'command execution' }
PhLProcessCliCommand >> pharoProcessLines [
	"The pid and the command line of each running Pharo image, the launcher left out"

	^ self pharoProcessLinesIn: (self run: (SPXCommand program: 'ps' arguments: #( '-A' '-o' 'pid=,args=' )))
]

{ #category : 'private' }
PhLProcessCliCommand >> pharoProcessLinesIn: aPsOutput [

	^ (aPsOutput lines collect: [ :line | line trimBoth ]) select: [ :line | self isPharoProcessLine: line ]
]

{ #category : 'command execution' }
PhLProcessCliCommand >> run: aCommand [
	"Answer what aCommand prints on its standard output. Signal PhLProcessCommandError when it cannot be run or fails."

	| result |
	result := [ aCommand runIn: PhLSpawner current ]
		          on: SPXSpawnFailed
		          do: [ :error | PhLProcessCommandError signal: error messageText ].
	result isSuccess ifFalse: [
		PhLProcessCommandError signal: ('OS process command: ''{1}'' exited with: {2}.{3}Stderr contents: "{4}".' format: {
					 aCommand printString.
					 result exitStatus printString.
					 OSPlatform current lineEnding.
					 result stderrString trimBoth }) ].
	^ result stdoutString
]

{ #category : 'error signalling' }
PhLProcessCliCommand >> raiseOperationNotSupported [

	^ PhLProcessCommandError signal: 'Launcher command currently not supported on OS Windows.'
]
