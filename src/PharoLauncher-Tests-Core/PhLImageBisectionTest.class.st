Class {
	#name : 'PhLImageBisectionTest',
	#superclass : 'PhLTestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'tests' }
PhLImageBisectionTest >> testDichotomy [
	| bisect testedIndexes result |
	testedIndexes := OrderedCollection new.
	bisect := PhLImageBisection from: 1 to: 20.
	bisect evaluationBlock: [ :index | testedIndexes add: index. index < 8 ].
	
	result := bisect result.
	
	self 
		assertCollection: testedIndexes
		hasSameElements: #(11 6 9 8 7).
	self assert: result equals: 8
]

{ #category : 'tests' }
PhLImageBisectionTest >> testDichotomyWithMissingValues [
	| bisect testedIndexes result |
	testedIndexes := OrderedCollection new.
	bisect := PhLImageBisection on: #(1 3 4 7 10 11 12 15 17 20) from: 1 to: 20.
	bisect evaluationBlock: [ :index | testedIndexes add: index. index < 8 ].
	
	result := bisect result.
	
	self 
		assertCollection: testedIndexes
		hasSameElements: #(11 7 10).
	self assert: result equals: 10
]

{ #category : 'tests' }
PhLImageBisectionTest >> testGetExceptionWhenStartIsBiggerThanEnd [

	self
		should: [ PhLImageBisection from: 9 to: 0 ]
		raise: PhLImageBisectionError
]

{ #category : 'tests' }
PhLImageBisectionTest >> testGetFirstValueEvaluatingToFalse [

	| bisect |
	bisect := PhLImageBisection from: 1 to: 20.
	bisect evaluationBlock: [ :index | index < 8 ].
	
	self assert: bisect result equals: 8.
]

{ #category : 'tests' }
PhLImageBisectionTest >> testGetStartIndexWhenStartAndEndHaveSameValue [

	| bisect |
	bisect := PhLImageBisection from: 8 to: 8.
	bisect evaluationBlock: [ :index | index = 8 ].
	
	self assert: bisect result equals: 8.
]

{ #category : 'tests' }
PhLImageBisectionTest >> testCanGoStepByStep [

	| bisection |
	bisection := PhLImageBisection on: #( 1 3 4 7 10 11 12 15 17 20 ) from: 1 to: 20.

	self deny: bisection isDone.
	self assert: bisection current equals: 11.
	bisection markBad.
	self assert: bisection current equals: 7.
	bisection markGood.
	self assert: bisection current equals: 10.
	bisection markBad.

	self assert: bisection isDone.
	self assert: bisection lastGood equals: 7.
	self assert: bisection firstBad equals: 10
]

{ #category : 'tests' }
PhLImageBisectionTest >> testCurrentDoesNotChangeWhileNotMarked [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.

	self assert: bisection current equals: bisection current
]

{ #category : 'tests' }
PhLImageBisectionTest >> testIsDoneWhenStartAndEndFollowEachOther [

	| bisection |
	bisection := PhLImageBisection from: 8 to: 9.

	self assert: bisection isDone.
	self assert: bisection firstBad equals: 9
]

{ #category : 'tests' }
PhLImageBisectionTest >> testCannotGoOnWhenDone [

	| bisection |
	bisection := PhLImageBisection from: 8 to: 9.

	self should: [ bisection current ] raise: PhLImageBisectionError.
	self should: [ bisection markGood ] raise: PhLImageBisectionError.
	self should: [ bisection markBad ] raise: PhLImageBisectionError
]

{ #category : 'tests' }
PhLImageBisectionTest >> testSkipEvaluatesAnotherValue [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	self assert: bisection current equals: 11.

	bisection skip.
	self assert: bisection current equals: 10.
	bisection skip.
	self assert: bisection current equals: 12
]

{ #category : 'tests' }
PhLImageBisectionTest >> testSkippedValueIsNotEvaluatedLater [

	| bisection evaluated |
	bisection := PhLImageBisection from: 1 to: 20.
	bisection skip. "11"
	evaluated := OrderedCollection new.
	bisection evaluationBlock: [ :value |
		evaluated add: value.
		value < 15 ].

	self assert: bisection result equals: 15.
	self deny: (evaluated includes: 11)
]

{ #category : 'tests' }
PhLImageBisectionTest >> testIsDoneWhenAllRemainingValuesAreSkipped [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 4.
	bisection skip; skip.

	self assert: bisection isDone.
	self should: [ bisection skip ] raise: PhLImageBisectionError
]

{ #category : 'tests' }
PhLImageBisectionTest >> testSuspectsIsFirstBadWhenNoValueSkipped [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	bisection evaluationBlock: [ :value | value < 8 ].
	bisection result.

	self assertCollection: bisection suspects hasSameElements: #( 8 )
]

{ #category : 'tests' }
PhLImageBisectionTest >> testSuspectsIncludeSkippedValues [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 4.
	self assertCollection: bisection suspects hasSameElements: #( 2 3 4 ).

	bisection skip. "3"
	self assert: bisection current equals: 2.
	bisection markGood.

	self assert: bisection isDone.
	self assertCollection: bisection suspects hasSameElements: #( 3 4 )
]

{ #category : 'tests' }
PhLImageBisectionTest >> testSuspectsWhenStartAndEndHaveSameValue [

	self assertCollection: (PhLImageBisection from: 8 to: 8) suspects hasSameElements: #( 8 )
]

{ #category : 'tests' }
PhLImageBisectionTest >> testUndoMarkGood [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	bisection markGood.
	self deny: bisection current equals: 11.

	bisection undo.

	self assert: bisection current equals: 11.
	self assert: bisection lastGood equals: 1.
	self assert: bisection firstBad equals: 20
]

{ #category : 'tests' }
PhLImageBisectionTest >> testUndoMarkBad [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	bisection markBad.
	self deny: bisection current equals: 11.

	bisection undo.

	self assert: bisection current equals: 11.
	self assert: bisection lastGood equals: 1.
	self assert: bisection firstBad equals: 20
]

{ #category : 'tests' }
PhLImageBisectionTest >> testUndoSkip [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	bisection skip.
	self deny: bisection current equals: 11.

	bisection undo.

	self assert: bisection current equals: 11.
	self assert: bisection lastGood equals: 1.
	self assert: bisection firstBad equals: 20
]

{ #category : 'tests' }
PhLImageBisectionTest >> testUndoSeveralAnswers [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	self deny: bisection canUndo.
	bisection markBad; skip; markGood.

	bisection undo; undo; undo.

	self deny: bisection canUndo.
	self assert: bisection current equals: 11
]

{ #category : 'tests' }
PhLImageBisectionTest >> testUndoWhenDone [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 3.
	bisection markBad.
	self assert: bisection isDone.

	bisection undo.

	self deny: bisection isDone.
	self assert: bisection current equals: 2
]

{ #category : 'tests' }
PhLImageBisectionTest >> testCannotUndoWhenNoAnswer [

	self should: [ (PhLImageBisection from: 1 to: 20) undo ] raise: PhLImageBisectionError
]

{ #category : 'tests' }
PhLImageBisectionTest >> testRemainingSteps [

	self assert: (PhLImageBisection from: 1 to: 20) remainingSteps equals: 5.
	self assert: (PhLImageBisection from: 1 to: 5) remainingSteps equals: 2.
	self assert: (PhLImageBisection from: 1 to: 3) remainingSteps equals: 1.
	self assert: (PhLImageBisection from: 1 to: 2) remainingSteps equals: 0
]

{ #category : 'tests' }
PhLImageBisectionTest >> testRemainingStepsIsTheMaximumNumberOfEvaluations [

	2 to: 40 do: [ :end |
		| evaluations |
		evaluations := (2 to: end) collect: [ :firstBad |
			| bisection count |
			count := 0.
			bisection := PhLImageBisection from: 1 to: end.
			bisection evaluationBlock: [ :value |
				count := count + 1.
				value < firstBad ].
			self assert: bisection result equals: firstBad.
			count ].
		self assert: (PhLImageBisection from: 1 to: end) remainingSteps equals: evaluations max ]
]

{ #category : 'tests' }
PhLImageBisectionTest >> testAnswers [

	| bisection |
	bisection := PhLImageBisection from: 1 to: 20.
	self assertEmpty: bisection answers.

	bisection markBad; markGood; skip.
	self assert: bisection answers asArray equals: { (11 -> #bad). (6 -> #good). (9 -> #skipped) }.

	bisection undo.
	self assert: bisection answers asArray equals: { (11 -> #bad). (6 -> #good) }
]
