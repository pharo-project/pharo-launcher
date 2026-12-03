"
I am the common superclass of the tests of Pharo Launcher. I ensure that they never touch the data of the user: while one of my tests runs, the VM store is a temporary folder and the settings are stored in memory.

Setting the VM store is not enough: an application is created as soon as a progress is displayed, and it loads the stored settings, setting back the VM store of the user.

Test resources run out of the tests: they have to use #isolateFromUserDataDuring: by themselves.
"
Class {
	#name : 'PhLTestCase',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'testing' }
PhLTestCase class >> isAbstract [

	^ self = PhLTestCase
]

{ #category : 'running' }
PhLTestCase class >> isolateFromUserDataDuring: aBlock [
	"An application created meanwhile did not load the settings of the user: it must not remain the default one"

	| temporaryStore settings |
	temporaryStore := FileLocator temp / ('pharo-launcher-tests-' , UUID new asString).
	settings := PharoLauncherSettings new
		            preferencesFile: FileSystem memory root / 'settings.ston';
		            yourself.
	^ [
	  PharoLauncherApplication restoreDefaultAfter: [
		  PharoLauncherSettings default: settings during: [
			  PhLAppearanceSettings withoutThemeDuring: [
				  PhLVirtualMachineManager useVmStore: temporaryStore during: aBlock ] ] ] ] ensure: [
		  temporaryStore ensureDeleteAll ]
]

{ #category : 'helpers' }
PhLTestCase >> installRunningVmFor: aPhLImage [
	"Copy the VM running the tests to the VM store, as the VM to use to launch the given image: no download needed"

	LibC runCommand: 'cp -R ' , Smalltalk vmDirectory asFileReference fullName surroundedBySingleQuotes
		, ' ' , (self vmStoreRoot / aPhLImage vmManager vmId) fullName surroundedBySingleQuotes
]

{ #category : 'running' }
PhLTestCase >> runCase [
	"The user data is isolated before the set up"

	^ self class isolateFromUserDataDuring: [ super runCase ]
]

{ #category : 'accessing' }
PhLTestCase >> vmStoreRoot [

	^ PhLVirtualMachineManager vmStore
]
