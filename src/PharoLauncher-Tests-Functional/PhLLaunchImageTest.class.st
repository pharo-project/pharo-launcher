Class {
	#name : 'PhLLaunchImageTest',
	#superclass : 'TestCase',
	#instVars : [
		'launchInALoginShellBackup',
		'imageDir',
		'vmStoreBackup',
		'tempVmStoreFolder',
		'resultDir',
		'process'
	],
	#category : 'PharoLauncher-Tests-Functional',
	#package : 'PharoLauncher-Tests-Functional'
}

{ #category : 'utils' }
PhLLaunchImageTest >> addHeadlessVmArgumentTo: aLaunchConfiguration [

	aLaunchConfiguration vmArguments: (aLaunchConfiguration vmArguments copyWith: '--headless')
]

{ #category : 'tests' }
PhLLaunchImageTest >> copyCurrentImageToTestDir [
	| image |
	
	FileLocator image copyTo: imageDir / FileLocator image basename.
	image := PhLImage location: imageDir / FileLocator image basename.
	
	"avoid to download a compatible VM to determine image pharo version"
	image vmManager imageVersionFile writeStreamDo: [ :stream | 
		stream
			nextPutAll: SystemVersion current major asString;
			nextPutAll: SystemVersion current minor asString ].
		
	^ image
		
	

]

{ #category : 'utils' }
PhLLaunchImageTest >> copyCurrentVmTo: aDirectory [
	| vmDirectory vmId |

	vmDirectory := Smalltalk vmDirectory asFileReference.
	vmId := self currentVmId.
	vmDirectory basename = 'pharo-vm'
		ifTrue: [ vmDirectory renameTo: vmId ].
	
	LibC runCommand: 'cp -R ' , vmDirectory fullName , ' ' , aDirectory fullName, '/' , vmId
]

{ #category : 'running' }
PhLLaunchImageTest >> launchHeadless: anImage [

	| config |
	config := anImage defaultLaunchConfiguration asLaunchConfiguration.
	self addHeadlessVmArgumentTo: config.
	^ anImage launchWithConfiguration: config
]

{ #category : 'utils' }
PhLLaunchImageTest >> currentVm [
	"The VM running the tests, copied to the VM store in #setUp: no download needed"

	^ PhLVirtualMachineManager new virtualMachines
		detect: [ :each | each id = self currentVmId ]
		ifNone: [ self fail: 'cannot find VM!' ]
]

{ #category : 'utils' }
PhLLaunchImageTest >> currentVmId [

	^ SystemVersion current major asString , SystemVersion current minor asString , '-x64'
]

{ #category : 'running' }
PhLLaunchImageTest >> setUp [

	| uuid |
	super setUp.
	launchInALoginShellBackup := PhLDefaultLaunchConfiguration
		                             launchInALoginShell.
	PhLDefaultLaunchConfiguration launchInALoginShell: false.
	uuid := UUID new asString.
	imageDir := FileLocator temp / 'Yann-Gaël Bérès' , uuid.
	self deny: imageDir exists.
	imageDir ensureCreateDirectory.
	vmStoreBackup := PhLVirtualMachineManager vmStore.
	tempVmStoreFolder := FileLocator temp / self class name , uuid.
	PhLVirtualMachineManager vmStore: tempVmStoreFolder.
	self copyCurrentVmTo: tempVmStoreFolder
]

{ #category : 'running' }
PhLLaunchImageTest >> tearDown [ 
	PhLLaunchConfiguration launchInALoginShell: launchInALoginShellBackup.
	PhLVirtualMachineManager vmStore: vmStoreBackup.
	process ifNotNil: [ process isRunning ifTrue: [ process terminate ] ].
	tempVmStoreFolder ensureDeleteAll.
	"To avoid random bugs with DirectoryIsNotEmpty error on CI"
	OSPlatform current isWindows
		ifTrue: [ imageDir ensureDeleteAll ]
		ifFalse: [ LibC runCommand: 'rm -rf ', imageDir fullName. ].
	super tearDown
]

{ #category : 'tests' }
PhLLaunchImageTest >> testArchitectureErrorSignaledWhenTryingToRun32BitImageOn64BitOnlyOS [
	| image |
	image := PhLOsXCatalinaTestImage example32.
	
	self 
		should: [ process := image launchWithConfiguration: nil ]
		raise: PhLArchitectureError
	

]

{ #category : 'tests' }
PhLLaunchImageTest >> testCanLaunchImageWithNonAsciiCharacters [

	| image |
	image := self copyCurrentImageToTestDir.

	process := self launchHeadless: image.
	2 seconds wait. "let time to the process to be launched, else test cleanup will interfer with process launch"

	"ensure image determination succeeded"
	self
		assert: (imageDir / PhLImage versionFileName) contents
		equals: SystemVersion current major asString
			, SystemVersion current minor asString

	"image is run but tearDown could delete the image before it is run leading to the dialog to choose the image"
	"for now, no simple way to test that the image is actually launched"
]

{ #category : 'tests' }
PhLLaunchImageTest >> testCanLaunchImageWithNonAsciiCharactersUsingLoginShell [
	
	PhLLaunchConfiguration launchInALoginShell: true.
	self testCanLaunchImageWithNonAsciiCharacters.
]

{ #category : 'tests' }
PhLLaunchImageTest >> testCanRun64bitImageOn64BitOnlyOS [
	| image64 config commandToEval |
	image64 := PhLOsXCatalinaTestImage example.
	commandToEval := '"''' , imageDir fullName , '/result'' asFileReference writeStreamDo:[ :s | s nextPutAll: (1 + 1) asString ]"'.
	config := image64 defaultLaunchConfiguration asLaunchConfiguration.
	config
		vm: self currentVm;
		imageArguments: {'eval' . commandToEval}.
	self addHeadlessVmArgumentTo: config.
	
	self 
		shouldnt: [ process := image64 launchWithConfiguration: config ]
		raise: PhLArchitectureError
	
	

]

{ #category : 'tests' }
PhLLaunchImageTest >> testLaunchImageSetShouldRunInitilizationScriptToFalse [
	| image |
	
	image := self copyCurrentImageToTestDir.
	
	process := self launchHeadless: image.
	2 seconds wait. "let time to the process to be launched, else test cleanup will interfer with process launch"
	
	image := PhLImage location: imageDir / FileLocator image basename. "read image metadata from disk"
	self deny: image shouldRunInitializationScript.
]
