Class {
	#name : 'PhLProcessCliCommandTest',
	#superclass : 'PhLCliCommandTest',
	#category : 'PharoLauncher-CLI-Tests-Commands',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Commands'
}

{ #category : 'private' }
PhLProcessCliCommandTest >> skipOnWindows [

	OSPlatform current isWindows ifTrue: [ self skip: 'Process commands are not supported on Windows' ]
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testPharoProcessLinesInKeepOnlyOtherPharoImages [

	| command psOutput |
	command := PhLProcessCliCommand new.
	psOutput := String lf join: {
			            '  933 /opt/vms/pharo /home/me/Pharo/images/A/A.image'.
			            ' 1974 /bin/zsh -l'.
			            ' 2021 /Users/me/Documents/Pharo/vms/140-x64/Pharo.app/Contents/MacOS/Pharo --headless /tmp/B.image --no-quit'.
			            ' 2048 /opt/vms/pharo --version'.
			            command currentVMPid asString , ' /opt/vms/pharo /home/me/launcher/PharoLauncher.image' }.

	self
		assert: (command pharoProcessLinesIn: psOutput) asArray
		equals: {
				'933 /opt/vms/pharo /home/me/Pharo/images/A/A.image'.
				'2021 /Users/me/Documents/Pharo/vms/140-x64/Pharo.app/Contents/MacOS/Pharo --headless /tmp/B.image --no-quit' }
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testPharoProcessLinesLeaveTheLauncherOut [
	"The image running the tests is a Pharo image itself"

	| command |
	self skipOnWindows.
	command := PhLProcessCliCommand new.

	self deny: (command pharoProcessLines anySatisfy: [ :line | line substrings first = command currentVMPid asString ])
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testRunAnswersTheStandardOutput [

	self skipOnWindows.

	self
		assert: (PhLProcessCliCommand new run: (SPXCommand program: 'echo' arguments: #( 'hello' )))
		equals: 'hello' , String lf
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testRunSignalsACommandThatCannotBeRun [

	self
		should: [ PhLProcessCliCommand new run: (SPXCommand program: 'non-existing-command') ]
		raise: PhLProcessCommandError
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testRunSignalsAFailingCommand [

	self skipOnWindows.

	self
		should: [ PhLProcessCliCommand new run: (SPXCommand program: 'ls' arguments: #( '/no/such/directory' )) ]
		raise: PhLProcessCommandError
]
