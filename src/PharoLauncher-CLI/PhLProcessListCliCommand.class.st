"
Command to list all the Pharo processes, i.e. all running Pharo images.
"
Class {
	#name : 'PhLProcessListCliCommand',
	#superclass : 'PhLProcessCliCommand',
	#instVars : [
		'shellOutput'
	],
	#category : 'PharoLauncher-CLI-Commands',
	#package : 'PharoLauncher-CLI',
	#tag : 'Commands'
}

{ #category : 'command line - arguments' }
PhLProcessListCliCommand class >> addLauncherFlagsTo: aCommandSpec [

	self addPrintFlagsTo: aCommandSpec.
]

{ #category : 'command line - converting' }
PhLProcessListCliCommand class >> asCliCommand [
	^ self newLauncherCommandSpec: #list
]

{ #category : 'command line - description' }
PhLProcessListCliCommand class >> launcherCmdDescription [

	^ 'Lists all running Pharo image processes.'
]

{ #category : 'command execution' }
PhLProcessListCliCommand >> basicExecute [
	|processList|
	"TODO: Win Powershell version should be something like this: Get-Process | Where-Object { $_.Path -like '*Pharo*' -and $_.Path -like '*.image*' -and $_.Id -ne 2232 } | Select-Object Id, Path, StartTime, CommandLine"
	self checkOS.
	
	shellOutput := OSPlatform current lineEnding join: self pharoProcessLines.
	processList := self imageProcesList.
	self list: processList
]

{ #category : 'private' }
PhLProcessListCliCommand >> getImageProcessFrom: lineString [

	| imageProcess |
	
	imageProcess :=  PhLImageProcess newFrom: lineString.
	imageProcess startDateTime: (self startDateOfPid: imageProcess pid).
	^ imageProcess
]

{ #category : 'command execution' }
PhLProcessListCliCommand >> imageProcesList [

	^ (shellOutput substrings: OSPlatform current lineEnding)
		collect: [:line | self getImageProcessFrom: line ]
]

{ #category : 'private' }
PhLProcessListCliCommand >> modelClass [

 ^ self class environment at: #PhLImageProcess
]

{ #category : 'private' }
PhLProcessListCliCommand >> startDateFrom: anLstartString [
	"'Wed Dec  9 10:12:03 2026', as ps prints the start of a process in the C locale, as '2026-12-09 10:12:03'"

	| words date |
	words := anLstartString substrings.
	words size = 5 ifFalse: [ ^ anLstartString trimBoth ].
	date := Date
		        newDay: words third asNumber
		        month: (Month indexOfMonth: words second)
		        year: words fifth asNumber.
	^ date yyyymmdd , ' ' , words fourth
]

{ #category : 'private' }
PhLProcessListCliCommand >> startDateOfPid: pidString [
	"Empty when the process is gone"

	| command result |
	command := SPXCommand program: 'ps' arguments: { '-o'. 'lstart='. '-p'. pidString }.
	command environmentAt: 'LC_ALL' put: 'C'.
	result := command runIn: PhLSpawner current.
	result isSuccess ifFalse: [ ^ '' ].
	^ self startDateFrom: result stdoutString
]
