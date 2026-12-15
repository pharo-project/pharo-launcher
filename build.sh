#!/usr/bin/env bash

set -ex

# Pharo Launcher build script
#
# We expect to have $PHARO_VERSION and $VM parameter available in the environment
# $PHARO_VERSION : 			version of the Pharo image, e.g. 61
# $VM : 			version of the VM, e.g. vm
# $ARCHITECTURE : 	targeted architecture 32 or 64 bits. Default will be 32.
# $UI_BACKEND : 	UI backend of the mac package: gtk (default) or morphic.
# $IS_RELEASE : 	true when building a release: its dependencies must be pinned to releases.

# Script parameters
# $1: the target to run

function prepare_image() {
	if [ "$IS_RELEASE" = "true" ]; then
		check_release_dependencies
	fi
	echo "$PHARO_VERSION" > 'pharo.version'
	# Loading the launcher downloads nothing when the library is already next to the image
	fetch_subprocess_library_to . "$(host_subprocess_system)" "$(host_subprocess_processor)"
	$PHARO --headless PharoLauncher.image --version > version.txt
	$PHARO --headless PharoLauncher.image eval --save load-pl.st
}

function run_tests() {
	rm -rf ~/Pharo # clean posssible remaining Pharo files
	$PHARO --headless PharoLauncher.image test --junit-xml-output "PharoLauncher.*"	
	# The shell CLI tests list and kill image processes: the process commands are not supported on Windows
	if [ "$(host_subprocess_system)" != "windows" ]; then
		run_shell_cli_tests
	fi
}

#this will run integration tests for CLI interface of Pharo Launcher
function run_shell_cli_tests() {
	pushd test
	for f in test*.sh; do
		echo "Running CLI test suite $f ..."
  		SHUNIT_COLOR=none bash "$f"
	done
	popd
}

function make_pharo_launcher_deloyed() {
	$PHARO --headless PharoLauncher.image eval --save "PhLDeploymentScript doAll"

	# Set the launcher version on Pharo 
	LAUNCHER_VERSION=$(eval 'git describe --tags --always')
	$PHARO --headless PharoLauncher.image eval --save "PhLAboutCommand version: '$LAUNCHER_VERSION'"  

        # Avoid to have PL core dir set to the slave location and having an outdated list of templates
	$PHARO --headless PharoLauncher.image eval --save \
		"PhLTemplateSources resetLauncherCoreDir.
		PhLDeploymentScript resetPharoLauncherIcebergRepositoryLocation"
}

function package_linux_version() {
	set_env
	OUTPUT_PATH=build
	RESOURCES_PATH=$OUTPUT_PATH/shared
	rm -f $OUTPUT_PATH; mkdir $OUTPUT_PATH
	mkdir $OUTPUT_PATH/icons; cp icons/pharo-launcher.png $OUTPUT_PATH/icons/
	cp linux/pharo-launcher-ui $OUTPUT_PATH/
	cp scripts/pharo-launcher.sh $OUTPUT_PATH/pharo-launcher
	mkdir $RESOURCES_PATH
	copy_current_stable_image_to $RESOURCES_PATH
	expand_all_templates $OUTPUT_PATH
	cp PharoLauncher.image $RESOURCES_PATH
    cp PharoLauncher.changes $RESOURCES_PATH
    cp Pharo*.sources $RESOURCES_PATH
	fetch_subprocess_library_to $RESOURCES_PATH unix "$ARCH_SUFFIX"
	fetch_current_vm_to $OUTPUT_PATH
	# ensure the linux scripts are executable
	chmod +x "$OUTPUT_PATH/pharo-launcher" "$OUTPUT_PATH/pharo-launcher-ui" || true
	mv build pharo-launcher
	tar -cvf pharo-launcher-linux.tar pharo-launcher
}

function copy_mac_icon_files_to() {
	cd icons
	./build-icns.sh pharo-launcher.png PharoLauncher.iconset
	cd ..
	cp icons/PharoLauncher.icns $1
	cp icons/PharoImage.icns $1
	cp icons/PharoChanges.icns $1
	cp icons/PharoSources.icns $1
}

