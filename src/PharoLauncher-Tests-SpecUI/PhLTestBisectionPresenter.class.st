"
A bisection window with a setup that does not use the network.
"
Class {
	#name : 'PhLTestBisectionPresenter',
	#superclass : 'PhLBisectionPresenter',
	#category : 'PharoLauncher-Tests-SpecUI',
	#package : 'PharoLauncher-Tests-SpecUI'
}

{ #category : 'initialization' }
PhLTestBisectionPresenter >> newSetup [

	^ (self instantiate: PhLTestBisectionSetupPresenter)
		  imageFinderClass: PhLImageFinderStub;
		  yourself
]
