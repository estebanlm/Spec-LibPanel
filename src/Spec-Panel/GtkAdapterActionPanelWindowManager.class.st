Class {
	#name : 'GtkAdapterActionPanelWindowManager',
	#superclass : 'GtkAdapterActionManager',
	#category : 'Spec-Panel-Adapter',
	#package : 'Spec-Panel',
	#tag : 'Adapter'
}

{ #category : 'private - actions' }
GtkAdapterActionPanelWindowManager >> installContextMenuOn: panelWindow [

	"install context menu"
	super installContextMenuOn: panelWindow.
	"install also a hamburger menu"
	self installHamburgerMenuOn: panelWindow
]

{ #category : 'private - actions' }
GtkAdapterActionPanelWindowManager >> installHamburgerMenuOn: panelWindow [
	| menu |
	
	(menu := GtkMenuButton new)
		iconName: 'open-menu-symbolic';
		menuModel: self buildMenuModel;
		createPopupFunc: [
            self updateActions.
            self buildMenuModel ifNotNil: [ :aModel | menu menuModel: aModel ] ].
	
	panelWindow titlebar packEnd: menu
]
