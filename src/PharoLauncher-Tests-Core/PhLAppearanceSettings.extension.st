Extension { #name : 'PhLAppearanceSettings' }

{ #category : '*PharoLauncher-Tests-Core' }
PhLAppearanceSettings class >> withoutThemeDuring: aBlock [
	"The theme of the user is not applied to the opened windows each time an application is created"

	| oldThemeClass |
	oldThemeClass := self uiThemeClass.
	self uiThemeClass: nil.
	^ aBlock ensure: [ self uiThemeClass: oldThemeClass ]
]
