## Downloading Pharo Launcher
You can get Pharo Launcher from the [Pharo website](https://pharo.org/download).
The default download is a 64-bit version.

<p>
	<a class="btn download" href="https://files.pharo.org/pharo-launcher/windows"><i class="fa fa-windows"></i> Windows</a>
	<a class="btn download" href="https://files.pharo.org/pharo-launcher/mac-x64"><i class="fa fa-apple"></i> macOS x64 (Intel)</a>
	<a class="btn download" href="https://files.pharo.org/pharo-launcher/mac-arm64"><i class="fa fa-apple"></i> macOS arm64 (Apple silicon)</a>
	<a class="btn download" href="https://files.pharo.org/pharo-launcher/linux64"><i class="fa fa-linux"></i> GNU/Linux</a>
	<a class="btn " href="https://files.pharo.org/pharo-launcher/linux32"><i class="fa fa-linux"></i> GNU/Linux (32bit)</a>
</p>

## Upgrade notes
### Upgrading from Pharo Launcher 1.x to Pharo Launcher 2.x
Pharo Launcher are mostly compatibles between each other.
Pharo Launcher introduces a new serialization format for image metadata.
Pharo Launcher 1.x uses different files to store metadata:

- *meta-inf.ston* stores the template used to create the image 
- *description.txt* file contains the description of the image if any
- *pharo.version* file tells Pharo Launcher what is the pharo version of the image.

Pharo Launcher 2.x uses a single ston file to store all metadata: *meta-inf.ston*. It stores the origin template, the description and the pharo version as well as other informations like launch configurations (VM to use, VM and image arguments) and initialization script.
When using Pharo Launcher 2.x with pre-existing images, meta-data files will be parsed to fetch the metadata and will then be saved in *meta-inf.ston* with the new format.

It means **you will not loose information** but *meta-inf.ston* will be overriden, meaning that **going back to Pharo Launcher 1.x will throw error** when parsing this metadata file. 
Images and Virtual Machines files are not impacted by the update.
You may encouter problems with Pharo Launcher settings parsing. If so, just delete the problematic settings from the settings file.

## Install on Mac OS X
Double-click on the dmg file and drop Pharo Launcher app in Applications folder. 
![dmg installation](images/install-dmg.png)

The DMG files available from the [Pharo website](https://pharo.org/download) are the recommended way to install Pharo Launcher: they are signed and notarized. macOS only asks you to confirm the first time you open the application.

### Install from a GitHub release
The zip files attached to the [GitHub releases](https://github.com/pharo-project/pharo-launcher/releases) are neither signed with a developer certificate nor notarized. macOS puts them in quarantine when you download them, and Gatekeeper refuses to open the application.
If you trust the download, extract the archive and do one of the following:

* Remove the quarantine from a Terminal, in the folder where you extracted the archive:
```bash
xattr -dr com.apple.quarantine PharoLauncher.app
```
* Or try to open Pharo Launcher once, then go to *System Settings > Privacy & Security* and click on *Open Anyway*.

### Use Pharo Launcher from a Terminal
Create an alias to use Pharo Launcher in a Terminal
```bash
alias pharo-launcher='/Applications/PharoLauncher.app/Contents/Resources/pharo-launcher'
```
If you want the alias to be permanent, you have to define it in your shell startup script (e.g. `~/.bashrc`).

- Run Pharo Launcher in a Terminal
```bash
pharo-launcher --help
```

**Warning**: There is a high probability that the very first run of Pharo Launcher does nothing. In this case, just run it a second time and Pharo Launcher will open.

## Install on Windows
Run the installer and follow instructions. Be sure to install Pharo Launcher in a place where you have **write privileges**.

![Windows installer](images/windows-installer.png)

![Windows installer, choose path screen](images/windows-installer-2-folder.png)

![Windows installer, last screen](images/windows-installer-3-finish.png)

The installer wil create a shorcut on the Desktop as well as an application entry in the Windows menu.

![Windows desktop with Pharo Launcher shorcut](images/windows-shorcut.png)

**Warning**: Antinvirus can prevent Pharo Launcher to behave correctly
It has been reported on Windows that the Antivirus prevents Pharo Launcher to download the VMs needed to run images. A workaround is to whitelist PharoLauncher or to temporary disable the antivirus when you need to download new VMs.

### Install on Windows Linux Subsystem (WSL)
Thanks to Christopher Fuhrman, the original author of [these instructions](https://fuhrmanator.github.io/2019/02/27/Pharo-in-WSL.html).
#### Preparation
- Install and activate WSL following [Microsoft’s instructions](https://docs.microsoft.com/en-us/windows/wsl/install-win10).
- Install an X Server for Windows. You can use [VcXsrv](https://sourceforge.net/projects/vcxsrv/):
    - Run XLaunch from the start menu, which invokes a wizard.
    - Accept all the defaults on the wizard.
    - At the last page of the wizard, click *Save configuration* specifying `%appdata%\Microsoft\Windows\Start Menu\Programs\Startup` to have VcXsrv start automatically when you start Windows.
- You should `export DISPLAY=localhost:0` (e.g., in your WSL *~/.bashrc*).
- Install Mesa with the command `sudo apt install mesa-utils`.  
This is apparently needed because there are missing libraries for the X11 display used by Pharo. For reference, if you don’t do this step, you’ll get the following message that’s somewhat misleading:
```
$ ./pharo-ui
could not find display driver vm-display-X11; either:
- check that /home/myusername/pharo-dir/pharo-vm/lib/pharo/5.0-201901051900//vm-display-X11.so exists, or
- use the '-plugins <path>' option to tell me where it is, or
- remove DISPLAY from your environment.
```

#### Installation
Note: these instructions are almost the same as for a standard installation on GNU/Linux
- Download the latest version of the Linux 64 version of Pharo Launcher to your home directory:    
```bash
cd
curl -o pharo-launcher.zip -L https://files.pharo.org/pharo-launcher/linux64
```
- Unzip it (you may need to install the unzip tool with sudo apt install unzip):
```bash
unzip pharo-launcher.zip
```
Normally this will create a ~/pharolauncher directory.

- Run Pharo Launcher with the following command:
```bash
pharolauncher/pharo-launcher &
```

## Install on GNU/Linux
- Download the latest version of the Linux 64 version of Pharo Launcher to your home directory:    
```bash
cd
curl -o pharo-launcher.zip -L https://files.pharo.org/pharo-launcher/linux64
```
- Unzip the archive in a place where you have **write privileges** (you may need to install the unzip tool with sudo apt install unzip):
```bash
unzip pharo-launcher.zip
```
Normally this will create a ~/pharolauncher directory.
You can also do it through the UI

![Pharo Launcher archive extraction](images/pharo-launcher-unzip-linux.png)

- Create an alias to use Pharo Launcher in a Terminal
```bash
alias pharo-launcher='/home/me/pharo-launcher/pharo-launcher'
```
If you want the alias to be permanent, you have to define it in your shell startup script (e.g. `~/.bashrc`).

- Run Pharo Launcher UI
```bash
./pharolauncher/pharo-launcher-ui
```
![Pharo Launcher launch](images/pharo-launcher-launch-linux.png)

- Run Pharo Launcher in a Terminal
```bash
pharo-launcher --help
```
