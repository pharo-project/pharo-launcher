Class {
	#name : 'PhLLoginShellTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'tests' }
PhLLoginShellTest >> testRunsTheCommandWithItsEnvironment [

	| command result |
	OSPlatform current isWindows ifTrue: [ ^ self skip: 'No login shell on Windows' ].
	command := SPXCommand program: 'printenv' arguments: #( 'PHL_LOGIN_SHELL_TEST' ).
	command environmentAt: 'PHL_LOGIN_SHELL_TEST' put: 'it''s a value'.

	result := (PhLLoginShell new shell: '/bin/sh'; wrap: command) runIn: PhLSpawner current.

	self assert: result isSuccess.
	self assert: result stdoutString trimRight equals: 'it''s a value'
]

{ #category : 'tests' }
PhLLoginShellTest >> testWrapLeavesTheCommandAsItIs [

	| command |
	command := SPXCommand program: '/opt/vms/pharo' arguments: #( 'Pharo.image' ).

	PhLLoginShell new shell: '/bin/zsh'; wrap: command.

	self assert: command program equals: '/opt/vms/pharo'.
	self assert: command arguments equals: #( 'Pharo.image' )
]

{ #category : 'tests' }
PhLLoginShellTest >> testWrapRunsTheCommandLineFromALoginShell [

	| command wrapped |
	command := SPXCommand program: '/opt/my vms/pharo' arguments: #( 'Pharo.image' ).
	command environmentAt: 'PHARO_WINDOW_DRIVER' put: 'OSSDL2Driver'.

	wrapped := PhLLoginShell new shell: '/bin/zsh'; wrap: command.

	self assert: wrapped program equals: '/bin/zsh'.
	self
		assert: wrapped arguments
		equals: #( '-l' '-c' 'exec env PHARO_WINDOW_DRIVER=OSSDL2Driver ''/opt/my vms/pharo'' Pharo.image' )
]

{ #category : 'tests' }
PhLLoginShellTest >> testWrapKeepsTheWorkingDirectory [

	| command |
	command := (SPXCommand program: 'pharo') workingDirectory: '/tmp/images'; yourself.

	self
		assert: (PhLLoginShell new shell: '/bin/zsh'; wrap: command) workingDirectory
		equals: command workingDirectory
]
