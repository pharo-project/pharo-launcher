"
I am the common superclass of the tests on virtual machines installed in a VM store and published on a server.

The server is replaced by PhLDownloadManagerMock. The VM store is a real temporary folder because archives may be unzipped by a system command.
"
Class {
	#name : 'PhLVirtualMachineStoreTest',
	#superclass : 'PhLTestCase',
	#traits : 'TPhLVirtualMachineTestUtil',
	#classTraits : 'TPhLVirtualMachineTestUtil classTrait',
	#instVars : [
		'vmStore'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'testing' }
PhLVirtualMachineStoreTest class >> isAbstract [

	^ self = PhLVirtualMachineStoreTest
]

{ #category : 'helpers' }
PhLVirtualMachineStoreTest >> server [

	^ PhLDownloadManager default
]

{ #category : 'helpers' }
PhLVirtualMachineStoreTest >> serverPublishesArchiveOf: aVm lastModified: aDateAndTime [

	self server
		atUrl: aVm downloadUrl
		answerStamp: (PhLRemoteFileStamp etag: 'any' lastModified: aDateAndTime)
]

{ #category : 'running' }
PhLVirtualMachineStoreTest >> setUp [

	super setUp.
	vmStore := PhLVirtualMachineManager vmStore.
	PhLDownloadManagerMock install
]

{ #category : 'running' }
PhLVirtualMachineStoreTest >> tearDown [

	PhLDownloadManagerMock remove.
	super tearDown
]
