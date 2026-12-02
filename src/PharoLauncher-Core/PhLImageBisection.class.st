"
I represent a bisection algorithm on Pharo images that helps to find a faulty behavior.
I will do a dichotomic search of images, evaluating the condition block for each middle value.
- start image must evaluates to true (correct behavior)
- end image must evaluates to false (faulty behavior) 

I can be used in two ways:
- give me an evaluation block and ask my result,
- or go step by step: evaluate my current value, tell me the answer with #markGood or #markBad, and go on until I am done.
"
Class {
	#name : 'PhLImageBisection',
	#superclass : 'Object',
	#instVars : [
		'evaluationBlock',
		'startIndex',
		'endIndex',
		'values'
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
	endIndex := values indexOf: endValue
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
	^ self middle
]

{ #category : 'accessing' }
PhLImageBisection >> firstBad [
	"Answer the first value known to have a faulty behavior"

	^ values at: endIndex
]

{ #category : 'testing' }
PhLImageBisection >> isDone [

	^ endIndex - startIndex <= 1
]

{ #category : 'accessing' }
PhLImageBisection >> lastGood [
	"Answer the last value known to have a correct behavior"

	^ values at: startIndex
]

{ #category : 'evaluating' }
PhLImageBisection >> markBad [
	"The current value has a faulty behavior"

	endIndex := self currentIndex
]

{ #category : 'evaluating' }
PhLImageBisection >> markGood [
	"The current value has a correct behavior"

	startIndex := self currentIndex
]
