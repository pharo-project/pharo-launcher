"
Command to kill one image if given in option or all the images if the --all flag is set
"
Class {
	#name : 'PhLProcessKillCliCommand',
	#superclass : 'PhLProcessCliCommand',
	#category : 'PharoLauncher-CLI-Commands',
	#package : 'PharoLauncher-CLI',
	#tag : 'Commands'
}

{ #category : 'command line - arguments' }
PhLProcessKillCliCommand class >> addLauncherFlagsTo: aCommandSpec [
	
	aCommandSpec 
		addFlag: #all 
		description: 'Determines whether to kill all running Pharo image processes.'
]

{ #category : 'command line - arguments' }
PhLProcessKillCliCommand class >> addLauncherPositionalsTo: aCommandSpec [

	(aCommandSpec 
		addPositional: #existingImageName 
		description: 'Specifies the local image name to kill its process.')
	implicitMeaning: [ :arg :app | self raiseMissingImageToKill]
]

{ #category : 'command line - converting' }
PhLProcessKillCliCommand class >> asCliCommand [
	^ self newLauncherCommandSpec: #kill 
]

{ #category : 'command line - description' }
PhLProcessKillCliCommand class >> launcherCmdDescription [

	^ 'Kills the running process(es) of given local image.'
]

{ #category : 'error signalling' }
PhLProcessKillCliCommand class >> raiseMissingImageToKill [

	^ NotFound signal: 'An argument is missing, please specify the local image name to kill it process.'
]

{ #category : 'command execution' }
PhLProcessKillCliCommand >> basicExecute [
	"currently unsupported on Windows"
	self checkOS.

	^ self killProcesses: self pidsOfImagesToKill

]

{ #category : 'testing' }
PhLProcessKillCliCommand >> hasAllFlag [

	^ self hasFlag: #all
]

{ #category : 'accessing' }
PhLProcessKillCliCommand >> imageName [

	^ self positional: #existingImageName
]

{ #category : 'command execution' }
PhLProcessKillCliCommand >> killProcesses: somePids [

	somePids ifEmpty: [ ^ PhLProcessCommandError signal: 'No running Pharo image to kill.' ].
	^ self outputOf: (SPXCommand program: 'kill' arguments: somePids)
]

{ #category : 'command execution' }
PhLProcessKillCliCommand >> pidsOfImagesToKill [

	^ self pidsOfImagesToKillAmong: self runningImageEntries
]

{ #category : 'private' }
PhLProcessKillCliCommand >> pidsOfImagesToKillAmong: someProcessListEntries [

	^ (self hasAllFlag
		   ifTrue: [ someProcessListEntries ]
		   ifFalse: [
			   | imageName |
			   imageName := self imageName.
			   someProcessListEntries select: [ :entry | entry commandLineIncludes: imageName ] ])
		  collect: [ :entry | entry pidString ]
]
