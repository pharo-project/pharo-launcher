"
I read template sources from the contents of a sources file (STON).

Sources files are shared by all versions of Pharo Launcher: they may have entries that I cannot read. Use
- #readAll to signal an error if the contents have a syntax error (entries of unknown classes are ignored),
- #readValid to get the entries that can be read, whatever the contents are.
"
Class {
	#name : 'PhLTemplateSourcesReader',
	#superclass : 'Object',
	#instVars : [
		'contents',
		'characters'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLTemplateSourcesReader class >> on: aString [

	^ self new
		  setContents: aString;
		  yourself
]

{ #category : 'private' }
PhLTemplateSourcesReader >> entries [
	"Cut the contents into one string per entry of the list, without reading them: a STON error
	stops the reading of the whole list, so wrong entries have to be isolated from the valid ones.
	E.g. '[A { #x : [ 1, 2 ] }, B { }]' gives 'A { #x : [ 1, 2 ] }' and ' B { }'.
	The last entry is ignored if it is not complete (truncated file)."

	| entries start |
	entries := OrderedCollection new.
	characters := contents readStream.
	characters skipTo: $[.
	[
	start := characters position + 1.
	self skipUpToAnyOf: ',]})'.
	characters atEnd ifTrue: [ ^ entries ].
	entries add: (contents copyFrom: start to: characters position).
	characters next = $, ] whileTrue.
	^ entries
]

{ #category : 'reading' }
PhLTemplateSourcesReader >> readAll [
	"Ignore the entries of unknown classes. An error is signaled if the contents cannot be read"

	| sources |
	sources := (STON reader on: contents readStream)
		           acceptUnknownClasses: true;
		           next.
	^ (sources isCollection and: [ sources isString not and: [ sources isDictionary not ] ])
		  ifTrue: [ sources select: [ :each | each isKindOf: PhLTemplateSource ] ]
		  ifFalse: [ sources ]
]

{ #category : 'private' }
PhLTemplateSourcesReader >> readOneByOne [
	"Read the entries one by one, and ignore the ones that cannot be read"

	^ (self entries flatCollect: [ :entry |
		   [ (self class on: '[' , entry , ']') readAll ]
			   on: Error
			   do: [ #(  ) ] ]) ifEmpty: [ #(  ) ]
]

{ #category : 'reading' }
PhLTemplateSourcesReader >> readValid [
	"Ignore the entries that cannot be read"

	^ [ self readAll ]
		  on: Error
		  do: [ self readOneByOne ]
]

{ #category : 'initialization' }
PhLTemplateSourcesReader >> setContents: aString [

	contents := aString
]

{ #category : 'private' }
PhLTemplateSourcesReader >> skipEndOfString [
	"The opening quote was already read"

	[ characters atEnd ] whileFalse: [
		| character |
		character := characters next.
		character = $' ifTrue: [ ^ self ].
		character = $\ ifTrue: [ "escaped character" characters next ] ]
]

{ #category : 'private' }
PhLTemplateSourcesReader >> skipUpToAnyOf: separators [
	"Strings, lists and maps are skipped as a whole: the separators they contain do not count"

	[ characters atEnd or: [ separators includes: characters peek ] ] whileFalse: [
		| character |
		character := characters next.
		character = $' ifTrue: [ self skipEndOfString ].
		('[{(' includes: character) ifTrue: [
			self skipUpToAnyOf: ']})'.
			characters next ] ]
]
