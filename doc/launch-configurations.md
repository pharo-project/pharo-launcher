In order to launch Pharo images, Pharo Launcher needs some information. The most important one is: **Which VM to use?** Pharo Launcher can solve this problem for you by using the recommended VM for the Pharo version of the image to launch.

*Example: For a Pharo 8.0, 64-bit image, Pharo Launcher will use the stable 64-bit virtual machine of Pharo 8.*

With this information, Pharo Launcher generates a *Default* launch configuration that will be used to launch the image.

The launch configuration of the selected image is shown in the **Configuration** drop list of the image details panel, below the images list.

![Launch configuration drop list in the image details panel](images/image-description.png)

You could want to customize this Default configuration or create additional ones, by example, to use another VM (e.g. headless VM), or to give extra arguments to the virtual machine and / or to the image.
That's why, if you click on the edit button at the right of the **Configuration** drop list (or select *Edit launch configurations* in the contextual menu of the image), Pharo Launcher will open a new window with the Launch configuration editor.

![Launch configuration drop list](images/launch-configuration-editor.png)

From this editor, you can:

* add/remove Launch configuration for the selected Pharo image,
* choose another VM than the one Pharo Launcher selected for you,
* add/remove arguments to the Virtual Machine,
* add/remove arguments to the image.

Clicking on **Apply** saves your changes. Clicking on **Save & select** saves them, closes the editor and selects the edited Launch configuration for the image, ready to be launched.

To launch images from a shell and get the environment variables of your shell startup files, enable the *Launch image from a login shell* [setting](../settings).
