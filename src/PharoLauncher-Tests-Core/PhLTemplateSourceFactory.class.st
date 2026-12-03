"
I create the template sources used by tests: one of each type.
"
Class {
	#name : 'PhLTemplateSourceFactory',
	#superclass : 'Object',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'instance creation' }
PhLTemplateSourceFactory class >> cacheGroup [

	^ PhLTemplateSource new
		  type: PhLDownloadedTemplateGroup sourceType;
		  name: 'Cache';
		  yourself
]

{ #category : 'instance creation' }
PhLTemplateSourceFactory class >> httpListingGroup [

	^ PhLTemplateSource new
		  type: PhLHTTPListingTemplateGroup sourceType;
		  name: 'Http listing';
		  url: 'http://files.example.org/images/';
		  filterPattern: 'href="(Pharo-?7.0.0-(alpha|rc\d+).build.[^"]*.zip)"';
		  yourself
]

{ #category : 'instance creation' }
PhLTemplateSourceFactory class >> jenkinsGroup [

	^ PhLTemplateSource new
		  type: PhLJenkins2Server sourceType;
		  name: 'Jenkins';
		  url: 'https://jenkins.example.org';
		  yourself
]

{ #category : 'instance creation' }
PhLTemplateSourceFactory class >> urlGroup [

	^ PhLTemplateSource new
		  type: PhLFixedURLsTemplateGroup sourceType;
		  name: 'Fixed URLs';
		  templates: { self urlTemplate };
		  yourself
]

{ #category : 'instance creation' }
PhLTemplateSourceFactory class >> urlTemplate [

	^ PhLTemplateSource new
		  type: PhLTemplateSource urlType;
		  name: 'Template';
		  url: 'http://files.example.org/images/template.zip';
		  yourself
]
