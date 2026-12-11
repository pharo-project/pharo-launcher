Class {
	#name : 'PhLCommandLinePrinterTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-Tests-Core',
	#package : 'PharoLauncher-Tests-Core'
}

{ #category : 'private' }
PhLCommandLinePrinterTest >> printForUnix: aCommand [

	^ (PhLCommandLinePrinter forPlatform: UnixPlatform new) print: aCommand
]

{ #category : 'private' }
PhLCommandLinePrinterTest >> printForWindows: aCommand [

	^ (PhLCommandLinePrinter forPlatform: WinPlatform new) print: aCommand
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixEmptyArgumentIsQuoted [

	self
		assert: (self printForUnix: (SPXCommand program: 'pharo' arguments: #( '' )))
		equals: 'pharo '''''
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixEnvironmentComesBeforeTheProgramSortedByName [

	| command |
	command := SPXCommand program: 'pharo'.
	command
		environmentAt: 'SQUEAK_PLUGINS' put: '';
		environmentAt: 'PHARO_WINDOW_DRIVER' put: 'OSSDL2Driver';
		environmentAt: 'LD_LIBRARY_PATH' put: '/opt/my vm/lib'.

	self
		assert: (self printForUnix: command)
		equals: 'LD_LIBRARY_PATH=''/opt/my vm/lib'' PHARO_WINDOW_DRIVER=OSSDL2Driver SQUEAK_PLUGINS='''' pharo'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixRemovedVariablesAreUnsetByEnv [

	| command |
	command := SPXCommand program: 'pharo'.
	command
		withoutEnvironmentVariable: 'PHARO_WINDOW_DRIVER';
		withoutEnvironmentVariable: 'DISPLAY';
		environmentAt: 'SQUEAK_PLUGINS' put: ''.

	self
		assert: (self printForUnix: command)
		equals: 'env -u DISPLAY -u PHARO_WINDOW_DRIVER SQUEAK_PLUGINS='''' pharo'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixProgramAndArguments [

	self
		assert: (self printForUnix: (SPXCommand program: '/opt/vms/pharo' arguments: #( '--headless' 'Pharo.image' )))
		equals: '/opt/vms/pharo --headless Pharo.image'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixQuotesWordsWithSpecialCharacters [

	self
		assert: (self printForUnix: (SPXCommand program: '/opt/my vms/pharo' arguments: #( 'My image.image' '$HOME' 'a;b' )))
		equals: '''/opt/my vms/pharo'' ''My image.image'' ''$HOME'' ''a;b'''
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixSingleQuoteInsideAWord [

	self
		assert: (self printForUnix: (SPXCommand program: 'pharo' arguments: #( 'it''s' )))
		equals: 'pharo ''it''\''''s'''
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testUnixWorkingDirectoryComesFirst [

	| command |
	command := (SPXCommand program: 'pharo') workingDirectory: '/tmp/my images'; yourself.

	self
		assert: (self printForUnix: command)
		equals: 'cd ''' , command workingDirectory , ''' && pharo'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testWindowsEnvironmentIsSetBeforeTheProgram [

	| command |
	command := SPXCommand program: 'Pharo.exe'.
	command environmentAt: 'PHARO_WINDOW_DRIVER' put: 'OSSDL2Driver'.

	self
		assert: (self printForWindows: command)
		equals: 'set "PHARO_WINDOW_DRIVER=OSSDL2Driver" && Pharo.exe'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testWindowsRemovedVariablesAreSetToNothing [

	| command |
	command := SPXCommand program: 'Pharo.exe'.
	command withoutEnvironmentVariable: 'PHARO_WINDOW_DRIVER'.

	self
		assert: (self printForWindows: command)
		equals: 'set "PHARO_WINDOW_DRIVER=" && Pharo.exe'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testWindowsQuotesWordsWithSpacesAndDoubleQuotes [

	self
		assert: (self printForWindows: (SPXCommand program: 'C:\My VMs\Pharo.exe' arguments: #( 'My image.image' 'say "hi"' 'plain' )))
		equals: '"C:\My VMs\Pharo.exe" "My image.image" "say \"hi\"" plain'
]

{ #category : 'tests' }
PhLCommandLinePrinterTest >> testWindowsWorkingDirectoryChangesTheDriveToo [

	| command |
	command := (SPXCommand program: 'Pharo.exe') workingDirectory: '/tmp/images'; yourself.

	self
		assert: (self printForWindows: command)
		equals: 'cd /d ' , command workingDirectory , ' && Pharo.exe'
]
