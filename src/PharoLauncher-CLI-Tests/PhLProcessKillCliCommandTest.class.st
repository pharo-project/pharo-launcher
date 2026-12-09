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

	self should: [ killCliCommand kill: #(  ) ] raise: PhLProcessCommandError
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testPidsToKillAmongAllImages [

	| killCliCommand |
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #( 'kill' '--all' )) command.

	self
		assert: (killCliCommand pidsToKillAmong: self pharoProcessLines)
		equals: #( '933' '2021' )
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testPidsToKillAmongOneImage [

	| killCliCommand |
	killCliCommand := (PhLProcessKillCliCommand asCliCommand activationWith: #( 'kill' 'someImage.image' )) command.

	self
		assert: (killCliCommand pidsToKillAmong: self pharoProcessLines)
		equals: #( '2021' )
]

{ #category : 'private' }
PhLProcessKillCliCommandTest >> pharoProcessLines [

	^ #( '933 /opt/vms/pharo /home/me/Pharo/images/A/A.image' '2021 /opt/vms/pharo --headless /tmp/someImage.image --no-quit' )
]

{ #category : 'tests' }
PhLProcessKillCliCommandTest >> testMissingImageName [
	self runCommand: #('launcher' 'process' 'kill').
	
 	self assertFailure.
	self assert: ( self errorString includesSubstring: 'specify the local image name to kill it process')
]

