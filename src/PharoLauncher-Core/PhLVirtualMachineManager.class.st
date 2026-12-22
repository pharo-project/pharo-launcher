"
I'm in charge of selecting the appropriate Virtual Machine for a given image. If the required virtual machine is not found on disk, I will download it from http://files.pharo.org.
I determine the VM to use by reading the image file header.
"
Class {
	#name : 'PhLVirtualMachineManager',
	#superclass : 'Object',
	#instVars : [
		'imageFile',
		'imageFormatNumber',
		'imageVersion'
	],
	#classInstVars : [
		'vmStore'
	],
	#category : 'PharoLauncher-Core-Download',
	#package : 'PharoLauncher-Core',
	#tag : 'Download'
}

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> canUseSytemZip [
	"Whether an unzip program can be run. Not when Subprocess itself cannot run programs, e.g. without its C library."

	^ [
	  ((SPXCommand program: 'unzip' arguments: #( '-v' ))
		   stdout: SPXStreamWiring null;
		   stderr: SPXStreamWiring null;
		   runWithTimeout: 2 seconds in: PhLSpawner current) isSuccess ]
		  on: SPXError
		  do: [ false ]
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> extract: aZipFileReference replacing: aFolder [
	"The archive is extracted aside: the folder is left untouched if the extraction fails, or if it cannot be replaced.
	On Windows, a folder with files in use cannot be replaced, e.g. a virtual machine running an image."

	| extractionFolder |
	extractionFolder := aFolder parent / (aFolder basename , '.new').
	extractionFolder ensureDeleteAll.
	[
	self unzip: aZipFileReference to: extractionFolder.
	self replace: aFolder with: extractionFolder ] ifCurtailed: [ extractionFolder ensureDeleteAll ]
]

{ #category : 'private' }
PhLVirtualMachineManager class >> fetch: aVmUrl to: targetFile [
	"Download and extract the VM archive. Answer the stamp of the archive, nil if the server does not tell it.
	The VM records it, to be able to detect later that a newer archive is published: see PhLVirtualMachine>>#completeInstallationFrom:"

	| stamp |
	"Without the stamp, the VM is installed anyway: the next check will record the published one"
	stamp := [ PhLDownloadManager default stampOf: aVmUrl ]
		         on: PhLDownloadError
		         do: [ nil ].
	PhLDownloadManager default
		download: aVmUrl
		toFile: targetFile.
	self extract: targetFile replacing: targetFile parent / targetFile basenameWithoutExtension.
	^ stamp
]

{ #category : 'instance creation' }
PhLVirtualMachineManager class >> forImage: aPharoImagePathOrFileReference [
	^ self new 
		imageFile: aPharoImagePathOrFileReference asFileReference;
		yourself
		
		
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> imageFormat32bits [
	^ 6521
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> imageFormat64bits [
	^ 68021
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> imageFormat6504 [
	^ 6504
]

{ #category : 'querying' }
PhLVirtualMachineManager class >> imageFormatNumberFromFile: anImagePath [
	| imageFile |
	imageFile := anImagePath asFileReference.
	imageFile exists ifFalse: [
		self error: imageFile fullName, ' does not exist.' ].
	^ imageFile binaryReadStreamDo: [ :stream | self imageFormatNumberFromStream: stream ].

]

{ #category : 'private' }
PhLVirtualMachineManager class >> imageFormatNumberFromStream: aStream [
	| number |
	number := aStream nextLittleEndianNumber: 4.
	aStream close.
	^ number
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> imageFormatPreSpur [
	^ 6505
]

{ #category : 'testing' }
PhLVirtualMachineManager class >> is32bits: anImageFormatVersion [
	"32 bits Spur image format"

	^ anImageFormatVersion = self imageFormat32bits
]

{ #category : 'testing' }
PhLVirtualMachineManager class >> is64bits [
	^ self is64bits: Smalltalk image imageFormatVersion
]

{ #category : 'testing' }
PhLVirtualMachineManager class >> is64bits: anImageFormatVersion [
	"64 bits Spur image format"

	^ anImageFormatVersion = self imageFormat64bits
]

{ #category : 'testing' }
PhLVirtualMachineManager class >> isPreSpur: anImageFormatVersion [
	"Pre-Spur image format"

	^ anImageFormatVersion = self imageFormatPreSpur
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> move: aFileReference to: aTargetFileReference [
	"FileReference>>#moveTo: makes its receiver point to the target. Move a copy to keep the given references unchanged."

	aFileReference copy moveTo: aTargetFileReference
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> moveTo: aFolder filesOnlyIn: aReplacedFolder [
	"Keep what was added to the replaced folder, e.g. the sources files fetched for old Pharo versions."

	aReplacedFolder exists ifFalse: [ ^ self ].
	aReplacedFolder children
		reject: [ :file | (aFolder / file basename) exists ]
		thenDo: [ :file | file moveTo: aFolder / file basename ]
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> pharoUnzip: aZipFileReference to: outputDirectory [
	
	PharoLauncherApplication default 
		pushProgress: ('Unzipping {1}' format: { aZipFileReference basename })
		with: [ :bar |
			ZipArchive new
				readFrom: aZipFileReference;
				extractAllTo: outputDirectory 
					informing: bar 
					overwrite: true ]
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> replace: aFolder with: aNewFolder [
	"A background check must not write the metadata of the VM while its folder is moved"

	PhLVmMetadata critical: [
		| replacedFolder |
		replacedFolder := aFolder parent / (aFolder basename , '.old').
		replacedFolder ensureDeleteAll.
		aFolder exists ifTrue: [ self move: aFolder to: replacedFolder ].
		[ self move: aNewFolder to: aFolder ] ifCurtailed: [
			replacedFolder exists ifTrue: [ self move: replacedFolder to: aFolder ] ].
		self moveTo: aFolder filesOnlyIn: replacedFolder.
		replacedFolder ensureDeleteAll ]
]

{ #category : 'initialization' }
PhLVirtualMachineManager class >> reset [
	<script>
	vmStore := nil
]

{ #category : 'settings' }
PhLVirtualMachineManager class >> settingsOn: aBuilder [

	<systemsettings>
	<pharoLauncherSettings>
	(aBuilder setting: #vmStoreString)
		label: 'VMs Directory' translated;
		type: #Directory;
		groupName: #pharoLauncher;
		target: self;
		order: 50;
		defaultValue: FileLocator launcherUserFilesLocation / 'vms';
		description:
			'Path to the directory containing all the VMs to launch your Pharo images.'
			, String cr , 'You must have the read/write rights on this folder.'
			, String cr
			, 'NOTE: This path might need to escape some whitespace characters e.g. "/Pharo\ 3.0/Pharo".'
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> supportedImageFormat [
	"returns an image format corresponding to the current host OS"
	
	| os |
	os := OSPlatform current.
	
	^ (os isUnix32 or: [ os isWin32 ])
		ifTrue: [ self imageFormat32bits ]
		ifFalse: [ self imageFormat64bits ]
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> systemUnzip: aZipFileReference to: outputDirectory [
	"The list of the extracted files is discarded: on Windows, it can corrupt them.
	See https://github.com/pharo-project/pharo-launcher/issues/349"

	(SPXCommand program: 'unzip' arguments: {
			 '-o'.
			 '-d'.
			 outputDirectory fullName.
			 aZipFileReference fullName })
		stdout: SPXStreamWiring null;
		runCheckedIn: PhLSpawner current
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> unzip: aZipFileReference to: outputDirectory [
	"A program keeps the dates of the files and fails on a damaged archive, unlike the Pharo unzip"

	outputDirectory ensureCreateDirectory.
	self canUseSytemZip ifTrue: [ ^ self systemUnzip: aZipFileReference to: outputDirectory ].
	self windowsTar ifNotNil: [ :tar | ^ self unzip: aZipFileReference to: outputDirectory withTar: tar ].
	self pharoUnzip: aZipFileReference to: outputDirectory
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> unzip: aZipFileReference to: outputDirectory withTar: aTarExecutable [
	"aTarExecutable must read zip files, as the bsdtar of Windows and macOS do, not the GNU tar"

	(SPXCommand program: aTarExecutable fullName arguments: {
			 '-x'.
			 '-f'.
			 aZipFileReference fullName.
			 '-C'.
			 outputDirectory fullName })
		stdout: SPXStreamWiring null;
		runCheckedIn: PhLSpawner current
]

{ #category : 'unzipping' }
PhLVirtualMachineManager class >> windowsTar [
	"The tar of Windows, from Windows 10: unlike the GNU tar, it reads zip files. Nil on other systems, or when it is missing"

	| tar |
	OSPlatform current isWindows ifFalse: [ ^ nil ].
	tar := (OSEnvironment current at: 'SYSTEMROOT' ifAbsent: [ 'C:\Windows' ]) asFileReference / 'System32' / 'tar.exe'.
	^ tar isFile
		  ifTrue: [ tar ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> useVmStore: aDirectory during: aBlock [
	| vmStoreBackup |
	vmStoreBackup := vmStore.
	self vmStore: aDirectory asFileReference.
	[ aBlock value ]
	ensure: [ vmStore := vmStoreBackup ]
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> vmStore [
	^ vmStore ifNil: [ vmStore := (FileLocator launcherUserFilesLocation / 'vms') ensureCreateDirectory ]
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> vmStore: anObject [
	vmStore := anObject asFileReference.
	vmStore ensureCreateDirectory
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> vmStoreString [
	" Used to display a nice file url in settings browser"
	^ self vmStore pathString 
]

{ #category : 'accessing' }
PhLVirtualMachineManager class >> vmStoreString: aFileUrl [
	" Used to display a nice file url in settings browser"
	self vmStore: aFileUrl

]

{ #category : 'private - accessing' }
PhLVirtualMachineManager >> application [

	^ self context application
]

{ #category : 'querying' }
PhLVirtualMachineManager >> availableVirtualMachines [
	^ self availableVirtualMachinesIn: self vmStore
]

{ #category : 'private' }
PhLVirtualMachineManager >> availableVirtualMachinesIn: aFileReference [
	| vmsOnDisk |
	vmsOnDisk := Dictionary new.
	aFileReference ensureCreateDirectory.
	aFileReference directories
		reject: [ :entry | entry basename = 'private' ]
		thenDo: [ :entry | | vm |
			vm := PhLVirtualMachine directory: entry.
			vm manager: self.
			vm ifValid: [ vmsOnDisk at: entry basename put: vm ] ].
	^ vmsOnDisk
]

{ #category : 'private' }
PhLVirtualMachineManager >> checkImageArchitecture [
	"Only warn on 64-bit Linux"
	OSPlatform current isUnix64 ifFalse: [ ^ self ]. 
	
	" Most OS are now 64-bits. Do not warn if a Pharo Launcher 32-bit tries to run a 64-bit image. "	
	(self class is64bits and: [ self class is32bits: self imageFormatNumber ])
		ifTrue: [ PhLArchitectureMismatchWarning signalLauncherArch: '64-bit' imageArch: '32-bit' ]
]

{ #category : 'private - accessing' }
PhLVirtualMachineManager >> context [

	^ PhLCurrentContext value
]

{ #category : 'querying' }
PhLVirtualMachineManager >> defaultVirtualMachines [

	^ #('110-x64' '100-x64' '90-x64')
		collect: [ :id | 
			(PhLVirtualMachine id: id)
				be64bits;
				yourself ]
]

{ #category : 'querying' }
PhLVirtualMachineManager >> fetch: aVmUrl to: targetFile [
	
	PhLDownloadManager default 
		download: aVmUrl
		toFile: targetFile.
	self
		unzip: targetFile
		to: (targetFile parent / targetFile basenameWithoutExtension)
]

{ #category : 'private' }
PhLVirtualMachineManager >> fetchSourcesFiles [
	| previousVersion |
	"Do not download sources for Pharo versions > 70 as they come along with the image."
	self imageVersion asInteger >= 70
		ifTrue: [ ^ self ].
	self fetchSourcesFilesFor: self imageVersion.
	self imageVersion = '11' 
		ifTrue: [  ^ self ]. "No support for Pharo versions < 1.1"
	"Images for alpha/beta versions (Pharo < 70) require sources for the previous version of Pharo"
	previousVersion := self imageVersion asNumber - 10.
	"But the previous version for 61 is 50, not 51"
	self imageVersion = '61'
		ifTrue: [ previousVersion := 50 ].
	"Pharo 1.0 does not exists: 2.0 => 1.4 => 1.3 => 1.2 => 1.1"
	self imageVersion = '20'
		ifTrue: [ previousVersion := 14 ].
	previousVersion < 10
		ifTrue: [ previousVersion := previousVersion + 9 ]. "bad - 10, should have done -1"
	self fetchSourcesFilesFor: previousVersion asString
]

{ #category : 'private' }
PhLVirtualMachineManager >> fetchSourcesFilesFor: anImageVersionString [
	| vmFolder |
	
	vmFolder := anImageVersionString asInteger < 30
		ifTrue: [ self vmStore / self vmId ]
		ifFalse: [ (self availableVirtualMachines at: self vmId) vmFolder ].
	self fetchSourcesFilesFor: anImageVersionString in: vmFolder

]

{ #category : 'private' }
PhLVirtualMachineManager >> fetchSourcesFilesFor: anImageVersionString in: folder [
	[ | sourcesZip |
	sourcesZip := folder / ('sourcesV' , anImageVersionString , '.zip').
	PhLDownloadManager default
		download: (self sourcesFileUrlFor: anImageVersionString)
		toFile: sourcesZip.
	self class
		unzip: sourcesZip
		to: folder ]
		on: KeyNotFound
		do: [ self error: 'No Sources file available for ' , anImageVersionString , ' image.' ]
]

{ #category : 'private' }
PhLVirtualMachineManager >> fetchVm [

	| stamp |
	[ stamp := self class
		         fetch: self vmUrl
		         to: self vmStore / (self vmId , '.zip') ]
		on: KeyNotFound
		do: [ self error: 'No Virtual Machine available for ' , self imageVersion , ' image.' ].
	(PhLVirtualMachine new
		 id: self vmId;
		 manager: self;
		 yourself) completeInstallationFrom: stamp
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> flavour [
	^ ''
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageFile: anImagePathOrFileReference [
	imageFile := anImagePathOrFileReference asFileLocatorOrReference
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageFormatNumber [
	^ imageFormatNumber
		ifNil: [ imageFormatNumber := self class imageFormatNumberFromFile: imageFile ]
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageFormatNumber: anInteger [ 
	imageFormatNumber := anInteger
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageVersion [
	"get the Pharo version of the image"

	^ imageVersion ifNil: [ self imageVersionFromFile ]
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageVersion: aString [ 
	imageVersion := aString
]

{ #category : 'private' }
PhLVirtualMachineManager >> imageVersionFile [
	^ imageFile parent / PhLImage versionFileName
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> imageVersionFromFile [
	self imageVersionFile 
			readStreamDo: [ :stream | imageVersion := stream contents asInteger asString ]
			ifAbsent: [ PhLImageVersionFileNotFound signal: 
				('Cannot determine image version: image version file "{1}" not found!' format: { self imageVersionFile pathString }) ].
	^ imageVersion
]

{ #category : 'testing' }
PhLVirtualMachineManager >> is64bit [ 
	^ self class is64bits: self imageFormatNumber 
]

{ #category : 'testing' }
PhLVirtualMachineManager >> isPreSpur [
	^ self class isPreSpur: self imageFormatNumber
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> pharoVersion [
	^ self imageVersion
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> sourcesFileUrlFor: anImageVersionString [
	"$1: IMAGE_VERSION"
	^ 'https://files.pharo.org/get-files/{1}/sources.zip'
		format: {anImageVersionString}
]

{ #category : 'querying' }
PhLVirtualMachineManager >> unzip: aZipFileReference to: outputDirectory [
	
	outputDirectory ensureCreateDirectory.
	self canUseSytemZip
		ifTrue: [ self systemUnzip: aZipFileReference to: outputDirectory ]
		ifFalse: [ self pharoUnzip: aZipFileReference to: outputDirectory ]
]

{ #category : 'querying' }
PhLVirtualMachineManager >> virtualMachine [
	^ self virtualMachines
		detect: [ :vm | vm id = self vmId ]
		ifNone: [ PhLVirtualMachine id: self vmId ]
]

{ #category : 'querying' }
PhLVirtualMachineManager >> virtualMachines [
	| vmsInVmStore defaultVms |
	defaultVms := self defaultVirtualMachines.
	vmsInVmStore := self availableVirtualMachines values reject: [ :vm | defaultVms anySatisfy: [ :diskVM | diskVM id = vm id ] ].
	^ vmsInVmStore , defaultVms
]

{ #category : 'querying' }
PhLVirtualMachineManager >> vm [
	| vm |

	self application 
		pushProgress: 'UNNAMED'
		with: [ :bar | 
			bar label: 'Determining Image version'.
			vm := self availableVirtualMachines 
				at: self vmId 
				ifAbsent: [
					bar 
						label: 'Fetching VM to run Pharo ', self imageVersion , ' images';
						current: 25.
					self fetchVm.
					vm := self availableVirtualMachines at: self vmId.
					bar 
						label: 'Fetching sources files for Pharo ', self imageVersion;
						current: 50.
					self fetchSourcesFiles.
					bar 
						label: 'Running the image';
						current: 100.
					vm ] ].

	^ vm executablePath
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> vmId [
	| architecture pharoVersion |
	self checkImageArchitecture.
	architecture := self is64bit ifTrue: [ 'x64' ] ifFalse: [ 'x86' ].
	pharoVersion  := (self isPreSpur and: [ self imageVersion = '50' ])
		ifTrue: [ '50-preSpur' ]
		ifFalse: [ self imageVersion ].
	^ pharoVersion , '-' , architecture.
]

{ #category : 'accessing' }
PhLVirtualMachineManager >> vmStore [
	^ self class vmStore
]

{ #category : 'private' }
PhLVirtualMachineManager >> vmUrl [
	^ (PhLVmProvider for: self) url
]
