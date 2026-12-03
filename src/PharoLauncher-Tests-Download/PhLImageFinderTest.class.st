Class {
	#name : 'PhLImageFinderTest',
	#superclass : 'PhLTestCase',
	#category : 'PharoLauncher-Tests-Download',
	#package : 'PharoLauncher-Tests-Download'
}

{ #category : 'accessing' }
PhLImageFinderTest class >> defaultTimeLimit [
	^ 300 seconds
]

{ #category : 'tests' }
PhLImageFinderTest >> testCanGetBuildNumbersForAGivePharoVersion [
	| builds |
	
	builds := PhLImageFinderStub buildsForPharoVersion: '10'.
	
	self assert: builds size equals: 87.
	self deny: (builds includes: 1).
	self assert: (builds includes: 12).
	self deny: (builds includes: 13).
	self assert: (builds includes: 14).
	self assert: (builds includes: 15).
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldFindUrlWhenPharo10AndValidBuildNumberProvided [
	| finder |
	
	finder := PhLImageFinderStub pharoVersion: '10' build: '21'.
	self assert: finder findUrl equals: 'https://files.pharo.org/image/100/Pharo10-SNAPSHOT.build.21.sha.f022266.arch.64bit.zip'  
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldFindUrlWhenPharo7AndValidBuildNumberProvided [
	| finder |
	
	finder := PhLImageFinderStub pharoVersion: '7' build:'510'.
	self assert: finder findUrl equals: 'https://files.pharo.org/image/70/Pharo-7.0.0-alpha.build.510.sha.fb39ee7.arch.64bit.zip'

]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldFindUrlWhenPharo8AndValidBuildNumberProvided [
	| finder |
	finder := PhLImageFinderStub pharoVersion: '8' build: '210'.
	self
		assert: finder findUrl
		equals:
			'https://files.pharo.org/image/80/Pharo8.0-SNAPSHOT.build.210.sha.5da933e.arch.64bit.zip'
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldFindUrlWhenPharo9AndValidBuildNumberProvided [
	| finder |
	
	finder := PhLImageFinderStub pharoVersion: '9' build:'300'.
	self assert: finder findUrl equals: 'https://files.pharo.org/image/90/Pharo9.0-SNAPSHOT.build.300.sha.b315fa8.arch.64bit.zip'
	
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldGetTemplateUrlWhenValidPullRequestNumber [
	| url |
	url := (PhLImageFinderStub fromInriaCIPullRequest: 10553) findTemplateUrlForRemoteArtifact.
	
	self 
		assert: url path
		equals: 'pharo-ci-jenkins2/job/Test pending pull request and branch Pipeline/view/change-requests/job/PR-10553/lastSuccessfulBuild/artifact/build/bootstrap-cache/Pharo10.0-PR-64bit-5ce32be.zip'
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldRaiseNotFoundWhenInvalidBuildNumberProvided [

	self
		should: [ (PhLImageFinderStub pharoVersion: '10' build: '-21') findUrl ]	
		raise: NotFound

]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldRaiseNotFoundWhenInvalidPharoVersionProvided [

	self
		should: [ (PhLImageFinderStub pharoVersion: '900' build: '21') findUrl ]	
		raise: NotFound

]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldRaiseNotFoundWhenInvalidShaProvided [

	self
		should: [ (PhLImageFinderStub pharoVersion: '10' sha: 'abcde') findUrl ]	
		raise: NotFound

]

{ #category : 'tests' }
PhLImageFinderTest >> testDownloadErrorWhenListingCannotBeDownloaded [

	self
		should: [ PhLImageFinder new htmlListingFor: 'http://localhost:1/' ]
		raise: PhLDownloadError
]

{ #category : 'tests' }
PhLImageFinderTest >> testListingIsDownloadedOnceForSeveralBuilds [

	| finder |
	finder := PhLImageFinderStub pharoVersion: '10' build: nil.

	self assert: (finder buildNumbers includes: 14).
	self
		assert: (finder findUrlOfBuild: 14)
		equals: 'https://files.pharo.org/image/100/Pharo10-SNAPSHOT.build.14.sha.18e80dd.arch.64bit.zip'.
	self
		assert: (finder findUrlOfBuild: 15)
		equals: 'https://files.pharo.org/image/100/Pharo10-SNAPSHOT.build.15.sha.580e77e.arch.64bit.zip'.
	self assert: finder listingDownloads equals: 1
]

{ #category : 'tests' }
PhLImageFinderTest >> testShouldRaiseNotFoundWhenBuildDoesNotExist [

	self
		should: [ (PhLImageFinderStub pharoVersion: '10' build: nil) findUrlOfBuild: 13 ]
		raise: NotFound
]

{ #category : 'tests' }
PhLImageFinderTest >> testAvailablePharoVersions [

	self assert: PhLImageFinderStub availablePharoVersions asArray equals: #( '10' '9' '8' '7' )
]
