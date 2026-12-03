Class {
	#name : 'PhLImportImageCommandTest',
	#superclass : 'PhLTestCase',
	#instVars : [
		'presenter',
		'fs'
	],
	#category : 'PharoLauncher-Tests-Commands',
	#package : 'PharoLauncher-Tests-Commands'
}

{ #category : 'running' }
PhLImportImageCommandTest >> setUp [
	super setUp.
	presenter := PhLTestImagesPresenter new
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testCanImportAnImage [
	| command images someFolder |
	command := PhLImportImageCommand new.
	command context: presenter.
	someFolder := FileSystem memory / 'tmp'.
	presenter 
		createImageNamed: 'foo' in: someFolder;
		requestAnswer:  someFolder / 'foo.image'.
	
	command execute.
	
	images := presenter imageRepository imageNames.
	self 
		assert: images size 
		equals: 2.
	self 
		assertCollection: images
		hasSameElements: #('TestImage' 'foo').
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testCancellingChoiceDoesNotImportImage [

	| someFolder |
	someFolder := FileSystem memory / 'tmp'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		requestAnswer: someFolder / 'foo.image';
		choiceAnswerIndex: nil.

	PhLImportImageCommand new
		context: presenter;
		execute.

	self assertCollection: presenter imageRepository imageNames hasSameElements: #( 'TestImage' )
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testCancellingImageChoiceImportsNothing [

	| someFolder |
	someFolder := FileSystem memory / 'dropped'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		createImageNamed: 'bar' in: someFolder;
		choiceAnswerIndex: nil.

	PhLImportImageCommand new
		context: presenter;
		importFromFolder: someFolder.

	self assertCollection: presenter imageRepository imageNames hasSameElements: #( 'TestImage' )
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testChoosingFirstOptionDoesNotImportSiblingFiles [

	| someFolder |
	someFolder := FileSystem memory / 'tmp'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		requestAnswer: someFolder / 'foo.image'.
	(someFolder / 'sibling.txt') ensureCreateFile.

	PhLImportImageCommand new
		context: presenter;
		execute.

	self deny: ((presenter imageRepository directoryForImageNamed: 'foo') / 'sibling.txt') exists
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testChoosingSecondOptionImportsSiblingFiles [

	| someFolder |
	someFolder := FileSystem memory / 'tmp'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		requestAnswer: someFolder / 'foo.image';
		choiceAnswerIndex: 2.
	(someFolder / 'sibling.txt') ensureCreateFile.

	PhLImportImageCommand new
		context: presenter;
		execute.

	self assert: ((presenter imageRepository directoryForImageNamed: 'foo') / 'sibling.txt') exists
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportFromFolderAsksWhichImageToImportWhenSeveralAreFound [

	| someFolder |
	someFolder := FileSystem memory / 'dropped'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		createImageNamed: 'bar' in: someFolder;
		choiceAnswerIndex: 1.

	PhLImportImageCommand new
		context: presenter;
		importFromFolder: someFolder.

	self assert: presenter imageRepository imageNames size equals: 2.
	self assertCollection: presenter imageRepository imageNames hasSameElements: #( 'TestImage' 'bar' )
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportFromFolderImportsSiblingFilesWhenRequested [

	| someFolder |
	someFolder := FileSystem memory / 'dropped'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		choiceAnswerIndex: 2.
	(someFolder / 'sibling.txt') ensureCreateFile.

	PhLImportImageCommand new
		context: presenter;
		importFromFolder: someFolder.

	self assert: ((presenter imageRepository directoryForImageNamed: 'foo') / 'sibling.txt') exists
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportFromFolderImportsTheOnlyImageFound [

	| someFolder |
	someFolder := FileSystem memory / 'dropped'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		choiceAnswerIndex: 1.

	PhLImportImageCommand new
		context: presenter;
		importFromFolder: someFolder.

	self assert: presenter imageRepository imageNames size equals: 2.
	self assertCollection: presenter imageRepository imageNames hasSameElements: #( 'TestImage' 'foo' )
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportImageImportsImageSourcesFile [
	| command importedImageName tmpDirectory importedImageDirectory sourcesFileName |
	
	importedImageName := 'foo'.
	tmpDirectory := FileSystem memory / 'tmp'.
	sourcesFileName := 'ae2b.sources'.
	command := PhLImportImageCommand new.
	command context: presenter.
	presenter 
		createImageNamed: 'foo' in: tmpDirectory;
		requestAnswer: tmpDirectory / importedImageName , 'image'.
	(tmpDirectory / sourcesFileName) ensureCreateFile.
	
	command execute.
	
	importedImageDirectory := presenter imageRepository directoryForImageNamed: importedImageName.
	self assert: (importedImageDirectory / sourcesFileName) exists
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportImageImportsImageVersionFile [
	| command importedImageName tmpDirectory importedImageDirectory |
	
	importedImageName := 'foo'.
	tmpDirectory := FileSystem memory / 'tmp'.
	command := PhLImportImageCommand new.
	command context: presenter.
	presenter 
		createImageNamed: 'foo' in: tmpDirectory;
		requestAnswer: tmpDirectory / importedImageName , 'image'.
	(tmpDirectory / PhLImage versionFileName) ensureCreateFile.
	
	command execute.
	
	importedImageDirectory := presenter imageRepository directoryForImageNamed: importedImageName.
	self assert: (importedImageDirectory / PhLImage versionFileName) exists
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportNonExistingImage [

	| command |
	command := PhLImportImageCommand new.
	command context: presenter.
	presenter := presenter requestAnswer:
		             FileSystem memory / 'tmp' / 'does_not_exists.image'.

	self 
		should: [ command execute ]
		raise: FileDoesNotExistException
]

{ #category : 'tests' }
PhLImportImageCommandTest >> testImportedImageIsSelectedInTheList [

	| someFolder |
	someFolder := FileSystem memory / 'tmp'.
	presenter
		createImageNamed: 'foo' in: someFolder;
		requestAnswer: someFolder / 'foo.image'.

	PhLImportImageCommand new
		context: presenter;
		execute.

	self assert: presenter selectedImages first name equals: 'foo'
]
