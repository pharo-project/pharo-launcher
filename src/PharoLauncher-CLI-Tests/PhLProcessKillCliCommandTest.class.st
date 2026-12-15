"
A PhLImageKillCliCommandTest is a test class for testing the behavior of PhLImageKillCliCommand
"
Class {
	#name : 'PhLProcessKillCliCommandTest',
	#superclass : 'PhLProcessCliCommandTest',
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testHasAllFlag [

	| killCliCommand |
	
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #('kill' '--all')) command.
	self assert: killCliCommand hasAllFlag.
	
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #('kill' 'someImageName')) command.
	self deny: killCliCommand hasAllFlag.
	

]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testKillNoProcess [

	| killCliCommand |
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #( 'kill' 'someImage.image' )) command.

	self should: [ killCliCommand killProcesses: #(  ) ] raise: PhLProcessCommandError
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testPidsOfImagesToKillAmongAllImages [

	| killCliCommand |
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #( 'kill' '--all' )) command.

	self
		assert: (killCliCommand pidsOfImagesToKillAmong: self runningImageEntries)
		equals: #( '933' '2021' )
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testPidsOfImagesToKillAmongOneImage [

	| killCliCommand |
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #( 'kill' 'someImage.image' )) command.

	self
		assert: (killCliCommand pidsOfImagesToKillAmong: self runningImageEntries)
		equals: #( '2021' )
]

{ #category : 'private' }
PhLProcessKillCliCommandTest >> runningImageEntries [

	^ #( '933 /opt/vms/pharo /home/me/Pharo/images/A/A.image' '2021 /opt/vms/pharo --headless /tmp/someImage.image --no-quit' )
		  collect: [ :line | PhLProcessListEntry with: line ]
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testMissingImageName [
	self skipOnWindows.
	self runCommand: #('launcher' 'process' 'kill').
	
 	self assertFailure.
	self assert: ( self errorString includesSubstring: 'specify the local image name to kill it process')
]

