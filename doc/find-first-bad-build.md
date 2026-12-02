# Find the first bad build
A problem appears in recent Pharo images, but not in older ones? Pharo Launcher helps you to find the first build of Pharo with the problem. It launches images between a build known to be good and a build known to be bad, and you tell whether the problem is there. Each answer removes half of the remaining builds: a problem introduced among 68 builds is found by evaluating at most 7 of them.

Click on the **Bisect** button of the main toolbar, or right-click the list of images and choose **Find first bad build...**, to open the window. You can go on using Pharo Launcher while it is open.

## Choose the builds
![Choose the Pharo version and the builds](images/bisection-setup.png)

* **Pharo version**: the version of Pharo to search. The version of the selected image is proposed, otherwise the latest one. Builds are available since Pharo 7.
* **Last good build**: the latest build that you know does not have the problem.
* **First bad build**: the earliest build that you know has the problem.
* **Initialization script**: a script run the first time each image is launched, for example to load your project (see [Image initialization script](../create-images#image-initialization-script)).

The first and the last builds of the version are proposed. Check that the first one is really good and the last one really bad, otherwise the result is meaningless.

Click on **Start** to download and launch the first build to evaluate. Builds and images are downloaded, so you need internet access.

## Evaluate the builds
![Evaluate a build](images/bisection-evaluation.png)

Look for the problem in the image, then answer. The next build is launched at once.

* **Good**: the problem is not in this build.
* **Bad**: the problem is in this build.
* **Skip**: you cannot tell, for example because the image does not start. Another build is evaluated instead.
* **Launch again**: launch the image of the current build again.
* **Undo**: forget the last answer. The image is not launched again.
* **Change builds**: choose another version or other builds. Images already created are used again.

## Get the result
![The first bad build](images/bisection-result.png)

The window shows the first bad build, and a link to the changes made in Pharo since the last good build. If builds were skipped just before the first bad one, the window shows all the builds where the problem may have appeared.

Images are created in a temporary folder and are not shown in the list of images. When you close the window, Pharo Launcher proposes to delete them. Quit these images first.

You can also do this search from a terminal with the [image bisect](../commands-cmd-line#image-bisect) command.
