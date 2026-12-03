Extension { #name : 'PharoLauncherSettings' }

{ #category : '*PharoLauncher-Tests-Core' }
PharoLauncherSettings class >> default: anObject during: aBlock [

	| oldDefault |
	oldDefault := Default.
	[ Default := anObject.
	  aBlock value ] ensure: [ Default := oldDefault ]
]
