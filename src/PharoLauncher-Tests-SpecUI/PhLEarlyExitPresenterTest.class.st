Class {
	#name : 'PhLEarlyExitPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'error',
		'presenter'
	],
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'running' }
PhLEarlyExitPresenterTest >> setUp [

	super setUp.
	error := PhLEarlyExitError
		         image: (PhLImage location: FileSystem memory / 'Foo.image')
		         exitStatus: (SPXExitStatus exitCode: 1).
	presenter := PhLEarlyExitPresenter newApplication: PharoLauncherApplication new model: error
]

{ #category : 'tests' }
PhLEarlyExitPresenterTest >> testCopyReportPutsItOnTheClipboard [

	presenter copyReport.

	self assert: Clipboard clipboardText asString equals: error longDescription
]

{ #category : 'tests' }
PhLEarlyExitPresenterTest >> testReportCannotBeEdited [

	self deny: presenter report isEditable
]

{ #category : 'tests' }
PhLEarlyExitPresenterTest >> testShowsTheReport [

	self assert: presenter report text asString equals: error longDescription
]
