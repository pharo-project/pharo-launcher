"
I represent Pharo Image copy sub-command invoked from cmd line of Pharo Launcher. My responsibility is to implement a dichotomic search to find the first image where the evaluation of a script will be true.
"
Class {
	#name : 'PhLImageBisectCliCommand',
	#superclass : 'PhLImageCliCommand',
	#instVars : [
		'pharoVersion',
		'builds',
		'imageFinderClass',
		'session'
	],
	#category : 'PharoLauncher-CLI-Commands',
	#package : 'PharoLauncher-CLI',
	#tag : 'Commands'
}

{ #category : 'command line - arguments' }
PhLImageBisectCliCommand class >> addLauncherFlagsTo: aCommandSpec [
	aCommandSpec 
		addFlagWithPositional: #pharoVersion 
		description: 'Pharo version number to use for bisection (default is the current development Pharo version)'
]

{ #category : 'command line' }
PhLImageBisectCliCommand class >> asCliCommand [
	^ self newLauncherCommandSpec: #bisect
]

{ #category : 'command line' }
PhLImageBisectCliCommand class >> launcherCmdDescription [

	^ 'Do a dichotomic search to find the first image where the evaluation of a script will be true.'
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> askEvaluationResultToUser: buildNumber [

	^ (self cliInputRequest
		question: ('Does Pharo image build #{1} have a correct behavior? [y|n]' format: { buildNumber asString });
		useShortYesNoValidation;
		answer) asLowercase = 'y'
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> askForFirstKnownFaultyImage [

	^ self cliInputRequest
		  question:
			  ('What is the first known faulty image (build number)? [{1}]'
				   format: { self builds last });
		  transform: [ :answer |
			  answer trim
				  ifEmpty: [ self builds last ]
				  ifNotEmpty: [ Integer readFrom: answer ] ];
		  validation: [ :aNumber | self builds includes: aNumber ];
		  validationErrorMessage: self inputBuildNumberValidationMessage;
		  answer
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> askForLastKnownCorrectImage [

	^ self cliInputRequest
		  question:
			  ('What is the last known correct image (build number)? [{1}]'
				   format: { self builds first });
		  transform: [ :answer |
			  answer trim
				  ifEmpty: [ self builds first ]
				  ifNotEmpty: [ Integer readFrom: answer ] ];
		  validation: [ :aNumber | self builds includes: aNumber ];
		  validationErrorMessage: self inputBuildNumberValidationMessage;
		  answer
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> basicExecute [

	| faultyBuild knownFaultybuild correctBuild |
	self checkForUpdates.
	self logInfoMessage: 'Collecting Pharo images build numbers ...'.
	self builds.
	knownFaultybuild := self askForFirstKnownFaultyImage.
	correctBuild := self askForLastKnownCorrectImage.
	self session from: correctBuild to: knownFaultybuild.
	self logInfoMessage: ('Images will be created in {1}.' format: { self session imageRepository baseDirectory fullName }).
	self session bisection evaluationBlock: [ :buildNumber | self createAndLaunchImageAndGetEvaluationFromUser: buildNumber ].
	faultyBuild := self session bisection result.
	self logInfoMessage: ('Found faulty image! Image build #{1} is the culprit!' format: { faultyBuild }).
	self cleanUpSession.
	^ faultyBuild
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> builds [

	^ builds ifNil: [ builds := self session builds ]
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> cleanUpSession [
	"The (empty) folder of the images is removed without asking if there was no image to evaluate"

	(self session images isEmpty or: [ self shouldDeleteImages ])
		ifTrue: [ self session cleanUp ]
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> computePharoVersion [

	^ (self hasFlag: #pharoVersion)
		  ifTrue: [ self positional: #pharoVersion ]
		  ifFalse: [ self pharoDevelopmentVersion allButLast "remove 0 of minor version" ]
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> createAndLaunchImageAndGetEvaluationFromUser: buildNumber [

	self launchImage: (self createImage: buildNumber).
	^ self askEvaluationResultToUser: buildNumber
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> createImage: buildNumber [

	| image |
	self logInfoMessage: ('Creating the image of Pharo {1} build #{2}.' format: { self pharoVersion. buildNumber }).
	self logInfoMessage: 'Please wait a moment.'.
	image := self session imageOfBuild: buildNumber.
	self logInfoMessage: 'Done!'.
	^ image
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> imageFinderClass [

	^ imageFinderClass ifNil: [ PhLImageFinder ]
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> imageFinderClass: aClass [

	imageFinderClass := aClass
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> inputBuildNumberValidationMessage [

	^ 'Please provide a valid build number: image build number must be between {1 and {2}!'
		  format: {
				  self builds first.
				  self builds last }
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> launchImage: anImage [

	| config |
	config := anImage defaultLaunchConfiguration copy.
	config workingDirectory: FileSystem workingDirectory.
	self launchImage: anImage configuration: config detached: false
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> pharoDevelopmentVersion [
	
	"url looks like https://files.pharo.org/image/120/latest-64.zip"
	
	^ self latestDevTemplate url segments second
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> pharoVersion [

	"The pharo version containing image builds to bisect"
	
	^ pharoVersion ifNil: [ pharoVersion := self computePharoVersion ]
]

{ #category : 'accessing' }
PhLImageBisectCliCommand >> session [

	^ session ifNil: [
		  session := PhLBisectionSession imageFinder:
			             (self imageFinderClass pharoVersion: self pharoVersion build: nil) ]
]

{ #category : 'command execution' }
PhLImageBisectCliCommand >> shouldDeleteImages [

	^ (self cliInputRequest
		   question: ('Delete the {1} images created to find it? [y|n]' format: { self session images size });
		   useShortYesNoValidation;
		   answer) asLowercase = 'y'
]