function package_mac_version() {
	set_env
	OUTPUT_PATH=PharoLauncher.app/Contents
	RESOURCES_PATH=$OUTPUT_PATH/Resources
	BIN_PATH=$OUTPUT_PATH/MacOS
	cp mac/Info.plist.template $OUTPUT_PATH/
	cp -R mac/MainMenu.nib $RESOURCES_PATH/English.lproj/
	expand_all_templates $OUTPUT_PATH
	configure_mac_ui_backend "$OUTPUT_PATH/Info.plist"
	copy_current_stable_image_to $RESOURCES_PATH
	copy_mac_icon_files_to $RESOURCES_PATH/
	fetch_current_mac_vm_to $(pwd)/$OUTPUT_PATH
	# With the libraries of the VM, to be signed with them
	fetch_subprocess_library_to $BIN_PATH/Plugins macosx "$ARCH_SUFFIX"
	cp scripts/pharo-launcher.sh $RESOURCES_PATH/pharo-launcher && chmod +x $RESOURCES_PATH/pharo-launcher
	mv $BIN_PATH/pharo.signatures $RESOURCES_PATH/ || true
	# Replacing the VM Info.plist and resources breaks the VM ad-hoc signature,
	# and macOS refuses to open an arm64 app with an invalid signature (error -54).
	codesign --force --deep --sign - PharoLauncher.app

	# The signed DMG is also built from the DMG root
	local dmg_root="dmg-root"
	local generated_dmg="PharoLauncher-$VERSION_NUMBER$UI_BACKEND_SUFFIX.dmg"
	rm -rf "$dmg_root"
	./mac/make-dmg-root.sh --app PharoLauncher.app --version "$VERSION_NUMBER" --output "$dmg_root"
	tar -cf "PharoLauncher-mac-dmg-root-$VERSION_NUMBER$UI_BACKEND_SUFFIX.tar" "$dmg_root"
	./mac/build-dmg.sh "$dmg_root" "$generated_dmg"
	md5 "$generated_dmg" > "$generated_dmg.md5sum"
}

# The GTK backend is started headless in a worker thread through `run launcher`.
# The Morphic backend is obtained by opening the deployed image with a world
# (see PhLDeploymentScript>>#launcherStartUp) rendered by the SDL2 driver.
function configure_mac_ui_backend() {
	local PLIST=$1
	case "$UI_BACKEND" in
		gtk)	;;
		morphic)
			/usr/libexec/PlistBuddy \
				-c "Delete :PharoHeadless" \
				-c "Delete :PharoWorker" \
				-c "Delete :PharoImageParameters" \
				-c "Add :LSEnvironment dict" \
				-c "Add :LSEnvironment:PHARO_WINDOW_DRIVER string OSSDL2Driver" \
				"$PLIST"
			;;
	esac
}

function set_env() {
	DATE=$(date +%Y.%m.%d)
	case "$ARCHITECTURE" in
	        32) ARCH_SUFFIX="x86"
	        	;;
	        64) ARCH_SUFFIX="x64"
	        	;;
	        arm64) ARCH_SUFFIX="arm64"
	        	;;
	        *) 	echo "Error! Architecture $ARCHITECTURE is not supported!"
				exit 1
				;;
	esac
	VERSION_NUMBER="$VERSION-$ARCH_SUFFIX"
	case "$UI_BACKEND" in
		gtk) UI_BACKEND_SUFFIX="" ;;
		morphic) UI_BACKEND_SUFFIX="-morphic" ;;
		*)	echo "Error! UI backend $UI_BACKEND is not supported (gtk or morphic)!"
			exit 1
			;;
	esac
}

function copy_current_stable_image_to() {
	local DEST_PATH=${1:-.} # If no argument given, use current working dir
	local IMAGES_PATH=$DEST_PATH/images
	mkdir "$IMAGES_PATH"
	wget --progress=dot:mega -P "$IMAGES_PATH" https://files.pharo.org/image/stable/stable-64.zip
    mv "$IMAGES_PATH/stable-64.zip" "$IMAGES_PATH/pharo-stable.zip"
}

