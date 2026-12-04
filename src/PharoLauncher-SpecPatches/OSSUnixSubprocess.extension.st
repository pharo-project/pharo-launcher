Extension { #name : 'OSSUnixSubprocess' }

{ #category : '*PharoLauncher-SpecPatches-OSSubprocessEnvironmentEncoding' }
OSSUnixSubprocess >> collectEnvVariablesPointersInto: aPointer [
	"Creates the pair of KEY=VALUE string, allocating the memory and adding a null terminated char to each of the env.
	Each processed pair of KEY=VALUE is added to aPointer.
	The pair is encoded, as the command and its arguments are: a non-ASCII character could not be copied as is."
	envVariables keys withIndexDo: [ :aKey :index |
		| string pointer | 
		string := (aKey trimmed , '=', (envVariables at: aKey) trimmed encodeWith: encoding) asString. 
		"The +1 is because string must be NULL terminated"
		pointer := ExternalAddress allocate: string size + 1.
		self registerPointer: pointer.
		LibC memCopy: string to: pointer size: string size.
		pointer uint8AtOffset: string size put: 0. "string terminating null char"
		aPointer platformUnsignedLongAt: ((index - 1) * self systemAccessor sizeOfPointer) + 1 put: pointer value
	].
	"The array of pointers also needs to finish with a NULL"
	aPointer platformUnsignedLongAt: (envVariables keys size * self systemAccessor sizeOfPointer) + 1 put: 0

]
