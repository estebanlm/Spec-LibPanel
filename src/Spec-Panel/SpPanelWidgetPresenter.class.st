"
I represent a single dockable panel widget: a piece of UI that lives inside a panel window (workbench) next to other widgets, instead of owning a window of its own. SpPanelWidgetPresenter exists so that ordinary Spec presenters can be composed into a dockable layout — it wraps the content presenter, remembers where it is docked, and keeps the state the workbench needs to manage it safely.

My responsibility is to host the content presenter and to mediate between it and the panel infrastructure. The content becomes the wrapped presenter and is asked to adapt to panel hosting through initializePanelWidget:; window-level operations (closing, maximizing, raising, busy and attention hints) are forwarded to the panel widget adapter and only have effect while the widget is visible.

Three pieces of observable state drive the interesting behaviour. panelPosition is an SpPanelPosition — an SpPanelArea (start, end, top, bottom or center) plus a row and column — describing where in the workbench the widget is docked. modified is the dirty flag shown by the workbench, and pinned marks a widget that must stay: a pinned panel ignores close requests. Because closing a modified widget must not silently discard work, the exchange is announced instead: a pending close raises a save announcement (see whenSaveDo:), which a save delegate can take over and mark successful for the close to proceed; discarding is announced separately (whenDiscardDo:).

Panel widgets are normally created by the workbench rather than by hand:

```smalltalk
| window |
window := SpPanelWindowPresenter newApplication: anApplication open.
window
	addPresenter: (SpLabelPresenter new
		label: 'Hello';
		yourself)
	at: SpPanelArea center.
```

Any presenter with an owner can also convert itself with SpAbstractPresenter>>asPanelWidget. Pulsar builds its browsers this way: PulsarBaseBrowser docks editor presenters as panel widgets, and PulsarEditor uses the save announcement to save a dirty editor when the user closes it. DockWorkspacePresenterTest shows further usage.
"
Class {
	#name : 'SpPanelWidgetPresenter',
	#superclass : 'SpWindowPresenter',
	#instVars : [
		'#modified => ObservableSlot',
		'#panelPosition => ObservableSlot',
		'#pinned => ObservableSlot'
	],
	#category : 'Spec-Panel-Presenter',
	#package : 'Spec-Panel',
	#tag : 'Presenter'
}

