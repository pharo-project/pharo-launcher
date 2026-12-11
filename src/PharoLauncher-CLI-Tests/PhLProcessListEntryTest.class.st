Class {
	#name : 'PhLProcessListEntryTest',
	#superclass : 'TestCase',
	#category : 'PharoLauncher-CLI-Tests-Utility',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Utility'
}

{ #category : 'tests' }
PhLProcessListEntryTest >> testCommandLineIncludes [

	| entry |
	entry := PhLProcessListEntry with: '  933 /opt/vms/pharo /home/me/images/My image/My image.image --no-quit'.

	self assert: (entry commandLineIncludes: 'My image.image').
	self deny: (entry commandLineIncludes: 'Other.image')
]

{ #category : 'tests' }
PhLProcessListEntryTest >> testCommandLineIncludesLeavesThePidOut [

	self deny: ((PhLProcessListEntry with: '933 /opt/vms/pharo /home/me/A.image') commandLineIncludes: '933')
]

{ #category : 'tests' }
PhLProcessListEntryTest >> testIsPharoImage [

	self assert: (PhLProcessListEntry with: '933 /opt/vms/pharo /home/me/A.image') isPharoImage.
	self assert: (PhLProcessListEntry with: '57499 /Users/me/vms/140-x64/Pharo.app/Contents/MacOS/Pharo /Users/me/B.image') isPharoImage.
	self deny: (PhLProcessListEntry with: '1974 /bin/zsh -l') isPharoImage.
	self deny: (PhLProcessListEntry with: '2048 /opt/vms/pharo --version') isPharoImage
]

{ #category : 'tests' }
PhLProcessListEntryTest >> testPidString [

	self assert: (PhLProcessListEntry with: '  933 /opt/vms/pharo /home/me/A.image') pidString equals: '933'
]
