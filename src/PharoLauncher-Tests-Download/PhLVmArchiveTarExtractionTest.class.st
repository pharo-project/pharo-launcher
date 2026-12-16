"
I check the extraction of VM archives with a tar reading zip files, as on Windows: it keeps the dates of the files and fails on a damaged archive.
The tar of macOS reads zip files too, not the GNU tar of Linux.
"
Class {
	#name : 'PhLVmArchiveTarExtractionTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'tar'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'helpers' }
PhLVmArchiveTarExtractionTest >> archiveBytes [
	"Stored, not compressed: its content can be damaged"

	| archive |
	archive := ZipArchive new.
	(archive addString: 'the content of the file' asByteArray as: 'folder/file') desiredCompressionMethod: ZipArchive compressionStored.
	archive members do: [ :each | each modifiedAt: (DateAndTime year: 2020 month: 1 day: 1) ].
	^ ByteArray streamContents: [ :stream | archive writeTo: stream ]
]

{ #category : 'helpers' }
PhLVmArchiveTarExtractionTest >> extract: aByteArray [

	| archiveFile |
	archiveFile := directory / 'archive.zip'.
	archiveFile binaryWriteStreamDo: [ :stream | stream nextPutAll: aByteArray ].
	(directory / 'out') ensureCreateDirectory.
	PhLVirtualMachineManager unzip: archiveFile to: directory / 'out' withTar: tar
]

{ #category : 'running' }
PhLVmArchiveTarExtractionTest >> setUp [

	super setUp.
	tar := OSPlatform current isMacOS
		       ifTrue: [ '/usr/bin/tar' asFileReference ]
		       ifFalse: [ PhLVirtualMachineManager windowsTar ].
	tar ifNil: [ ^ self skip: 'No tar reading zip files on this system' ].
	directory := (FileLocator temp / ('PhLVmArchiveTarExtractionTest-' , UUID new asString)) asFileReference ensureCreateDirectory
]

{ #category : 'running' }
PhLVmArchiveTarExtractionTest >> tearDown [

	directory ifNotNil: [ directory ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests' }
PhLVmArchiveTarExtractionTest >> testADamagedArchiveIsNotExtracted [

	| bytes |
	bytes := self archiveBytes.
	bytes at: (bytes indexOfSubCollection: 'content' asByteArray startingAt: 1) put: 0.

	self should: [ self extract: bytes ] raise: Error
]

{ #category : 'tests' }
PhLVmArchiveTarExtractionTest >> testFilesAreExtractedWithTheirDates [

	| file |
	self extract: self archiveBytes.

	file := directory / 'out' / 'folder' / 'file'.
	self assert: file contents equals: 'the content of the file'.
	self assert: file modificationTime asDate equals: (Date year: 2020 month: 1 day: 1)
]
