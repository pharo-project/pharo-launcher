"
A ""fake"" repository only usefull for the tests
"
Class {
	#name : 'PhLImagesMockRepo',
	#superclass : 'Object',
	#instVars : [
		'extractedImageLaunchAction',
		'images',
		'baseDirectory'
	],
	#category : 'PharoLauncher-CLI-Tests-Mocks',
	#package : 'PharoLauncher-CLI-Tests',
	#tag : 'Mocks'
}

{ #category : 'adding' }
PhLImagesMockRepo >> addImageNamed: anImageName [ 
	| image |
	image := PhLImageMock name: anImageName.
	self images add: image.
	^ image
]

{ #category : 'adding' }
PhLImagesMockRepo >> addTenRandomImages [

	10 timesRepeat: [ self images add: PhLImageMock atRandom ]
]

{ #category : 'accessing' }
PhLImagesMockRepo >> copyImage: anImageToCopy to: anImageCopy [
  (self images anySatisfy: [:image | image name =anImageCopy ]) ifTrue:[PhLNameNotAvailableError signalName: 'Name already used' ].
  self addImageNamed: anImageCopy
]

{ #category : 'accessing' }
PhLImagesMockRepo >> deleteImage: anImageName [
	self images remove: anImageName 
]

{ #category : 'test methods' }
PhLImagesMockRepo >> extractTemplate: aPhLRemoteTemplate to: anImageName [
	| testImage |
	testImage := PhLImageMock name: anImageName.
	testImage launchAction: extractedImageLaunchAction.
	images add: testImage.
	^ testImage
]

{ #category : 'accessing' }
PhLImagesMockRepo >> extractedImageLaunchAction: aBlock [
	"To simulate exceptions signaled when launching an image just created"

	extractedImageLaunchAction := aBlock
]

{ #category : 'accessing' }
PhLImagesMockRepo >> imageNamed: lowercaseImageName [
	^ self images
		detect: [ :image | image name asLowercase = lowercaseImageName ]
]

{ #category : 'accessing' }
PhLImagesMockRepo >> images [
   ^ images


]

{ #category : 'accessing' }
PhLImagesMockRepo >> images: aListOfImageMock [
	images := aListOfImageMock
]

{ #category : 'accessing' }
PhLImagesMockRepo >> imagesName [
	^ (self images collect: [ :each | each name ]) asSet
]

{ #category : 'accessing' }
PhLImagesMockRepo >> initialize [
	super initialize.
	images := OrderedCollection new
]

{ #category : 'accessing' }
PhLImagesMockRepo >> baseDirectory [

	^ baseDirectory ifNil: [ baseDirectory := (FileSystem memory root / 'images') ensureCreateDirectory ]
]

{ #category : 'accessing' }
PhLImagesMockRepo >> deleteImages: someImages [

	someImages do: [ :image | self deleteImage: image ]
]