{ #category : 'specs' }
SpPanelWidgetPresenter class >> adapterName [

	^ #PanelWidgetAdapter
]

{ #category : 'visiting' }
SpPanelWidgetPresenter >> acceptVisitor: aVisitor [

	aVisitor visitPanelWindowPresenter: self
]

{ #category : 'api' }
SpPanelWidgetPresenter >> close [
	"Close current window."

	self withAdapterDo: [ :anAdapter | 
		anAdapter close ]
]

{ #category : 'private' }
SpPanelWidgetPresenter >> closeFromKeyboard [
	"a close signal has been triggered. I need to verify I am in a panel that is closable like that."

	"Just panels in the center can be closed with meta+w"
	self panelPosition area = SpPanelArea center ifFalse: [ ^ self ].
	
	self close
]

{ #category : 'api - focus' }
SpPanelWidgetPresenter >> defaultKeyboardFocus [

	^ self presenter
]

{ #category : 'api' }
SpPanelWidgetPresenter >> forceClose [
	"Force close current window (if is dirty, it closes it anyway)."

	self withAdapterDo: [ :anAdapter | 
		anAdapter forceClose ]
]

{ #category : 'initialization' }
SpPanelWidgetPresenter >> initialize [

	super initialize.
	pinned := false.
	modified := false.
	self registerActions
]

{ #category : 'initialization' }
SpPanelWidgetPresenter >> initializePrivateAnnouncements [

	self 
		property: #titleHolder 
		whenChangedDo: [ :aString | self withAdapterDo: [ :anAdapter | anAdapter title: aString ] ].
	"panel windows do not have layout"
	"self
		property: #layout 
		whenChangedDo: [ :newLayout | self replaceLayoutWith: newLayout ]"
]

{ #category : 'initialization' }
SpPanelWidgetPresenter >> initializeWindow [

	super initializeWindow.
	self presenter initializePanelWidget: self
]

{ #category : 'testing' }
SpPanelWidgetPresenter >> isDirty [

	^ self isModified
]

{ #category : 'testing' }
SpPanelWidgetPresenter >> isModified [

	^ modified
]

{ #category : 'testing' }
SpPanelWidgetPresenter >> isPanelWidget [

	^ true
]

{ #category : 'testing' }
SpPanelWidgetPresenter >> isPinned [

	^ pinned
]

{ #category : 'api' }
SpPanelWidgetPresenter >> markBusy [
	"this setting just has sense if it is visible"

	self withAdapterDo: [ :anAdapter | anAdapter markBusy ]
]

{ #category : 'api' }
SpPanelWidgetPresenter >> maximize [

	self withAdapterDo: [ :anAdapter | anAdapter maximize ]
]

{ #category : 'api' }
SpPanelWidgetPresenter >> modified: aBoolean [

	modified := aBoolean
]

{ #category : 'private' }
SpPanelWidgetPresenter >> nearWindow [

	^ self owner ifNotNil: [ :anOwner | anOwner nearWindow ]
]

{ #category : 'private' }
SpPanelWidgetPresenter >> nearWindowLike [

	^ self
]

{ #category : 'testing' }
SpPanelWidgetPresenter >> needsAttention [
	"this setting just has sense if it is visible"

	self withAdapterDo: [ :anAdapter | ^ anAdapter needsAttention ].
	
	^ false
]

{ #category : 'api' }
SpPanelWidgetPresenter >> needsAttention: aBoolean [
	"this setting just has sense if it is visible"

	self withAdapterDo: [ :anAdapter | anAdapter needsAttention: aBoolean ]
]

{ #category : 'accessing' }
SpPanelWidgetPresenter >> panelArea [
	
	^ self panelPosition area
]

{ #category : 'api' }
SpPanelWidgetPresenter >> panelPosition [

	^ panelPosition
]

{ #category : 'api' }
SpPanelWidgetPresenter >> panelPosition: aPanelPosition [

	panelPosition := aPanelPosition
]

{ #category : 'api' }
SpPanelWidgetPresenter >> pinned: aBoolean [

	pinned := aBoolean
]

{ #category : 'api' }
SpPanelWidgetPresenter >> raise [

	self withAdapterDo: [ :anAdapter | anAdapter raise ]
]

{ #category : 'api' }
SpPanelWidgetPresenter >> raiseAndTakeKeyboardFocus [

	self raise.
	self takeKeyboardFocus
]

{ #category : 'initialization' }
SpPanelWidgetPresenter >> registerActions [

	self ensureInternalActions
		addShortcutWith: [ :action | action
			shortcutKey: $w actionModifier;
			action: [ self closeFromKeyboard ] ]
]

{ #category : 'api' }
SpPanelWidgetPresenter >> unmarkBusy [
	"this setting just has sense if it is visible"

	self withAdapterDo: [ :anAdapter | anAdapter unmarkBusy ]
]

{ #category : 'api' }
SpPanelWidgetPresenter >> unmaximize [

	self withAdapterDo: [ :anAdapter | anAdapter unmaximize ]
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenDiscardDo: aBlock [ 

	self announcer 
		when: SpPanelWindowDiscard
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenFocusLostDo: aBlock [

	self announcer
		when: SpPanelWindowFocusLost
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenFocusReceivedDo: aBlock [

	self announcer
		when: SpPanelWindowFocusReceived 
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenModifiedChangedDo: aBlock [

	self property: #modified whenChangedDo: aBlock
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenPanelPositionChangedDo: aBlock [

	self property: #panelPosition whenChangedDo: aBlock
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenPinnedChangedDo: aBlock [

	self property: #pinned whenChangedDo: aBlock
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenPlacedDo: aBlock [

	self announcer
		when: SpPanelWidgetPlaced
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenPresentedDo: aBlock [

	self announcer 
		when: SpPanelWindowPresented 
		do: aBlock 
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenSaveDo: aBlock [
	"Announces when the window is dirty (modified) and user wants to close it by pressing the 
	 close button (or with <meta+w>. 
	 DockPanelWindowSave ann needs to be setted to success (using beSuccess) for the window to
	 close effectible"

	self announcer 
		when: SpPanelWindowSave
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenTransferredDo: aBlock [

	self announcer
		when: SpPanelWidgetTransferred
		do: aBlock
		for: aBlock receiver
]

{ #category : 'api - events' }
SpPanelWidgetPresenter >> whenWindowIconChangedDo: aBlock [

	self property: #windowIcon whenChangedDo: aBlock
]

{ #category : 'private' }
SpPanelWidgetPresenter >> window [
	"Answer window containing this composition (windows can be nested, so we 
	 need to answer the closest one)."
	
	^ self nearWindow
]

{ #category : 'private' }
SpPanelWidgetPresenter >> windowClosed [

	isClosed := true
]
