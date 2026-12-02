Templates are the only way to create images. They are materialized by a zip file containing the Pharo image and all its associated file.

For example, the Pharo 8 official template is composed of:

* the sources file: Pharo8.0-32bit-278304f.sources
* the image: Pharo8.0-SNAPSHOT-64bit-278304f.image
* the changes file: Pharo8.0-SNAPSHOT-64bit-278304f.changes
* the pharo version number file (used by Pharo Launcher if present): pharo.version

## Template categories
![List of official template categories](images/template-categories.png){: style="width:200px"}

* Pharo Courses: images used by Pharo courses: the Pharo MOOC image, a Pharo 10 image and the Smic image of the Compiler Course.
* Official distributions : list of templates officialy supported by Pharo. You will find here latest Pharo images (development, stable, old stable) and Moose images.
* Spec-Toplo, Pharo-Music distributions, Pharo-LLM distributions: images of these projects, with their libraries already loaded.
* Deprecated distributions: old Pharo and Moose images version (since Pharo 2.0)
* Pharo xx (stable): all versions of the current stable Pharo version
* Pharo xx (development version): all versions of the current development Pharo version
* Pharo IoT (PharoThings) and Pharo Remote Development (TelePharo): images published by these projects.
* Pharo pull requests: images built by the Pharo CI for the open pull requests of Pharo, the most recent first. The description of the created image has the link to the pull request. *[failed build]* means that no build succeeded: the last one may have no image. *[not the last build]* means that the last build failed: the image is the one of the last successful build. Warning: these images run code that may not have been reviewed yet. You can hide this category with the setting *Show Pharo pull requests?*.
* Templates: This category contains templates that are available locally (i.e. without network connection). By default, it only contains the current Pharo stable image that is shipped with Pharo Launcher. Once you start downloading some templates, they are cached in this category for further reuse. When you create an image from a remote template again, Pharo Launcher asks the server whether the template changed (without downloading it): the cached archive is reused if it did not change, and downloaded again otherwise. Warning: creating an image from this category directly always uses the cached version, even if the template was updated on the server since.

There are different kind of categories:

* Fixed URL: Represent a list of templates that is defined at construction time. The interesting property of this group is that is does not require the network to be shown. The network is only needed to actually download a template.
* HTTP listing: Represent a list of templates as given by an HTML webpage. `<a href="*.zip">` are searched in the webpage. You can also provide a regular expression to filter files.
* Jenkins server: group of templates provided by a Jenkins server. I use Jenkins' JSON API to get the data from the server.
* Cache: special group taking care of caching locally downloaded templates from other template categories.

## Make my own templates available
There are different ways:

