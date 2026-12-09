Class {
	#name : 'BaselineOfPharoLauncher',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPharoLauncher',
	#package : 'BaselineOfPharoLauncher'
}

{ #category : 'baselines' }
BaselineOfPharoLauncher >> baseline: spec [
	<baseline>

	spec for: #'common' do: [

		self osSubprocess: spec.
		self osWinSubprocess: spec.
		self subprocess: spec.
		self xmlParser: spec.
		self objCBridge: spec.
		self interactions: spec.
		self newTools: spec.
		self gtkBindings: spec.
		self specGtk: spec.
		self specAdwaita: spec.

		spec
			package: 'PharoLauncher-100Compatibility'; 
			package: 'PharoLauncher-Core' with: [
				spec requires: #(
					'XMLParser' 
					'OSSubprocess' 
					'OSWinSubprocess' 
					'Subprocess'
					'Interactions'
					'ObjCBridge' 
					'PharoLauncher-100Compatibility'). ];
			package: 'PharoLauncher-Settings';
			package: 'PharoLauncher-Settings-Tests' with: [ 
				spec requires: #('PharoLauncher-Settings' 'PharoLauncher-Spec2' 'PharoLauncher-Core') ];
			"Spec, NewTools and OSSubprocess fixes waiting for their PR integration, one extension protocol per PR.
			 To be dropped once integrated in the Pharo version used to build the launcher, or in the OSSubprocess it loads.
			 Loaded after NewTools and OSSubprocess to override their methods"
			package: 'PharoLauncher-SpecPatches' with: [
				spec requires: #('NewTools' 'OSSubprocess') ];
			package: 'PharoLauncher-Spec2' with: [
				spec requires: #('PharoLauncher-Core' 'PharoLauncher-Settings' 'PharoLauncher-SpecPatches' 'NewTools') ];
			package: 'PharoLauncher-Spec2-Gtk' with: [ 
				spec requires: #('PharoLauncher-Spec2' 'Gtk' 'SpecGtk' 'Adwaita') ];
			package: 'PharoLauncher-GToolkit' with: [ 
				spec requires: #('PharoLauncher-Core') ];
			package: 'PharoLauncher-Squeak' with: [ 
				spec requires: #('PharoLauncher-Core') ];
			package: 'PharoLauncher-Tests-Core' with: [
				spec requires: #('PharoLauncher-Core' ) ];
			package: 'PharoLauncher-Tests-Commands' with: [
				spec requires: #('PharoLauncher-Spec2' 'PharoLauncher-Tests-Core' ). ];
			package: 'PharoLauncher-Tests-SpecUI' with: [
				spec requires: #('PharoLauncher-Core' 'PharoLauncher-Spec2' 'PharoLauncher-Tests-Core'). ];
			package: 'PharoLauncher-Tests-Download' with: [
				spec requires: #('PharoLauncher-Tests-Core' 'PharoLauncher-Tests-Commands' ). ];
			package: 'PharoLauncher-Tests-Functional' with: [
				spec requires: #('PharoLauncher-Core' 'PharoLauncher-Tests-Download'). ];
			package: 'PharoLauncher-CLI';
			package: 'PharoLauncher-CLI-Tests' with: [ 
				spec requires: #('PharoLauncher-CLI' 'PharoLauncher-Tests-Core') ].
		spec 
			group: 'Default' with: #(
				'PharoLauncher-Tests-Core' 
				'PharoLauncher-Tests-Download' 
				'PharoLauncher-Tests-Commands'
				'PharoLauncher-Core' 
				'PharoLauncher-Spec2'
				'PharoLauncher-Spec2-Gtk'
				'PharoLauncher-Settings'
				'PharoLauncher-Settings-Tests' 
				'PharoLauncher-Tests-SpecUI' 
				'PharoLauncher-Tests-Functional'
				'PharoLauncher-CLI-Tests' 
				'PharoLauncher-GToolkit' 
				'PharoLauncher-Squeak') ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> clap: spec [

	spec 
		baseline: #Clap
		with: [ spec repository: 'github://pharo-contributions/clap-st:master/src' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> gtkBindings: spec [

	spec 
		baseline: #Gtk
		with: [ spec repository: 'github://pharo-spec/gtk-bindings:main' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> interactions: spec [

	spec 
		baseline: #Interactions
		with: [ spec repository: 'github://pharo-contributions/Interactions:v0.1' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> newTools: spec [
	"Latest NewTools for Pharo 14: the file dialog shipped with Pharo fails on filters (fixed by pharo-spec/NewTools@c1997d89)"

	spec 
		baseline: #NewTools
		with: [ spec 
					repository: 'github://pharo-spec/NewTools:Pharo14/src';
					loads: #('NewTools-FileBrowser-Morphic') ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> objCBridge: spec [

	spec 
		baseline: #ObjCBridge
		with: [ spec repository: 'github://estebanlm/objcbridge:v0.10' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> osSubprocess: spec [

	spec 
		baseline: #OSSubprocess
		with: [ spec repository: 'github://pharo-contributions/OSSubprocess:master/repository' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> osWinSubprocess: spec [

	spec 
		baseline: #OSWinSubprocess
		with: [ spec repository: 'github://pharo-contributions/OSWinSubprocess:v1.1.1' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> specAdwaita: spec [

	spec 
		baseline: #Adwaita
		with: [ spec repository: 'github://estebanlm/Spec-LibAdwaita:main' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> specGtk: spec [

	spec 
		baseline: #SpecGtk
		with: [ spec repository: 'github://pharo-spec/Spec-Gtk:main' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> ston: spec [

	spec 
		baseline: #Ston
		with: [ spec repository: 'github://svenvc/ston:master/repository' ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> subprocess: spec [
	"Follows main while the launcher moves to it: a release of the launcher must pin a release tag (build.sh check_release_dependencies).
	build.sh puts the C library of the same version in the packages and next to the build image, so loading downloads nothing"

	spec 
		baseline: #Subprocess
		with: [ spec 
					repository: 'github://demarey/SubProcess:main/src';
					loads: #('core') ]
]

{ #category : 'external projects' }
BaselineOfPharoLauncher >> xmlParser: spec [

	spec 
		baseline: #XMLParser
		with: [ spec 
					repository: 'github://pharo-contributions/XML-XMLParser:3.5.x';
					loads: #('Core') ]
]
