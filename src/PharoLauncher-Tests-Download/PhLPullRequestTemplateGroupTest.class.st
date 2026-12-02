"
I test the list of pull requests, without network.
"
Class {
	#name : 'PhLPullRequestTemplateGroupTest',
	#superclass : 'TestCase',
	#instVars : [
		'group'
	],
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'running' }
PhLPullRequestTemplateGroupTest >> setUp [

	super setUp.
	group := PhLPullRequestTemplateGroup new
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroupTest >> jobs [
	^ '{"jobs": [{"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Ada"}, {"objectDisplayName": "Old"}], "name": "PR-99", "url": "https://ci.org/job/PR-99/", "lastSuccessfulBuild": {"number": 1}, "lastCompletedBuild": {"number": 1}, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Bob"}, {"objectDisplayName": "New"}], "name": "PR-120", "url": "https://ci.org/job/PR-120/", "lastSuccessfulBuild": {"number": 3}, "lastCompletedBuild": {"number": 3}, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Cid"}, {"objectDisplayName": "Failed"}], "name": "PR-110", "url": "https://ci.org/job/PR-110/", "lastSuccessfulBuild": null, "lastCompletedBuild": {"number": 2}, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Dan"}, {"objectDisplayName": "Outdated"}], "name": "PR-111", "url": "https://ci.org/job/PR-111/", "lastSuccessfulBuild": {"number": 2}, "lastCompletedBuild": {"number": 4}, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Eve"}, {"objectDisplayName": "Closed"}], "name": "PR-112", "url": "https://ci.org/job/PR-112/", "lastSuccessfulBuild": {"number": 1}, "lastCompletedBuild": {"number": 1}, "property": [{"_class": "x"}, {"branch": {"_class": "jenkins.branch.Branch$Dead"}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Fay"}, {"objectDisplayName": "Not built"}], "name": "PR-113", "url": "https://ci.org/job/PR-113/", "lastSuccessfulBuild": null, "lastCompletedBuild": null, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {}, {}], "name": "PR-114", "url": "https://ci.org/job/PR-114/", "lastSuccessfulBuild": {"number": 1}, "lastCompletedBuild": {"number": 1}, "property": [{"_class": "x"}, {"branch": {}}]}, {"_class": "WorkflowJob", "actions": [{}, {"contributorDisplayName": "Gus"}, {"objectDisplayName": "A branch"}], "name": "Pharo15", "url": "https://ci.org/job/PR-1/", "lastSuccessfulBuild": {"number": 1}, "lastCompletedBuild": {"number": 1}, "property": [{"_class": "x"}, {"branch": {}}]}]}'
]

{ #category : 'accessing' }
PhLPullRequestTemplateGroupTest >> templates [

	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: self jobs.
		^ group templatesAndGroups ]
]

{ #category : 'tests' }
PhLPullRequestTemplateGroupTest >> testTemplates [

	self assert: (self templates collect: [ :each | each name ]) asArray equals: #(
			'120 - New (Bob)'
			'114 - PR-114'
			'111 - Outdated (Dan) [not the last build]'
			'110 - Failed (Cid) [failed build]'
			'99 - Old (Ada)' )
]

{ #category : 'tests' }
PhLPullRequestTemplateGroupTest >> testBuildOfTemplates [

	self assert: (self templates collect: [ :each | each url asString ]) asArray equals: #(
			'https://ci.org/job/PR-120/3'
			'https://ci.org/job/PR-114/1'
			'https://ci.org/job/PR-111/2'
			'https://ci.org/job/PR-110/2'
			'https://ci.org/job/PR-99/1' )
]

{ #category : 'tests' }
PhLPullRequestTemplateGroupTest >> testTemplatesAreEmptyWhenThereIsNoJob [

	PhLDownloadManagerMock during: [ :mock |
		mock defaultResponse: '{"jobs":[]}'.
		self assertEmpty: group templatesAndGroups ]
]

{ #category : 'tests' }
PhLPullRequestTemplateGroupTest >> testIsATemplateGroup [

	self assert: group isTemplateGroup.
	self assert: group name equals: 'Pharo pull requests'
]
