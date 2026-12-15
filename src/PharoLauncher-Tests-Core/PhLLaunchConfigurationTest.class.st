Class {
	#name : 'PhLLaunchConfigurationTest',
	#superclass : 'PhLImageTest',
	#instVars : [
		'launchInALoginShellBackup'
	],
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'running' }
PhLLaunchConfigurationTest >> setUp [

	super setUp.
	launchInALoginShellBackup := PhLDefaultLaunchConfiguration launchInALoginShell.
	PhLDefaultLaunchConfiguration launchInALoginShell: false
]

{ #category : 'running' }
PhLLaunchConfigurationTest >> tearDown [

	PhLDefaultLaunchConfiguration launchInALoginShell: launchInALoginShellBackup.
	super tearDown
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> installVmOf: aLaunchConfiguration [

	self installVmOf: aLaunchConfiguration exeHeader: self vmMac64bitHeader
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> installVmOf: aLaunchConfiguration exeHeader: bytes [
	"The VM has an executable, so that it is not downloaded, but this executable cannot be run"

	| vmFile |
	vmFile := self newVMWith: bytes.
	aLaunchConfiguration vm
		executable: vmFile;
		vmBinary: vmFile
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> newVMWith: bytes [

	| file |
	file := self vmStoreRoot / (UUID new asString , '-vm.bin').
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ].
	^ file
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> newVm: id exeHeader: bytes [

	| vmFile |
	vmFile := self newVMWith: bytes.

	^ (PhLVirtualMachine id: id)
		executable: vmFile;
		vmBinary: vmFile;
		yourself
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> pharo80HeadlessVm [
	^ (PhLVirtualMachine id: '80-x64-headless')
			beHeadless;
			beLatest;
			be64bits;
			yourself
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> runningVm [
	"Builds a VM descriptor pointing at the currently running Pharo VM binary.
	This VM is always present on the host and matches its architecture, so it
	avoids any HTTP download and keeps the test deterministic."

	| vmBinary |
	vmBinary := Smalltalk vmBinary.
	^ (PhLVirtualMachine id: '110-x64')
		be64bits;
		executable: vmBinary;
		vmBinary: vmBinary;
		yourself
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCanBeLaunchedWhenVmAvailable [
	| launchConfig vm |
	
	self writeIntoVersionFile: '110'.
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self runningVm.
	launchConfig vm: vm.
	
	self assert: launchConfig canBeLaunched
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testCanGetDefaultVm [
	| launchConfig vm |
	launchConfig := PhLDefaultLaunchConfiguration withImage: image.
	
	vm := launchConfig vm.
	
	self assert: (vm isKindOf: PhLVirtualMachine).
	self 
		assert: vm id
		equals: image pharoVersion, '-x64'.
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testCanGetDefaultVmWhenVMNotListedInVmManager [
	| launchConfig vm |
	image pharoVersion: '770'.
	launchConfig := PhLDefaultLaunchConfiguration withImage: image.

	vm := launchConfig vm.
	
	self assert: (vm isKindOf: PhLVirtualMachine).
	self 
		assert: vm id
		equals: '770-x64'.
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testCanSerializeLaunchConfiguration [
	| launchConfig deserializedConfig |
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	launchConfig vm executable: 'pharo'.
	launchConfig
		vmArguments: #(1 2 3);
		imageArguments: #(#A #B).
	
	deserializedConfig := STON fromString: (STON toStringPretty: launchConfig).
	
	self
		assert: deserializedConfig name 
		equals: launchConfig name.
	self
		assertCollection: deserializedConfig vmArguments
		hasSameElements: launchConfig vmArguments.
	self
		assertCollection: deserializedConfig imageArguments
		hasSameElements: launchConfig imageArguments.
	self 
		assert: deserializedConfig vm
		equals: launchConfig vm
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCannotLaunchWhen32bitVmFoundAnd64bitArchitectureExpected [
	| launchConfig vm |
	self skipOnWindows.
	
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self newVm: '110-x64' exeHeader: self vmMac32bitHeader.
	vm be64bits.
	launchConfig vm: vm.
	
	self deny: launchConfig vm isValidForArchitecture.
	self deny: launchConfig canBeLaunched
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCannotLaunchWhen64bitVmFoundAnd32bitArchitectureExpected [
	| launchConfig vm |
	self skipOnWindows.
	
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self newVm: '110-x86' exeHeader: self vmMac64bitHeader.
	launchConfig vm: vm.
	
	self deny: launchConfig vm isValidForArchitecture.
	self deny: launchConfig canBeLaunched
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCannotLaunchWhenArmVmFoundAndIntelVmArchitectureDetected [
	| launchConfig vm |
	self skipOnWindows.
	
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self newVm: '110-x64' exeHeader: self vmMacArm64bitHeader.
	vm be64bits.
	launchConfig vm: vm.
	
	self useIntel64OsArchitectureDuring: [ 
		self deny: launchConfig canBeLaunched ]
		
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCannotLaunchWhenVmFoundNotExecutable [
	| launchConfig vm |
	self skipOnWindows.
	
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self newVm: '110-x86' exeHeader: #[0 1 2 3].
	launchConfig vm: vm.
	
	self deny: launchConfig vm isValidForArchitecture.
	self deny: launchConfig canBeLaunched
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testCannotLaunchWhenVmNotValidForArchitecture [
	| launchConfig |
	self skipOnWindows.
	
	self writeIntoVersionFile: '11'.
	image pharoVersion: nil.
	launchConfig := PhLDefaultLaunchConfiguration withImage: image.
	self installVmOf: launchConfig exeHeader: self vmMac32bitHeader. "no 64-bit VM for Pharo 1.1"
	
	self deny: launchConfig vm isValidForArchitecture.
	self deny: launchConfig canBeLaunched
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testDefaultConfigurationWorkingDirectory [
	| dir config |
	dir := fs / 'foo' / 'bar'.
	config := PhLDefaultLaunchConfiguration new
		workingDirectory: dir.

	self assert: config workingDirectory equals: dir
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> launchCommandOn: anOSPlatform loginShell: aBoolean [

	| launchConfig command |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	launchConfig := image defaultLaunchConfiguration.
	self installVmOf: launchConfig.
	OSPlatform usePlatform: anOSPlatform during: [
		command := PhLLaunchImageProcessConfigurator new
			           launchConfiguration: launchConfig;
			           launchInALoginShell: aBoolean;
			           visit ].
	^ command
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandOnLinuxSetsTheEnvironmentOfTheVm [

	| command variables |
	command := self launchCommandOn: UnixPlatform new loginShell: false.

	variables := command environmentFrom: Dictionary new.
	self assert: (variables includes: 'SQUEAK_PLUGINS=').
	self assert: (variables anySatisfy: [ :each |
			 each beginsWith: 'LD_LIBRARY_PATH=' , command program asFileReference parent fullName ])
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandLeavesOutTheWindowDriverOfTheLauncher [

	{ UnixPlatform new. MacOSXPlatform new. WinPlatform new } do: [ :platform |
		| command |
		command := self launchCommandOn: platform loginShell: false.
		self
			assert: (command environmentFrom: { 'PHARO_WINDOW_DRIVER' -> 'OSGtkDriver' } asDictionary)
				 asArray
			equals: (command environmentFrom: Dictionary new) asArray ]
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandOnWindowsIgnoresTheLoginShell [

	| command |
	command := self launchCommandOn: WinPlatform new loginShell: true.

	self assert: command program equals: (command argumentVector first).
	self deny: (command arguments includes: '-l')
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandRunsTheVmDirectly [

	| command |
	command := self launchCommandOn: MacOSXPlatform new loginShell: false.

	self assert: (command program endsWith: '-vm.bin').
	self assert: command arguments equals: { image imageFile pathString }
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandRunsTheVmFromALoginShell [

	| command |
	command := self launchCommandOn: MacOSXPlatform new loginShell: true.

	self assert: (command arguments first: 2) equals: #( '-l' '-c' ).
	self assert: (command arguments third includesSubstring: 'env -u PHARO_WINDOW_DRIVER')
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchCommandUnquotesArguments [
	"Arguments saved when they were given to a shell may be surrounded with double quotes"

	| command launchConfig |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	launchConfig := image defaultLaunchConfiguration asLaunchConfiguration.
	launchConfig
		vmArguments: #( '"--logLevel=4"' );
		imageArguments: #( '"my argument"' 'plain' '"' ).
	self installVmOf: launchConfig.

	command := launchConfig launchCommand.

	self assert: (command arguments includes: '--logLevel=4').
	self assert: (command arguments last: 3) equals: #( 'my argument' 'plain' '"' )
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchProcessDoesNotHaveInitializationScriptArgumentsIfInitializationScriptIsNil [
	| command launchConfig arguments |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	launchConfig := image defaultLaunchConfiguration.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	arguments := command argumentVector.
	
	self 
		assert: arguments size
	 	equals: 2.
	self deny: (arguments includes: 'eval').
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchProcessDoesNotHaveInitializationScriptArgumentsIfInitializationScriptShouldNotBeRun [
	| command launchConfig arguments |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	image 
		initializationScript: (FileSystem memory root / 'foo.st') asFileReference;
		doNotRunInitializationScript.
	launchConfig := image defaultLaunchConfiguration.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	arguments := command argumentVector.
	
	self 
		assert: arguments size
	 	equals: 2.
	self deny: (arguments includesAny: #('eval' '/foo.st')).
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchProcessHasImageArguments [
	| command launchConfig |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	launchConfig := image defaultLaunchConfiguration asLaunchConfiguration.
	launchConfig imageArguments: #( 1 2 3 ).
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	
	self assert: (command arguments includesAll: #( '1' '2' '3' )).
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchProcessHasInitializationScriptArgumentsIfInitializationScriptNotNil [
	| command launchConfig |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	image initializationScript: (FileSystem memory root / 'foo.st') asFileReference.
	launchConfig := image defaultLaunchConfiguration.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	
	self 
		assert: (command arguments last: 2)
	 	equals: #('eval' '/foo.st').
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchProcessHasVmArguments [
	| command launchConfig |
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '80' ].
	launchConfig := image defaultLaunchConfiguration asLaunchConfiguration.
	launchConfig 
		doNotUseSettings;
		vm: self pharo80HeadlessVm.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	
	self assert: (command arguments includes: PhLVirtualMachine headlessOptionString)
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchWitSettingsDoesNotHaveNoPreferencesFlag [
	| command launchConfig |
	image := PhLImage example.
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '70' ].
	launchConfig := image defaultLaunchConfiguration.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	
	self deny: (command arguments includes: '--no-default-preferences')
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchWithoutSettingsDoesNotHavePreferencesFlagIfNotSupportedByImage [
	| command launchConfig |
	image := PhLImage example32.
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '20' ].
	launchConfig := image defaultLaunchConfiguration.
	launchConfig doNotUseSettings.
	[ self installVmOf: launchConfig ]
		on: PhLArchitectureMismatchWarning 
		do: [ :error | error resume. "ignore" ].
	
	command := launchConfig launchCommand.
	
	self deny: (command arguments includes: '--no-default-preferences')
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testImageLaunchWithoutSettingsHasNoPreferencesFlag [
	| command launchConfig |
	image := PhLImage example.
	image versionFile writeStreamDo: [ :stream | stream nextPutAll: '70' ].
	launchConfig := image defaultLaunchConfiguration.
	launchConfig doNotUseSettings.
	self installVmOf: launchConfig.
	
	command := launchConfig launchCommand.
	
	self assert: (command arguments includes: '--no-default-preferences')
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testProcessWithExplicitWorkingDirectory [
	| dir config configurator |
	dir := fs / 'foo' / 'bar'.
	config := PhLLaunchConfiguration new
		workingDirectory: dir.
	configurator := PhLLaunchImageProcessConfigurator new 
		launchConfiguration: config;
		yourself.
	
	self assert: configurator workingDirectory equals: dir
]

{ #category : 'tests' }
PhLLaunchConfigurationTest >> testVmHasSameVmManagerAsImage [
	| launchConfig |
	launchConfig := PhLDefaultLaunchConfiguration withImage: image.
	launchConfig vm executable: 'pharo'.
	
	self 
		assert: launchConfig image vmManager
		identicalTo: launchConfig vm manager
]

{ #category : 'tests - canBeLaunched' }
PhLLaunchConfigurationTest >> testWarningRaisedWhenIntelVmFoundAndArmVmArchitectureDetected [
	| launchConfig vm |
	self skipOnWindows.
	
	launchConfig := (PhLDefaultLaunchConfiguration withImage: image) asLaunchConfiguration.
	vm := self newVm: '110-x64' exeHeader: self vmMac64bitHeader.
	vm be64bits.
	launchConfig vm: vm.
	
	self useArmOsArchitectureDuring: [ 
		self 
			should: [launchConfig canBeLaunched ]
			raise: PhLTranslatedModeWarning ]
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> skipOnWindows [
	"The architecture of a VM is not checked on Windows: WinPlatform>>isValid: answers true"

	OSPlatform current isWindows ifTrue: [ self skip: 'No architecture check of the VM on Windows' ]
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> useArmOsArchitectureDuring: aBlock [
	
	self 
		useOsPlatform: MacOSXPlatform new
		architecture: 'arm64'
		during: aBlock
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> useIntel64OsArchitectureDuring: aBlock [
	
	self useOsArchitecture: 'x86_64' during: aBlock.
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> useOsArchitecture: architectureId during: aBlock [

	self
		useOsPlatform: OSPlatform current
		architecture: architectureId
		during: aBlock
]

{ #category : 'helper' }
PhLLaunchConfigurationTest >> useOsPlatform: osPlatform architecture: architectureId during: aBlock [
	
	| newOsPlatform |
	
	newOsPlatform := osPlatform class newAnonymousSubclass.
	newOsPlatform compile: 'processorArchitecture ^ ''' , architectureId , ''''.
	OSPlatform usePlatform: newOsPlatform new during: aBlock
]

{ #category : 'tests - data' }
PhLLaunchConfigurationTest >> vmMac32bitHeader [

	^ #[206 250 237 254 7 0 0 0 3 0 0 0 2 0 0 0 26 0 0 0 128 14 0 0 133 0 0 1 1 0 0 0
56 0 0 0 95 95 80 65 71 69 90 69 82 79 0 0 0 0]
]

{ #category : 'tests - data' }
PhLLaunchConfigurationTest >> vmMac64bitHeader [
	"for Intel processor"
	^ #[207 250 237 254 7 0 0 1 3 0 0 0 2 0 0 0 18 0 0 0 128 7 0 0 133 0 32 0 0 0 0 0
25 0 0 0 72 0 0 0 95 95 80 65 71 69 90 69 82 79]
]

{ #category : 'tests - data' }
PhLLaunchConfigurationTest >> vmMacArm64bitHeader [
	"for ARM processor"
	^ #[207 250 237 254 12 0 0 1 0 0 0 0 2 0 0 0 21 0 0 0 80 6 0 0 133 0 32 0 0 0 0 0
25 0 0 0 72 0 0 0 95 95 80 65 71 69 90 69 82 79]
]

{ #category : 'writing' }
PhLLaunchConfigurationTest >> writeIntoVersionFile: aString [
	(fs / PhLImage versionFileName)
		binaryWriteStreamDo: [ :stream | stream nextPutAll: aString ]
]
