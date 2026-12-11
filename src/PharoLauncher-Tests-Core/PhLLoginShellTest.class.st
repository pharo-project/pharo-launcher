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
PhLLoginShellTest >> testRunsTheCommandWithoutTheVariablesItLeavesOut [

	| command result |
	OSPlatform current isWindows ifTrue: [ ^ self skip: 'No login shell on Windows' ].
	command := SPXCommand program: 'sh' arguments: #( '-c' 'echo "[${PHL_LOGIN_SHELL_TEST-unset}]"' ).
	command withoutEnvironmentVariable: 'PHL_LOGIN_SHELL_TEST'.

	"The shell gets the variable, as from a profile that sets it: only env, run after the profile, can leave it out"
	result := (PhLLoginShell new shell: '/bin/sh'; wrap: command)
		          environmentAt: 'PHL_LOGIN_SHELL_TEST' put: 'set by the profile';
		          runIn: PhLSpawner current.

	self assert: result isSuccess.
	self assert: result stdoutString trimRight equals: '[unset]'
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
	command
		environmentAt: 'SQUEAK_PLUGINS' put: '';
		withoutEnvironmentVariable: 'PHARO_WINDOW_DRIVER'.

	wrapped := PhLLoginShell new shell: '/bin/zsh'; wrap: command.

	self assert: wrapped program equals: '/bin/zsh'.
	self
		assert: wrapped arguments
		equals: #( '-l' '-c' 'exec env -u PHARO_WINDOW_DRIVER SQUEAK_PLUGINS= ''/opt/my vms/pharo'' Pharo.image' )
]

{ #category : 'tests' }
PhLLoginShellTest >> testWrapKeepsTheWorkingDirectory [

	| command |
	command := (SPXCommand program: 'pharo') workingDirectory: '/tmp/images'; yourself.

	self
		assert: (PhLLoginShell new shell: '/bin/zsh'; wrap: command) workingDirectory
		equals: command workingDirectory
]
