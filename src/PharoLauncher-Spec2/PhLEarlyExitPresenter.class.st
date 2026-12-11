"
I show the report of an image that stopped with an error right after its launch: why it stopped, and the last lines it wrote.
The user can copy the report, e.g. to open an issue.

	(PhLEarlyExitPresenter newApplication: anApplication model: aPhLEarlyExitError) openDialog
"
Class {
	#name : 'PhLEarlyExitPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'error',
		'report'
	],
	#category : 'PharoLauncher-Spec2-View',
	#package : 'PharoLauncher-Spec2',
	#tag : 'View'
}

{ #category : 'actions' }
PhLEarlyExitPresenter >> copyReport [

	Clipboard clipboardText: error longDescription
]

{ #category : 'layout' }
PhLEarlyExitPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: report;
		  yourself
]

{ #category : 'initialization' }
PhLEarlyExitPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		addButton: 'Copy' do: [ :dialog |
			self copyReport.
			dialog close ];
		addDefaultButton: 'Close' do: [ :dialog | dialog close ]
]

{ #category : 'initialization' }
PhLEarlyExitPresenter >> initializePresenters [

	report := self newText
		          beNotEditable;
		          text: error longDescription;
		          yourself
]

{ #category : 'initialization' }
PhLEarlyExitPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter title: error name
]

{ #category : 'accessing' }
PhLEarlyExitPresenter >> report [

	^ report
]

{ #category : 'initialization' }
PhLEarlyExitPresenter >> setModelBeforeInitialization: aPhLEarlyExitError [

	error := aPhLEarlyExitError
]
