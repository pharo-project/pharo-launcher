# Pharo Launcher [![CI](https://github.com/pharo-project/pharo-launcher/actions/workflows/CI.yml/badge.svg)](https://github.com/pharo-project/pharo-launcher/actions/workflows/CI.yml)
The Pharo Launcher is a cross-platform application that
- lets you manage your Pharo images (launch, rename, copy and delete);
- lets you download image templates (i.e., zip archives) from many
  different sources (e.g., Jenkins, files.pharo.org, and your local cache);
- lets you create new images from any template,
- automatically find and download the appropriate VM to launch your images.

<img src="./doc/images/pharo-launcher-main-window.png" height="450" alt="A Pharo Launcher screenshot">

The idea behind the Pharo Launcher is that you should be able to access it very rapidly from your OS application launcher. As a result,
launching any image is never more than 3 clicks away.

Please report bugs on the 'Launcher' project at [https://github.com/pharo-project/pharo-launcher/issues](https://github.com/pharo-project/pharo-launcher/issues)

You can contribute to this project. All classes and most methods are commented. There are unit tests. Please contribute!

- **Source code:** [https://github.com/pharo-project/pharo-launcher](https://github.com/pharo-project/pharo-launcher)
- **CI:** [https://github.com/pharo-project/pharo-launcher/actions](https://github.com/pharo-project/pharo-launcher/actions) [![CI](https://github.com/pharo-project/pharo-launcher/actions/workflows/CI.yml/badge.svg)](https://github.com/pharo-project/pharo-launcher/actions/workflows/CI.yml)

## Motivations
In the past, I had several folders with images everywhere on my HD. Sometimes with the VM, sometimes without. Lots of image searching as you can imagine.
Now, my HD is now much cleaner - all images are in a central place and I need only one icon/starter on the desktop to open. PharoLauncher is also a convenient tool to download specific image update versions if you want to reproduce or fix Pharo bugs. I also associated one of the unused laptop keys with PharoLauncher - so the world of Smalltalk is just one click away...

## How to install?
Download Pharo Launcher for your system from https://pharo.org/download, then:
- **macOS**: open the DMG and drop Pharo Launcher into *Applications*.
- **Windows**: run the installer and choose a folder where you have write privileges.
- **GNU/Linux**: extract the archive in a folder where you have write privileges and run `pharo-launcher-ui`.

The macOS installers are signed and notarized. The zip files of the GitHub releases are not: macOS puts them in quarantine and refuses to open the application.
If you trust the download, remove the quarantine from the extracted application:
```bash
xattr -dr com.apple.quarantine PharoLauncher.app
```

See the [installation documentation](https://pharo-project.github.io/pharo-launcher/latest/installation/) for detailed instructions.

## How to use it?
Open Pharo Launcher: its main window lists your images. The list is empty on a new computer.

1. Click on **New** in the toolbar to create an image.
2. Select a template category, then a template. By default, choose the current stable Pharo image in *Official distributions*. Other categories have images of Moose, of Pharo courses, of the development version of Pharo, etc.
3. Give a name to your image and click on **Create image**. The template is downloaded, and the image gets its own folder (see [Where are my images?](#where-are-my-images)).
4. Select your image in the list and click on **Launch**. Pharo Launcher downloads the appropriate virtual machine if needed.

Right-click an image to get all its commands, e.g. **Show in folder** to open its folder. Use the **Settings** button to change the location of your images, or whether Pharo Launcher quits when an image is launched.

See the [documentation](https://pharo-project.github.io/pharo-launcher/latest/) for more information.

### Warning: Antinvirus can prevent Pharo Launcher to behave correctly
It has been reported on Windows that the Antivirus prevents Pharo Launcher to download the VMs needed to run images. A workaround is to whitelist PharoLauncher or to temporary disable the antivirus when you need to download new VMs.

## Where are my images?
Launcher files are considered as user documents and so, they are stored in the user document folder, i.e.:
- *$HOME/Documents/Pharo* on OS X,
- *$HOME/My Documents/Pharo* on windows,
- *$HOME/Pharo* on Linux (some Linux distributions provide a document folder but some others not, so we put it in the HOME directory in all cases).
In this folder, you will find your images and virtual machines needed to run images.

### What does the Pharo launcher to launch an image? 
To run an image, Pharo launcher needs to determine the appropriate virtual machine to run it and fetch it from the web if it is not available.
The process is as following:
1. determine the image format version
2. find (and optionally fetch) a compatible VM (a VM able to run this image format) and run the image to get its Pharo version number
3. find (and optionally fetch) the appropriate VM for this specific Pharo image version. Sources files are also downloaded with the VM when applicable.
4. run the image with the appropriate VM

## How would I make my own templates available via Pharo Launcher?
See the [templates documentation](https://pharo-project.github.io/pharo-launcher/latest/templates/#make-my-own-templates-available).

## Things to know:
If it does not launch on your box then set a breakpoint in PhLImage>>launch to debug.

**Important note**: the launcher currently does not fit with the "Save as" image style - since each launcher image
has to be in a new directory. So either use the "Copy" image, then "Launch" and then only "Save" in the target image or copy the "Saved as" image in a new folder and refresh the Launcher view on the right side.

## Develop the Pharo Launcher

Download the latest stable Pharo image and use Iceberg (Pharo git client) to clone this repository.
Once done, you can load the project through Metacello integration (uses BaselineOfPharoLauncher).

```Smalltalk
Metacello new
	baseline: 'PharoLauncher';
	repository: 'github://pharo-project/pharo-launcher:dev/src';
	load
 ```

Then evaluate  "PharoLauncherApplication open". You can also launch it from the World menu.
