"
I run a Subprocess command from a login shell of the user, so that it gets the environment their profile sets up, e.g. the PATH of a mac app started from the Finder.
I answer a new command: the shell, given the original command as one quoted line, the original command is left as it is.

The variables the command sets or leaves out are given again to env, after the profile: the profile cannot override them.
The line is quoted rather than given as positional parameters (""$@""): not every login shell is a POSIX one, fish has none.

	(PhLLoginShell new wrap: aCommand) runIn: PhLSpawner current
"
Class {
	#name : 'PhLLoginShell',
	#superclass : 'Object',
	#instVars : [
		'shell'
	],
	#category : 'PharoLauncher-Core-Processes',
	#package : 'PharoLauncher-Core',
	#tag : 'Processes'
}

{ #category : 'accessing' }
PhLLoginShell >> commandLineOf: aCommand [
	"What the shell runs: it replaces itself with env, which leaves out and sets the variables, then runs the program"

	| printer |
	printer := PhLCommandLinePrinter forPlatform: UnixPlatform new.
	^ 'exec ' , (printer quoteAll: #( 'env' )
			   , ((printer removedVariablesOf: aCommand) flatCollect: [ :each | { '-u'. each } ])
			   , (printer environmentAssignmentsOf: aCommand)
			   , aCommand argumentVector)
]

{ #category : 'accessing' }
PhLLoginShell >> shell [

	^ shell ifNil: [ OSEnvironment current at: 'SHELL' ifAbsent: [ '/bin/sh' ] ]
]

{ #category : 'accessing' }
PhLLoginShell >> shell: aPathString [

	shell := aPathString
]

{ #category : 'wrapping' }
PhLLoginShell >> wrap: aCommand [
	"A copy keeps the working directory, the environment and the wiring of the streams of aCommand"

	^ aCommand copy
		  setProgram: self shell;
		  arguments: { '-l'. '-c'. self commandLineOf: aCommand };
		  yourself
]
