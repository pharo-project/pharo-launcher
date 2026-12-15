Class {
	#name : 'PhLCliCommandTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'context',
		'launcherModel'
	],
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'asserting' }
PhLCliCommandTest >> assertCommand: commandArgsArray toPrintHelpWith: printHelpString [

	"reset output and check that result of command contains expected print help string"
	self outputReset.
	self runCommand: commandArgsArray.	 
	self assertSuccess.
	self assert: (self outputString includesSubstring: printHelpString).
]

{ #category : 'asserting' }
PhLCliCommandTest >> assertFailure [
	self deny: context exitStatus equals: 0
]

{ #category : 'asserting' }
PhLCliCommandTest >> assertSuccess [
	self assert: context exitStatus equals: 0.
	self assert: self errorString equals: ''
]

{ #category : 'accessing' }
PhLCliCommandTest >> context [
	^ context ifNil: [ context := ClapContext specification: PhLCliCommand launcherCommand ]
]

{ #category : 'accessing' }
PhLCliCommandTest >> defaultTemplateCategoryName [

	^ PhLTemplateGroupRepository new defaultTemplateCategoryName
]

{ #category : 'accessing' }
PhLCliCommandTest >> errorString [
	^ context stdio stderr contents utf8Decoded
]

{ #category : 'accessing' }
PhLCliCommandTest >> launcherConfigurationContentForTestsIn: aDirectory [
	"Paths as STON strings: the backslashes of Windows paths are escaped"

	| path |
	path := [ :aRelativePath | STON toString: aDirectory fullName , aRelativePath ].
	^ 'PharoLauncherCLIConfiguration \{
	#imagesDirectory : FILE [ {1} ],
	#vmsDirectory : FILE [ {2} ],
	#templateSourcesFileLocation : FILE [ {3} ],
	#launchImageFromALoginShell : true,
	#initScriptsDirectory : FILE [ {4} ]
\}' format: {
			  (path value: '/Pharo/images').
			  (path value: '/Pharo/vms').
			  (path value: '/Pharo').
			  (path value: '/Pharo/scripts') }
]

{ #category : 'running' }
PhLCliCommandTest >> launcherConfigurationForTestsIn: aDirectory named: configurationFileName [

	aDirectory ensureCreateDirectory.
	aDirectory / configurationFileName writeStreamDo: [ :stream |
		stream nextPutAll:
			(self launcherConfigurationContentForTestsIn: aDirectory) ].
		
	^ aDirectory / configurationFileName
]

{ #category : 'accessing' }
PhLCliCommandTest >> launcherModel [
	^ launcherModel
]

{ #category : 'resetting' }
PhLCliCommandTest >> outputReset [
	"this is for test purposes only, to have clear output, when asserting contents"
	self context stdio stdout resetContents
]

{ #category : 'accessing' }
PhLCliCommandTest >> outputString [
	^ context stdio stdout contents utf8Decoded
]

{ #category : 'private' }
PhLCliCommandTest >> performTest [ 

	PhLCliCommand 
		launcherModelInitializationBlock: [ :command |
			command pharoLauncherModel: launcherModel.
			command templateSourcesChecker: (MockObject on: #checkForUpdates).
			launcherModel consoleInputRequest outputStream: command context stdout ]
		during: [ super performTest ]
]

{ #category : 'process actions' }
PhLCliCommandTest >> runCommand: args [
	^ (self context arguments: args) execute.
]

{ #category : 'running' }
PhLCliCommandTest >> setUp [

	super setUp.
	launcherModel := PharoLauncherCLIModel fromDefaultConfiguration.
	launcherModel consoleInputRequest: ConsoleInputRequestMock new.
]

{ #category : 'tests' }
PhLCliCommandTest >> testCommandUseDefaultConfigurationWhenNoConfigurationSpecified [

	| command defaultConfig |
	
	command := (PhLCliCommand asCliCommand activationWith: #('launcher' )) command.
	defaultConfig := PharoLauncherCLIConfiguration defaultConfiguration.

	self assert: command pharoLauncherModel configuration equals: defaultConfig
]

{ #category : 'tests' }
PhLCliCommandTest >> testCommandUseProvidedConfigurationWhenConfigurationSpecified [

	| command configurationFile |
	configurationFile := self
		                     launcherConfigurationForTestsIn: FileLocator temp
		                     named: 'my-config.ston'.
	command := (PhLCliCommand asCliCommand activationWith:{ 'launcher'. '--configuration'. configurationFile fullName })
		           command.
	command execute.

	self
		assert: command pharoLauncherModel configuration
		equals: (PharoLauncherCLIConfiguration configurationFromFile: configurationFile)
]

{ #category : 'tests' }
PhLCliCommandTest >> testCommandWhenBadConfigurationSpecified [

	| command configurationFile |
	
	configurationFile := (FileLocator temp / 'my-config.ston').
	configurationFile writeStreamDo: [ :stream | stream nextPutAll: 'BAD config!' ].
	command := (PhLCliCommand asCliCommand activationWith:{ 'launcher'. '--configuration'. configurationFile fullName })
		           command.
		
	self should: [ command execute ] raise: PhLInvalidConfiguration
]

{ #category : 'tests' }
PhLCliCommandTest >> testExecuteLauncherCommandToPrintHelp [
	|expectedPrintout|
	expectedPrintout := 'This is command line interface of Pharo Launcher'.
	
	self assertCommand: #('launcher') toPrintHelpWith: expectedPrintout.
	self assertCommand: #('launcher' 'help') toPrintHelpWith: expectedPrintout.
	self assertCommand: #('launcher' '--help') toPrintHelpWith: expectedPrintout.

]

{ #category : 'tests' }
PhLCliCommandTest >> testExecuteLauncherCommandToPrintVersion [
	|expectedPrintout|
	expectedPrintout := PhLAboutCommand new launcherVersion.
	
	self assertCommand: #('launcher' '--version') toPrintHelpWith: expectedPrintout.

]

{ #category : 'tests' }
PhLCliCommandTest >> testFilterPrintAttributesFromShouldReturnCollectionWithFirstElementWhenBriefFlagEnabled [
	
	| aCommand cmdSpec|
	
	cmdSpec := PhLCliCommand asCliCommand.
	PhLCliCommand addBriefFlagTo: cmdSpec.
	aCommand := (cmdSpec activationWith: #('launcher' '--brief')) command.

	self assert: (aCommand filterPrintAttributesFrom: #(1 2 3)) equals: #(1).
]

{ #category : 'tests' }
PhLCliCommandTest >> testFilterPrintAttributesFromShouldReturnOriginalCollectionWhenNoBriefFlag [
	
	| aCommand |
	
	aCommand := (PhLCliCommand asCliCommand activationWith: #('launcher' )) command.

	"filter without brief flag should return original collection"
	self assert: (aCommand filterPrintAttributesFrom: #(1 2 3)) equals: #(1 2 3).
]

{ #category : 'tests' }
PhLCliCommandTest >> testHasFlag [

	"implicit value of not implemented command bool argument is false"
	| aCommand |
	aCommand := (PhLCliCommand asCliCommand activationWith: #('launcher' '--help')) command.
	self deny: (aCommand hasFlag: #someRandomID).
	
	"help flag should return true"
	self assert: (aCommand hasFlag: #help).
]

{ #category : 'tests' }
PhLCliCommandTest >> testImplicitDelimiterIsColonWhenRowModeActive [
	
	| aCommand cmdSpec|
	
	cmdSpec := PhLCliCommand asCliCommand.
	PhLCliCommand addRowModeFlagTo: cmdSpec.
	aCommand := (cmdSpec activationWith: #('launcher' '--rowMode')) command.
	"when using row mode, implicit delimiter should be colon with space"
	self assert: aCommand implicitDelimiter equals: ': '.
]

{ #category : 'tests' }
PhLCliCommandTest >> testImplicitDelimiterIsSpace [
	
	| aCommand |
	aCommand := (PhLCliCommand asCliCommand activationWith: #('launcher' )) command.
	"when column mode is used, implicit delimiter is space"
	self assert: aCommand implicitDelimiter equals: ' '.
]

{ #category : 'tests' }
PhLCliCommandTest >> testIsProductionCommandClass [

	"test whether production classes are correctly set, mock should return false"
	self assert: PhLCliCommand isProductionCommandClass.
	self deny: PhLCliCommandMock isProductionCommandClass.
]

{ #category : 'tests' }
PhLCliCommandTest >> testPositionalWithValue [

	"implicit value of not implemented/missing flag with parameter should return nil"
	| aCommand cmdSpec |

	cmdSpec := PhLCliCommand asCliCommand.
	aCommand := (cmdSpec activationWith: #('launcher')) command.
	
	self should: [aCommand positional: #someRandomID] raise: NotFound description: 'Exception expected when asking positional for unknown flag'.
	
	"now implement delimiter flag and test for value"
	PhLCliCommand addDelimiterFlagTo: cmdSpec.
	aCommand := (cmdSpec activationWith: #('launcher' '--delimiter' 'something')) command.
	self assert: (aCommand positional: #delimiter) equals: 'something'.
	
	"now test - when value is not present"
	aCommand := (cmdSpec activationWith: #('launcher' '--delimiter')) command.
	self assert: (aCommand positional: #delimiter) equals: aCommand implicitDelimiter.
]

{ #category : 'printing' }
PhLCliCommandTest >> validationReportFor: args [

	self context arguments: args; match.
	^ self context allValidations
]
