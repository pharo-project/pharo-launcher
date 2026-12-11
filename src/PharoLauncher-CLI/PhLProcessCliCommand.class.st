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
PhLProcessCliCommand >> isEntryOfAnotherImage: aProcessListEntry [

	^ aProcessListEntry isPharoImage and: [ (aProcessListEntry pidString = self launcherPid asString) not ]
]

{ #category : 'command execution' }
PhLProcessCliCommand >> runningImageEntries [
	"An entry for each running Pharo image, the launcher left out.
	-ww: the command lines are never cut, whatever COLUMNS says, which ps of Linux follows when its output is not a terminal"

	^ self runningImageEntriesIn: (self outputOf: (SPXCommand program: 'ps' arguments: #( '-ww' '-A' '-o' 'pid=,args=' )))
]

{ #category : 'private' }
PhLProcessCliCommand >> runningImageEntriesIn: aPsOutput [
	"aPsOutput gives the pid and the command line of a process on each line"

	^ ((aPsOutput lines collect: [ :line | line trimBoth ]) reject: [ :line | line isEmpty ])
		  collect: [ :line | PhLProcessListEntry with: line ]
		  thenSelect: [ :entry | self isEntryOfAnotherImage: entry ]
]

{ #category : 'error signalling' }
PhLProcessCliCommand >> raiseOperationNotSupported [

	^ PhLProcessCommandError signal: 'Launcher command currently not supported on OS Windows.'
]
