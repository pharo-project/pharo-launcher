"
Issue: https://github.com/pharo-contributions/OSSubprocess/issues/72
Pharo Launcher issue: https://github.com/pharo-project/pharo-launcher/issues/620
OSSubprocess branch encode-environment-variables (https://github.com/demarey/OSSubprocess), based on OSSubprocess master:
The environment variables given to a process were not encoded, while the command and its arguments are. A character above U+00FF (e.g. in a path with diacritics) failed with ""WideString did not understand #tfPointerAddress"" and no image could be launched. A character such as é reached the process as an invalid byte.

Patched methods (extension protocol *PharoLauncher-SpecPatches-OSSubprocessEnvironmentEncoding):
- OSSUnixSubprocess>>#collectEnvVariablesPointersInto:

I only document this patch. Remove me, my tag and the patched methods once the fix is in the OSSubprocess loaded by Pharo Launcher.
"
Class {
	#name : 'PhLPatchOSSubprocessIssue72',
	#superclass : 'Object',
	#category : 'PharoLauncher-SpecPatches-OSSubprocessEnvironmentEncoding',
	#package : 'PharoLauncher-SpecPatches',
	#tag : 'OSSubprocessEnvironmentEncoding'
}
