"
I tell that an image stopped with an error soon after its launch.
I give the last lines it wrote, from its output file.
"
Class {
	#name : 'PhLEarlyExitError',
	#superclass : 'PhLImageExitError',
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhLEarlyExitError >> lastOutputLines [
	"The end of what the image wrote, empty when it wrote nothing"

	| lines |
	image outputFile exists ifFalse: [ ^ #(  ) ].
	lines := image outputFile contents lines.
	^ lines last: (self class maximumOutputLines min: lines size)
]

{ #category : 'accessing' }
PhLEarlyExitError >> longDescription [

	^ String streamContents: [ :stream |
		  stream nextPutAll: ('The image {1} stopped right after its launch: {2}.' format: {
					   image name.
					   self exitDescription }).
		  self lastOutputLines ifNotEmpty: [ :lines |
			  stream
				  cr;
				  cr;
				  nextPutAll: ('It wrote, last lines of {1}:' format: { image outputFile fullName }).
			  lines do: [ :each |
				  stream
					  cr;
					  nextPutAll: each ] ] ]
]

{ #category : 'accessing' }
PhLEarlyExitError class >> maximumOutputLines [

	^ 20
]