- [Create your own template](#create-your-own-template) from one of your images.
- [Add your own list of template categories](#create-your-own-list-of-template-categories), e.g. pointing to the zip files published by your CI.
- Propose to add your template to the official list of templates: open a pull request changing the `sources.list` file of the [Pharo Launcher repository](https://github.com/pharo-project/pharo-launcher).

## Create your own template
You can create your own templates from Pharo Launcher. From any image in the image list, right-click and select `Create template` or `Create template and delete image`. It will create a zip file from the selected image and put it in the Templates category under the provided name.

## Create your own list of template categories
Pharo already provides a wide range of templates but you can provide your own categories. It is useful to add templates that are private (e.g. private jenkins instance) or only of interest for you. It is doable thanks to the `mysources.list` file, located in the folder of the `Location of template sources file` [setting](settings.md). If present, this file defines additional template sources beyond the official list of templates. At this time, there is no UI to edit it: generate it with a script, or write it by hand.

The scripts below have to be evaluated from an image where Pharo Launcher is [loaded](contribute.md). They write the file returned by `PhLUserTemplateSources sourcesFile`: if it is not in the folder used by your Pharo Launcher, move it there.

The easiest way to start is to generate an example file, with a category of each kind you can add, and to adapt it. If the file already exists, it is not changed and an error is signaled.
```smalltalk
PhLUserTemplateSources generateExampleFile
```

You can also generate the file from your own list of categories. Warning: this script overwrites your `mysources.list` file if you already have one.
```smalltalk
| sources |
sources := {
	PhLTemplateSource new
		type: #HttpListing;
		name: 'User-defined http listing';
		url: 'http://myserver.org/myimages/';
		yourself.
	PhLTemplateSource new
		type: #JenkinsServer;
		name: 'My Jenkins server';
		url: 'https://jenkins.mycompany.org';
		username: 'john';
		password: 'doefkwoiekfdoekdw2302ek349039e';
		yourself }.

PhLTemplateSources flush: sources in: PhLUserTemplateSources sourcesFile
```

You can also edit the file directly. Its format is [STON](https://github.com/svenvc/ston), which looks like JSON. Warning: take care to separate each template category by a comma. All categories should be enclosed inside `[]`. Here is the `mysources.list` file generated by this last script:
```json
[
	PhLTemplateSource {
		#type : #HttpListing,
		#name : 'User-defined http listing',
		#url : 'http://myserver.org/myimages/'
	},
	PhLTemplateSource {
        #type : #JenkinsServer,
        #name : 'My Jenkins server',
        #url : 'https://jenkins.mycompany.org',
        #username : 'john',
        #password: 'doefkwoiekfdoekdw2302ek349039e'
    }
]
```
Categories and templates that Pharo Launcher cannot read or does not know (e.g. an unknown `#type`) are ignored, without any message. If one of your categories is not displayed, check its entry in the file.

The same file format is used by the official list. To replace the official list by yours, e.g. for your whole team, publish your file on a server and set its URL in the `Template sources Url` [setting](settings.md).

### Add a JenkinsServer server
You can declare your own Jenkins server by providing its URL and using the #JenkinsServer type.
```json
    PhLTemplateSource {
        #type : #JenkinsServer,
        #name : 'Another Jenkins server',
        #url : 'https://ci.inria.fr/moose/'
    }
```
The name will be displayed as the template category. Url will be used to determine Jenkins API to query to get jobs, builds, runs, etc.

You can alse declare a **private Jenkins server** by providing a secure (i.e. using **https** protocol) URL to access it, a username and its associated token. 
We advise you to generate an API token and not to use directly your password. See https://jenkins.io/blog/2018/07/02/new-api-token-system/ for more information.
The token has to be specified in the `password` entry.
```json
    PhLTemplateSource {
        #type : #JenkinsServer,
        #name : 'My Jenkins server',
        #url : 'https://jenkins.mycompany.org',
        #username : 'john',
        #password : 'doefkwoiekfdoekdw2302ek349039e'
    }
```
### Add a group from an URL (HTPP listing)
An easy way to add a template category is the HTTP listing. You just provide the category name and a URL. Then the category will see all Zip files under this URL as a template available for Pharo Launcher. 
Here is an example:
```json
	PhLTemplateSource {
		#type : #HttpListing,
		#name : 'Http listing example',
		#url : 'http://files.pharo.org/pharo-launcher/1.9.2/'
	}
```
If needed, you can specify a filter pattern to exclude some files to be considered as templates.
Here is an example:
```json
	PhLTemplateSource {
		#type : #HttpListing,
		#name : 'Pharo 7.0 (development version)',
		#url : 'https://files.pharo.org/image/70/',
		#filterPattern : 'href="(Pharo-?7.0.0-(alpha|rc\\d+).build.[^"]*.zip)"'
	}
```
filterPattern is given as parameter to `RxParser>>#parse:`. The filter pattern must have parenthesis because this is what we want to extract for each match. For more information on the regex, see [Pharo by example book, regex chapter](https://ci.inria.fr/pharo-contribution/job/UpdatedPharoByExample/lastSuccessfulBuild/artifact/book-result/Regex/Regex.html).
There is also an option to specify the format of the template name that will be used into Pharo Launcher. It is usefull when the url has many segments.
Here is an example:
```json
    PhLTemplateSource {
        #type : #HttpListing,
        #name : 'Pharo Remote Development (TelePharo)',
        #url : 'https://github.com/pharo-ide/TelePharo/releases',
        #filterPattern : 'href="([^"]*/Pharo[0-9][^"]*.zip)"',
        #templateNameFormat: '{6} ({5})'
    }
```
Numbers {X} between brackets will be replaced with the value of the segment at position X in the URL path segments (ex: '{6} ({5})' with the url segments '/pharo-ide/TelePharo/releases/download/v0.4.2/Pharo7.0-32bit-TelePharo.zip' will give 'Pharo7.0-32bit-TelePharo (v0.4.2)'). Note that the extension of the last segment is automatically dropped.

You can also specify a server protected by a login / password as following:
```json
    PhLTemplateSource {
        #type : #HttpListing,
        #name : 'My main images',
        #url : 'https://intranet.mycompany.org/files',
        #username : 'john',
        #password : 'Doe!'
    }
```
### Add a group with individual URL templates
It is also possible to create a group that will contain individual URL templates. The group name will be the template category name.

Each Template you declare in this group should be of type #URL. A template basically has a name and a URL to the template. You can also specify URLs protected by a password with the **#username** and **#password** keywords.
```json
    PhLTemplateSource {
        #type : #URLGroup,
        #name : 'My main images',
        #templates : [
            PhLTemplateSource {
                #type : #URL,
                #name : 'MyProject2',
                #url : 'https://www.mycompany.org/downloads/project2.zip'
            },
            PhLTemplateSource {
                #type : #URL,
                #name : 'MyProject1 from private',
                #url : 'https://intranet.mycompany.org/files/project1.zip',
                #username : 'john',
                #password : 'Doe!'
            }
        ]
    }
```