function fetch_current_vm_to() {
	local DEST_PATH=${1:-.} # If no argument given, use current working dir
	set_arch_path
	local LINUX_VM_PATH="pharo-vm-Linux-$VM_ARCH_PATH-stable.zip"
	test -f $LINUX_VM_PATH || wget --progress=dot:mega http://files.pharo.org/get-files/$PHARO_VERSION/$LINUX_VM_PATH
  
	if [ -f "$LINUX_VM_PATH" ] ; then
	    unzip -q "$LINUX_VM_PATH" -d "$DEST_PATH/tmp"
		mkdir "$DEST_PATH/pharo-vm/"
	    mv "$DEST_PATH"/tmp/* "$DEST_PATH/pharo-vm/"
	else
	    echo "Warning: Cannot find Linux VM!"
	fi
}

function fetch_current_mac_vm_to() {
	# Only works for VM >= 90. If you need a VM < 90, you need to 
	# udpate this method to use either the old or new VM URL format (see zeroconf).
	local DEST_PATH=${1:-.} # If no argument given, use current working dir
	set_arch_path
	# local VM_URL="http://files.pharo.org/get-files/$PHARO_VERSION/pharo-vm-Darwin-${VM_ARCH_PATH}-gtk-stable.zip"
	# local VM_URL="https://files.pharo.org/temp/pharo-vm-Darwin-${VM_ARCH_PATH}-gtk-stable.zip"
	local VM_URL="https://files.pharo.org/get-files/$PHARO_VERSION/pharo-vm-Darwin-${VM_ARCH_PATH}-stable.zip"
	local VM_TMP_PATH="$DEST_PATH/tmp"
	mkdir "$VM_TMP_PATH" && cd "$VM_TMP_PATH"
	VM_ZIP="${VM_TMP_PATH}/vm.zip"
	curl --silent --location --compressed --output "${VM_ZIP}" ${VM_URL}
	if [ -f "${VM_ZIP}" ] ; then
		unzip -q "${VM_ZIP}" -d "$VM_TMP_PATH"
	    # Ensuring bin and plugins
	    mv "$VM_TMP_PATH/Pharo.app/Contents/MacOS" "$DEST_PATH"
	    # Need to add this ugly '*' outside double-quotes to be able to copy the content of the folder (and not the folder itself) on linux
	    cp -R "$VM_TMP_PATH/Pharo.app/Contents/Resources/"* "$DEST_PATH/Resources"

	    cd -
	    rm -rf "$VM_TMP_PATH"
	else
	    echo "Warning: Cannot find Mac OS VM!"
	fi
}

# The release of demarey/SubProcess whose C library goes with the Smalltalk code the baseline loads:
# its tag, or the latest-dev prerelease while the baseline follows main
function subprocess_release() {
	local ref
	ref=$(sed -n "s|.*github://demarey/SubProcess:\([^/']*\)/src.*|\1|p" src/BaselineOfPharoLauncher/BaselineOfPharoLauncher.class.st)
	if [ "$ref" = "main" ]; then
		echo "latest-dev"
	else
		echo "$ref"
	fi
}

# Put the C library of Subprocess for a platform in a directory.
# $1: the directory, $2: the system (macosx, unix or windows), $3: the processor (x64 or arm64)
function fetch_subprocess_library_to() {
	local DEST_PATH=$1
	local SYSTEM=$2
	local PROCESSOR=$3
	local LIBRARY
	case "$SYSTEM" in
		macosx) LIBRARY="libspx_subprocess.dylib" ;;
		unix) LIBRARY="libspx_subprocess.so" ;;
		windows) LIBRARY="spx_subprocess.dll" ;;
		*)	echo "Error! System $SYSTEM is not supported by Subprocess!"
			exit 1
			;;
	esac
	local URL="https://github.com/demarey/SubProcess/releases/download/$(subprocess_release)/spx_subprocess-$SYSTEM-$PROCESSOR.${LIBRARY##*.}"
	mkdir -p "$DEST_PATH"
	curl --fail --silent --show-error --location --output "$DEST_PATH/$LIBRARY" "$URL"
}

# A release ships the C library of a Subprocess release, never the latest-dev one of a branch that keeps moving
function check_release_dependencies() {
	if [ "$(subprocess_release)" = "latest-dev" ]; then
		echo "Error! A release cannot load Subprocess from its main branch: pin a release tag in BaselineOfPharoLauncher>>#subprocess:"
		exit 1
	fi
}

function host_subprocess_system() {
	case "$(uname -s)" in
		Darwin) echo "macosx" ;;
		Linux) echo "unix" ;;
		*) echo "windows" ;;
	esac
}

function host_subprocess_processor() {
	case "$(uname -m)" in
		arm64|aarch64) echo "arm64" ;;
		*) echo "x64" ;;
	esac
}

function set_arch_path() {
	case "$ARCHITECTURE" in
	    64) export VM_ARCH_PATH="x86_64"
	        ;;
		arm64) export VM_ARCH_PATH="arm64"
	        ;;
	    *) 	echo "Error! Architecture $ARCHITECTURE is not supported!"
			export VM_ARCH_PATH=
			exit 1
			;;
	esac
}

function expand_all_templates() {
	local OUTPUT_PATH=$1
	local OPTION_WHEN=`date +"%B %d, %Y"`
	set_env
	find "$OUTPUT_PATH" -name "*.template" | while read FILE ; do
		sed \
			-e "s/%{NAME}/PharoLauncher/g" \
			-e "s/%{TITLE}/PharoLauncher/g" \
			-e "s/%{VERSION}/$VERSION-$DATE/g" \
			-e "s/%{WHEN}/$OPTION_WHEN/g" \
				"$FILE" > "${FILE%.*}"
		rm -f "$FILE"
	done
}

PHARO_VERSION=${PHARO_VERSION:=140}  # If PHARO_VERSION not set, set it to 140.
VM=${VM:=signedVm}	# If VM not set, set it to signedVm.
ARCHITECTURE=${ARCHITECTURE:-'64'}	# If ARCHITECTURE not set, set it to 64 bits
UI_BACKEND=${UI_BACKEND:-'gtk'}	# UI backend of the mac package: gtk or morphic

SCRIPT_TARGET=${1:-all}
SHOULD_SIGN=${SHOULD_SIGN:-false}
echo "Running target $SCRIPT_TARGET"
echo "Using a Pharo$PHARO_VERSION image and ${ARCHITECTURE}-bits $VM virtual machines from get-files."

case $SCRIPT_TARGET in
prepare)
  prepare_image
  ;;
test)
  run_tests
  ;;
make-deployed)
  make_pharo_launcher_deloyed
  ;;
linux-package)
  package_linux_version
  ;;
mac-package)
  package_mac_version "$SHOULD_SIGN"
  ;;
# The Windows package is made by the CI job: it only needs the Subprocess library next to Pharo.exe and the image
# $2: the directory of the package
win-subprocess-library)
  fetch_subprocess_library_to "$2" windows x64
  ;;
*)
  echo "No valid target specified! Exiting"
  ;;
esac
