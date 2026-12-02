"
I represent a bisection algorithm on Pharo images that helps to find a faulty behavior.
I will do a dichotomic search of images, evaluating the condition block for each middle value.
- start image must evaluates to true (correct behavior)
- end image must evaluates to false (faulty behavior) 

I can be used in two ways:
- give me an evaluation block and ask my result,
- or go step by step: evaluate my current value, tell me the answer with #markGood, #markBad or #skip (the value cannot be evaluated), and go on until I am done. Answers can be undone with #undo.
"
Class {
	#name : 'PhLImageBisection',
	#superclass : 'Object',
	#instVars : [
		'evaluationBlock',
		'startIndex',
		'endIndex',
		'values',
		'skippedIndexes',
		'history',
		'answers'
	],
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhLImageBisection class >> from: start to: end [
	^ self new
		from: start to: end;
		yourself
]

{ #category : 'instance creation' }
PhLImageBisection class >> on: values from: start to: end [
	^ self new
		on: values from: start to: end;
		yourself
]

{ #category : 'private' }
PhLImageBisection >> evaluateNext [

	(evaluationBlock value: self current)
		ifTrue: [ self markGood ]
		ifFalse: [ self markBad ]
]

{ #category : 'configuring' }
PhLImageBisection >> evaluationBlock: aBlock [

	evaluationBlock := aBlock
]

{ #category : 'accessing' }
PhLImageBisection >> from: start to: end [

	self on: (start to: end) from: start to: end
]

{ #category : 'configuring' }
PhLImageBisection >> imageNameFor: buildNumber [
	
	^ 'image-', buildNumber
]

{ #category : 'private' }
PhLImageBisection >> middle [
	
	^ (startIndex to: endIndex) middle
]

{ #category : 'accessing' }
PhLImageBisection >> on: someValues from: startValue to: endValue [

	startValue > endValue ifTrue: [
		PhLImageBisectionError signal: 'start value must be lower than end value!' ].

	values := someValues.
	startIndex := values indexOf: startValue.
	endIndex := values indexOf: endValue.
	skippedIndexes := Set new.
	history := Stack new.
	answers := OrderedCollection new
]

{ #category : 'accessing' }
PhLImageBisection >> result [
	
	[ self isDone ] whileFalse: [ self evaluateNext ].
	^ self firstBad "first index evaluation to false after a true"
]

{ #category : 'accessing' }
PhLImageBisection >> current [
	"Answer the next value to evaluate"

	^ values at: self currentIndex
]

{ #category : 'private' }
PhLImageBisection >> currentIndex [

	self isDone ifTrue: [ PhLImageBisectionError signal: 'The bisection is done: there is no value left to evaluate!' ].
	"The closest value to the middle that is not skipped"
	^ self untestedIndexes detectMin: [ :index | (index - self middle) abs ]
]

{ #category : 'accessing' }
PhLImageBisection >> firstBad [
	"Answer the first value known to have a faulty behavior"

	^ values at: endIndex
]

{ #category : 'testing' }
PhLImageBisection >> isDone [

	^ self untestedIndexes isEmpty
]

{ #category : 'accessing' }
PhLImageBisection >> lastGood [
	"Answer the last value known to have a correct behavior"

	^ values at: startIndex
]

{ #category : 'evaluating' }
PhLImageBisection >> markBad [
	"The current value has a faulty behavior"

	| index |
	index := self currentIndex.
	self saveState.
	answers add: (values at: index) -> #bad.
	endIndex := index
]

{ #category : 'evaluating' }
PhLImageBisection >> markGood [
	"The current value has a correct behavior"

	| index |
	index := self currentIndex.
	self saveState.
	answers add: (values at: index) -> #good.
	startIndex := index
]

{ #category : 'evaluating' }
PhLImageBisection >> skip [
	"The current value cannot be evaluated: evaluate another one"

	| index |
	index := self currentIndex.
	self saveState.
	answers add: (values at: index) -> #skipped.
	skippedIndexes add: index
]

{ #category : 'accessing' }
PhLImageBisection >> suspects [
	"Answer the values that may be the first faulty one.
	Once I am done, there is only one suspect unless values just before it were skipped"

	^ values copyFrom: (startIndex + 1 min: endIndex) to: endIndex
]

{ #category : 'private' }
PhLImageBisection >> untestedIndexes [

	^ (startIndex + 1 to: endIndex - 1) reject: [ :index | skippedIndexes includes: index ]
]

{ #category : 'testing' }
PhLImageBisection >> canUndo [

	^ history isNotEmpty
]

{ #category : 'private' }
PhLImageBisection >> saveState [

	history push: { startIndex. endIndex. skippedIndexes copy }
]

{ #category : 'evaluating' }
PhLImageBisection >> undo [
	"Forget the last answer: its value is evaluated again"

	| state |
	self canUndo ifFalse: [ PhLImageBisectionError signal: 'There is no answer to undo!' ].
	state := history pop.
	answers removeLast.
	startIndex := state first.
	endIndex := state second.
	skippedIndexes := state third
]

{ #category : 'accessing' }
PhLImageBisection >> remainingSteps [
	"Answer the maximum number of values to evaluate before I am done, if none of them is skipped.
	Each evaluation halves the untested values: it is the logarithm in base 2 of their number + 1, rounded up"

	^ self untestedIndexes size highBit
]

{ #category : 'accessing' }
PhLImageBisection >> answers [
	"Answer the evaluated values in order, with #good, #bad or #skipped"

	^ answers copy
]
