"
Find the first Pharo build with a problem, by evaluating builds between a good one and a bad one.
"
Class {
	#name : 'PhLFindFirstBadBuildCommand',
	#superclass : 'PhLGeneralCommand',
	#category : 'PharoLauncher-Core-Commands',
	#package : 'PharoLauncher-Core',
	#tag : 'Commands'
}

{ #category : 'converting' }
PhLFindFirstBadBuildCommand >> asSpecCommand [

	^ super asSpecCommand
		  iconName: #smallFind;
		  yourself
]

{ #category : 'accessing' }
PhLFindFirstBadBuildCommand >> bisectionPresenterClass [

	^ PhLBisectionPresenter
]

{ #category : 'executing' }
PhLFindFirstBadBuildCommand >> execute [
	"The window is not modal: the launcher can be used during a bisection"

	| presenter |
	presenter := self context instantiate: self bisectionPresenterClass.
	self context hasSingleImageSelected ifTrue: [ presenter image: self context singleImage ].
	^ presenter open
]

{ #category : 'initialization' }
PhLFindFirstBadBuildCommand >> initialize [

	super initialize.
	self
		name: 'Find first bad build...';
		description: self class comment
]
