Class {
	#name : 'PhLCopyLaunchCommandTest',
	#superclass : 'PhLTestCase',
	#traits : 'TPhLVirtualMachineTestUtil',
	#classTraits : 'TPhLVirtualMachineTestUtil classTrait',
	#instVars : [
		'presenter',
		'launchInALoginShellBackup'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'running' }
PhLCopyLaunchCommandTest >> setUp [
	super setUp.
	launchInALoginShellBackup := PhLDefaultLaunchConfiguration launchInALoginShell.
	PhLDefaultLaunchConfiguration launchInALoginShell: false.
	self createVmNamed: '70-x64'. "the VM of the image is not downloaded"
	presenter := PhLTestImagesPresenter new
]

{ #category : 'running' }
PhLCopyLaunchCommandTest >> tearDown [

	PhLDefaultLaunchConfiguration launchInALoginShell: launchInALoginShellBackup.
	super tearDown
]

{ #category : 'tests' }
PhLCopyLaunchCommandTest >> testCanCopyImageLaunchCommand [
	| image config commandString |
	
	image := presenter singleImage.
	config := image defaultLaunchConfiguration
		          doNotUseSettings;
		          yourself.
	image launchConfigurations: { config }.
	presenter updateImageDetails.
	
	PhLCopyLaunchCommand new
		context: presenter;
		execute.
		
	commandString := Clipboard clipboardText asString.
	"cmd.exe needs /d to change the drive too. The working directory is a path of the disk, with backslashes on Windows, while the image is in memory"
	self
		assert: (commandString beginsWith: (OSPlatform current isWindows ifTrue: [ 'cd /d ' ] ifFalse: [ 'cd ' ]) , '/TestImage' asFileReference fullName , ' && ')
		description: 'Copied: ' , commandString.
	self
		assert: (commandString endsWith: ' /TestImage/TestImage.image --no-default-preferences')
		description: 'Copied: ' , commandString
]
