#!/usr/bin/env bash

# import functions that are shared across unit tests
source PharoLauncherCommonFunctions.sh

#ensure that Shell unit test library is installed
ensureShunitIsPresent

#setup sample image name and template name
# Unique: the tests kill the processes of this image, never those of another run or of another image
TEST_IMAGE="PhLTestImage-$$-$RANDOM"
TEST_TEMPLATE="Pharo 10.0 - 64bit (stable)"
IMAGE_METADATA_FILE="meta-inf.ston"
TEST_IMAGE_PATH="$ROOT"/Pharo/images/$TEST_IMAGE

# setup commands for sample image manipulation
createTestImageCommand () {
    runLauncherScript image create $TEST_IMAGE --no-launch --templateName "$TEST_TEMPLATE"
    sed "s/PhLTestImage/$TEST_IMAGE/g" "$ROOT"/$IMAGE_METADATA_FILE > "$TEST_IMAGE_PATH"/$IMAGE_METADATA_FILE
}

launchTestImageCommand () {
    runLauncherScript image launch --detached $TEST_IMAGE
}

killTestImageCommand () {
    runLauncherScript process kill $TEST_IMAGE
}

deleteTestImageCommand () { 
    runLauncherScript image delete --force $TEST_IMAGE
}

processListCommand () {
    runLauncherScript process list
}

# The image is launched detached, from a login shell: its process may start after the launch command ends
processListCommandWhenTestImageIsLaunched () {
    local result=""
    for _ in $(seq 1 20); do
        result=$(processListCommand)
        [[ "$result" == *"$TEST_IMAGE"* ]] && break
        sleep 0.5
    done
    echo "$result"
}

killAllCommand () {
    runLauncherScript image kill --all
}

updateVMforTestImage () {
    runLauncherScript vm update 100-x64
}


oneTimeSetUp() {
    echo "Running oneTimeSetup..."
	setUpLauncherTestConfiguration
	echo "Setting up image template list."
	setupImageTemplateList
	echo "Updating VM for running Test image."
	updateVMforTestImage
	echo "Creating Test image."
	createTestImageCommand
}


testLauncherProcessListCommandWhenNoPharoImageRunningShouldReturnEmptyList(){
	result=$(processListCommand)
	#since VM prints some warnings, we need to check presence of image name from process list
	assertNotContainsPrinted "$result" "$TEST_IMAGE"
}

testLauncherProcessListCommandWhenImageIsLaunchedShouldReturnOneImage(){
    launchTestImageCommand > /dev/null
    result=$(processListCommandWhenTestImageIsLaunched)
    kill $(pgrep -l -f $TEST_IMAGE.image |  cut -d ' ' -f1)> /dev/null
    assertContainsPrinted "$result" "$TEST_IMAGE"
}

# Following unit test is disabled due to the fact that there are running concurrent builds on CI that might be killed accidentally by this test

# testLauncherKillAllCommandWithOneImageLaunchedShouldKillAll(){
# 	launchTestImageCommand > /dev/null
# 	result=$(processListCommand)
# 	assertContainsPrinted "$result" "$TEST_IMAGE"
# 	killAllCommand
# 	result=$(processListCommand)
# 	assertNotContainsPrinted "$result" "$TEST_IMAGE"
# }

 testLauncherKillCommandWithOneImageLaunchedShouldKillIt(){
 	launchTestImageCommand > /dev/null
 	result=$(processListCommandWhenTestImageIsLaunched)
 	assertContainsPrinted "$result" "$TEST_IMAGE"
 	killTestImageCommand
 	result=$(processListCommand)
 	assertNotContainsPrinted "$result" "$TEST_IMAGE"
 }

oneTimeTearDown() {
    #need this to suppress tearDown on script EXIT
    [[ "${_shunit_name_}" = 'EXIT' ]] && return 0

	echo "Running teardown..."
	echo "Killing Test image (if running)."
	kill $(pgrep -l -f $TEST_IMAGE.image | cut -d ' ' -f1) > /dev/null
	echo "Deleting Test image."
	deleteTestImageCommand
}

# Load shUnit2.
. $SHUNIT
