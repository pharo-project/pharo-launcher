"
A command that opens a bisection window that does not use the network.
"
Class {
	#name : 'PhLTestFindFirstBadBuildCommand',
	#superclass : 'PhLFindFirstBadBuildCommand',
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'accessing' }
PhLTestFindFirstBadBuildCommand >> bisectionPresenterClass [

	^ PhLTestBisectionPresenter
]
