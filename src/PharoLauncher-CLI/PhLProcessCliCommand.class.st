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
PhLProcessCliCommand >> launcherPid [

	^ LibC uniqueInstance currentProcessId
]

{ #category : 'private' }
PhLProcessCliCommand >> isPharoProcessLine: aString [
	"aString is a line printed by ps: a pid and the command line of the process"

	| words |
	words := aString substrings.
	^ words size > 1 and: [
		  (words first = self launcherPid asString) not and: [
			  '.*pharo.*\.image.*' asRegexIgnoringCase matches: aString ] ]
]

{ #category : 'command execution' }
PhLProcessCliCommand >> pharoProcessLines [
	"The pid and the command line of each running Pharo image, the launcher left out.
	-ww: the command lines are never cut, whatever COLUMNS says, which ps of Linux follows when its output is not a terminal"

	^ self pharoProcessLinesIn: (self outputOf: (SPXCommand program: 'ps' arguments: #( '-ww' '-A' '-o' 'pid=,args=' )))
]

{ #category : 'private' }
PhLProcessCliCommand >> pharoProcessLinesIn: aPsOutput [

	^ (aPsOutput lines collect: [ :line | line trimBoth ]) select: [ :line | self isPharoProcessLine: line ]
]

{ #category : 'error signalling' }
PhLProcessCliCommand >> raiseOperationNotSupported [

	^ PhLProcessCommandError signal: 'Launcher command currently not supported on OS Windows.'
]
