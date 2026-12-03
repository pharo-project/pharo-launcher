Class {
	#name : 'PhLCopyLaunchCommandTest',
	#superclass : 'PhLTestCase',
	#traits : 'TPhLVirtualMachineTestUtil',
	#classTraits : 'TPhLVirtualMachineTestUtil classTrait',
	#instVars : [
		'presenter'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'running' }
PhLCopyLaunchCommandTest >> setUp [
	super setUp.
	self createVmNamed: '70-x64'. "the VM of the image is not downloaded"
	presenter := PhLTestImagesPresenter new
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
	self assert:
		(commandString beginsWith: 'bash -c ''cd "/TestImage" && ').
	self assert: (commandString endsWith:
			 ' "/TestImage/TestImage.image" --no-default-preferences''')
]
