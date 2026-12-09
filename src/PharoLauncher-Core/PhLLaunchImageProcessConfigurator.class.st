"
I build the Subprocess command that launches an image with a launch configuration: the virtual machine, its arguments and the environment variables the target OS platform needs.
When the configuration asks for it, the command runs from a login shell of the user, except on Windows.
"
Class {
	#name : 'PhLLaunchImageProcessConfigurator',
	#superclass : 'OSPlatformVisitor',
	#instVars : [
		'command',
		'launchInALoginShell',
		'launchConfiguration'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> arguments [

	^ Array streamContents: [ :arguments |
		  launchConfiguration vm isHeadless ifTrue: [ arguments nextPut: launchConfiguration vm class headlessOptionString ].
		  launchConfiguration vmArguments do: [ :each | arguments nextPut: (self unquoted: each) ].
		  arguments nextPut: self imageFile pathString.
		  self usePharoSettings ifFalse: [ arguments nextPut: '--no-default-preferences' ].
		  self putInitializationScriptArgumentsOn: arguments.
		  launchConfiguration imageArguments do: [ :each | arguments nextPut: (self unquoted: each) ] ]
]

{ #category : 'private - unix' }
PhLLaunchImageProcessConfigurator >> cleanLDLibraryPath [
	^ (self currentLDLibraryPaths
		reject: [ :path | path = FileLocator vmDirectory pathString ])

]

{ #category : 'private - unix' }
PhLLaunchImageProcessConfigurator >> currentLDLibraryPaths [
	^ (OSEnvironment current at: 'LD_LIBRARY_PATH' ifAbsent: [ '' ])
		substrings: ':'
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> imageFile [
	^ launchConfiguration image imageFile
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> launchConfiguration: aPhLLaunchConfiguration [
	launchConfiguration := aPhLLaunchConfiguration
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> launchInALoginShell [
	^ launchInALoginShell ifNil: [ launchConfiguration class launchInALoginShell ]
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> launchInALoginShell: anObject [
	launchInALoginShell := anObject
]

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> putInitializationScriptArgumentsOn: aStream [

	launchConfiguration image shouldRunInitializationScript ifFalse: [ ^ self ].
	launchConfiguration image initializationScript ifNotNil: [ :script |
		aStream
			nextPut: 'eval';
			nextPut: script fullName ]
]

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> unquoted: anArgument [
	"Arguments used to reach the VM through a shell, which removed the double quotes around them: configurations saved with such quotes keep working"

	| string |
	string := anArgument asString.
	^ (string size >= 2 and: [ string first = $" and: [ string last = $" ] ])
		  ifTrue: [ string allButFirst allButLast ]
		  ifFalse: [ string ]
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> usePharoSettings [
	^ launchConfiguration isUsingPharoSettings
]

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> useSDL2WindowDriver [
	"The launcher itself may run with another window driver, e.g. GTK in the mac app: the image must not inherit it"

	command environmentAt: 'PHARO_WINDOW_DRIVER' put: 'OSSDL2Driver'
]

{ #category : 'visiting' }
PhLLaunchImageProcessConfigurator >> visit [

	command := SPXCommand program: self vmPath arguments: self arguments.
	command workingDirectory: launchConfiguration workingDirectory pathString.
	super visit. "platform specific environment"
	^ (self launchInALoginShell and: [ OSPlatform current isWindows not ])
		  ifTrue: [ PhLLoginShell new wrap: command ]
		  ifFalse: [ command ]
]

{ #category : 'visiting' }
PhLLaunchImageProcessConfigurator >> visitGeneric: aPlatform [
	"Nothing to add"
]

{ #category : 'visiting' }
PhLLaunchImageProcessConfigurator >> visitMacOS: aPlatform [

	self useSDL2WindowDriver
]

{ #category : 'visiting' }
PhLLaunchImageProcessConfigurator >> visitUnix: aPlatform [

	command
		environmentAt: 'LD_LIBRARY_PATH' put: ($: join: (self cleanLDLibraryPath copyWithFirst: self vmDirectoryPath));
		environmentAt: 'SQUEAK_PLUGINS' put: ''.
	self useSDL2WindowDriver
]

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> vmDirectoryPath [
	^ self vmPath asFileReference parent fullName
]

{ #category : 'private' }
PhLLaunchImageProcessConfigurator >> vmPath [
	^ launchConfiguration vm executablePath
]

{ #category : 'accessing' }
PhLLaunchImageProcessConfigurator >> workingDirectory [
	^ launchConfiguration workingDirectory
]
