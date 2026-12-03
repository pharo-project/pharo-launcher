Extension { #name : 'PharoLauncherApplication' }

{ #category : '*PharoLauncher-Tests-Core' }
PharoLauncherApplication class >> restoreDefaultAfter: aBlock [
	"Contrary to #useDefault:during:, no application is created when there is no default one"

	| oldDefault |
	oldDefault := Default.
	^ aBlock ensure: [ Default := oldDefault ]
]
