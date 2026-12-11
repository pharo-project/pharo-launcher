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
			            command launcherPid asString , ' /opt/vms/pharo /home/me/launcher/PharoLauncher.image' }.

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

	self deny: (command pharoProcessLines anySatisfy: [ :line | line substrings first = command launcherPid asString ])
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testOutputOfAnswersTheStandardOutput [

	self skipOnWindows.

	self
		assert: (PhLProcessCliCommand new outputOf: (SPXCommand program: 'echo' arguments: #( 'hello' )))
		equals: 'hello' , String lf
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testOutputOfSignalsACommandThatCannotBeRun [

	self
		should: [ PhLProcessCliCommand new outputOf: (SPXCommand program: 'non-existing-command') ]
		raise: PhLProcessCommandError
]

{ #category : 'tests' }
PhLProcessCliCommandTest >> testOutputOfSignalsAFailingCommand [

	self skipOnWindows.

	self
		should: [ PhLProcessCliCommand new outputOf: (SPXCommand program: 'ls' arguments: #( '/no/such/directory' )) ]
		raise: PhLProcessCommandError
]
