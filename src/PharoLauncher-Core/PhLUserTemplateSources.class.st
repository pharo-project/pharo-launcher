"
I represent the template sources defined by the user locally and used by Pharo Launcher.

Preview :
	PhLTemplateGroupsBuilder buildFrom: PhLUserTemplateSources fromFile.

To get started with your own sources:
	PhLUserTemplateSources generateExampleFile.
"
Class {
	#name : 'PhLUserTemplateSources',
	#superclass : 'PhLTemplateSources',
	#category : 'PharoLauncher-Core-Model',
	#package : 'PharoLauncher-Core',
	#tag : 'Model'
}

{ #category : 'example' }
PhLUserTemplateSources class >> example [

	^ self withTemplateList: self exampleSources
]

{ #category : 'example' }
PhLUserTemplateSources class >> exampleSources [
	"A source of each kind that users can add"

	^ {
		  (PhLTemplateSource new
			   type: PhLHTTPListingTemplateGroup sourceType;
			   name: 'My http listing';
			   url: 'https://myserver.org/myimages/';
			   yourself).
		  (PhLTemplateSource new
			   type: PhLJenkins2Server sourceType;
			   name: 'My Jenkins server';
			   url: 'https://jenkins.mycompany.org';
			   yourself).
		  (PhLTemplateSource new
			   type: PhLFixedURLsTemplateGroup sourceType;
			   name: 'My images';
			   templates: {
					   (PhLTemplateSource new
						    type: PhLTemplateSource urlType;
						    name: 'MyProject';
						    url: 'https://www.mycompany.org/downloads/project.zip';
						    yourself) };
			   yourself) }
]

{ #category : 'accessing' }
PhLUserTemplateSources class >> fromFile [
	^ self withFile: self sourcesFile
]

{ #category : 'serializing' }
PhLUserTemplateSources class >> generateExampleFile [
	"Write a file to adapt by the user. Never overwrite the sources of the user."

	self sourcesFile exists ifTrue: [
		^ self error: ('You already have your own template sources: {1}' format: { self sourcesFile fullName }) ].
	^ self flush: self exampleSources in: self sourcesFile
]

{ #category : 'accessing' }
PhLUserTemplateSources class >> sourcesFile [
	"File with the list of user-defined templates sources for Pharo Launcher"
	^ self launcherCoreDir / 'mysources.list'
]
