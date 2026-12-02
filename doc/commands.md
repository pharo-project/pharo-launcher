![Screenshot of Pharo Launcher toolbar](images/taskbar.png)

# Toolbar
The toolbar of the main window has two groups of buttons.

On the left, commands to add images, search a bad Pharo build and refresh the list:

* **New**: create a new Pharo image from a template. More information in [Create images](../create-images).
* **Import**: import an image from the file system. A pop-up will ask you if you want to import the whole image parent folder or just the image file and associated files (changes, sources, etc.).
* **From disk**: launch an image from anywhere on the file system.
* **Bisect**: find the first build of Pharo with a problem. More information in [Find the first bad build](../find-first-bad-build).
* **Refresh**: refresh the list of images by scanning again the image repository.

On the right, global commands:

* **VMs**: open a window to list and manage the Pharo Virtual Machines that can be used by Pharo Launcher. More information in the [Manage vms section](../manage-vms).
* **Settings**: open the Pharo Launcher Settings window. More information on the various settings in the [Settings section](../settings).
* **About**: open a dialog with information about the current Pharo Launcher version. When a newer version of Pharo Launcher is published, a red badge is shown on this button, and the dialog has a link to download it (see the setting *Check for Pharo Launcher update?*).
* **Quit**: exit Pharo Launcher.

You can also import an image by dropping its folder on the Pharo Launcher window.

# Images list
The main window lists your images with their name, architecture, Pharo version and last modification. Type in the filter field above the list to only show the images whose name matches.
The color of the last modification helps to find recent images: teal for less than 3 days, green for less than a week, orange for less than a month, grey for older images.

# Image commands
The panel below the list shows the selected image.
![Image details panel](images/image-description.png)

At its top:

* **Delete**: delete the selected image.
* **Show in folder**: open a system file browser on the selected image file.
* **Launch**: launch the selected image with the selected launch configuration.

Below, you can edit the description of the image, choose its launch configuration (see [Launch configurations](../launch-configurations)) and its initialization script (see [Image initialization script](../create-images#image-initialization-script)). The panel also shows the template the image was created from and its location.

![Image contextual menu commands](images/image-contextual-menu-commands.png) Right-click an image to get all image commands:

* **Launch**: launch the selected image with the selected launch configuration.
* **Launch without settings**: launch the selected image with the selected launch configuration **without global settings** (e.g. settings loaded for all your Pharo images or by Pharo image version).
* **Edit launch configurations**: open the [Launch configuration](../launch-configurations) editor.
* **Rename**: rename the image and move its files accordingly.
* **Copy image**: copy the image to a new name.
* **Show in folder**: open a system file browser on the image file.
* **Copy pathname**: copy the full path of the image file to the clipboard.
* **Copy launch command**: copy the command used by Pharo Launcher to launch the image with the selected launch configuration to the clipboard.
* **Create Template**: create a template from the image. The template will become available in the **Templates** category.
* **Create Template and delete image**: same as above, then delete the image.
* **Find first bad build...**: find the first build of Pharo with a problem. More information in [Find the first bad build](../find-first-bad-build).
* **Recreate**: delete the image and create it again from a fresh download of its template. The name of the image is kept.
* **Delete**: delete the image.

# Template commands
 ![Template contextual menu commands](images/template-commands.png) Template commands are available through the contextual menu of the templates list, in the image creation window:

 * you can rename a template
 * or delete a template from the local cache.

# Virtual Machine commands
In the [Virtual Machine manager](../manage-vms), the toolbar and the contextual menu of the list give:

* **Update**: update the selected virtual machines by fetching them again from their known location.
* **Show in Folder** (contextual menu): open a system file browser on the selected virtual machine. You can also click its location in the details panel.
* **Delete**: delete the selected virtual machines.
