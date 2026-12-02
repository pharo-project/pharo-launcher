Pharo Launcher comes with a few settings you can customize. Open them with the **Settings** button of the main toolbar.

Settings are saved as soon as you change them, in the `pharo-launcher/settings.ston` file of your preferences folder (e.g. `~/Library/Preferences/pharo-launcher` on macOS, `~/.config/pharo-launcher` on Linux, `%APPDATA%\pharo-launcher` on Windows). They are used again the next time you open Pharo Launcher.

The settings window has three tabs: **General**, **Appearance** and **Network**.

![Pharo Launcher settings](images/pharo-launcher-settings-browser.png)

## General
### Updates and templates
* Check for Pharo Launcher update? Check regularly (each day) if a newer version of Pharo Launcher is published (needs internet access). When one is, a red badge is shown on the About button, and the About dialog has a link to download it. A development version of Pharo Launcher is never checked.
* Check for template sources update? Check regularly (each day) if Pharo Launcher Template official sources has an update available (needs internet access). When one is, Pharo Launcher asks you whether to update the list of templates.
* Check for virtual machines update? Check regularly (each day) if an update is available for the installed virtual machines (needs internet access). When disabled, the server is not asked, and the status of virtual machines is the one of the last check.
* Show Pharo pull requests? Propose the images built by the Pharo CI for the open pull requests of Pharo, when creating an image (see [Template categories](../templates#template-categories)). These images run code that may not have been reviewed yet.
* Templates cleared at startup: When enabled, Launcher startup clears the Templates List. When disabled, Launcher startup retains the Templates List from last run.
* **Force template sources update** button: download the official list of templates now, without waiting for the daily check.

### Launch
* Quit On Launch: When enabled, Pharo Launcher quits when an image is launched. When disabled, Pharo Launcher stays alive when an image is launched.
* Launch image from a login shell: When enabled, Pharo Launcher starts a shell and launches the image from it, so that the image gets the environment variables defined in your shell startup files.
* Warn on image architecture mismatch? Get a warning when trying to launch an image with a different architecture than the Launcher (i.e. trying to launch a 32-bit image from Pharo Launcher 64-bit).

### Locations
* Template sources Url: URL for downloading the template list.
* Location of template sources file: Path to the directory that will contain Pharo Launcher template sources file.
* Location of your images: A directory where all your Pharo images will be saved and launched.
* Location of your image initialization scripts: A directory where all your Pharo images initialization scripts will be saved (executed once at image creation).
* VMs Directory: Path to the directory containing all the VMs to launch your Pharo images.

WARNING: You must have the read/write rights on folders. The path might need to escape some whitespace characters.

### Reset
Use this option only if you know what you are doing!

* Hard reset persistent state: One-shot action. Will put nil in all class variables of Pharo Launcher packages and restart the UI.

## Appearance
Choose the **light** or the **dark** theme of Pharo Launcher by clicking on its picture.

![Pharo Launcher appearance settings](images/settings-appearance.png)

## Network
![Pharo Launcher network settings](images/settings-network.png)

* Use HTTP Proxy: If enabled, then you will be able to set the proxy server and port. If disabled, then no HTTP proxy is used.
* HTTP Proxy server and HTTP Proxy port: The HTTP proxy to use (e.g. `proxy.mycompany.org` and `8080`).
* Exceptions: Domains that must not go through the proxy, separated by `;`.
* HTTP Proxy username and HTTP Proxy password: Credentials sent to the proxy if it requires an authentication.
