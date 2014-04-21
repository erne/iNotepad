//
//  NPPreferencesWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

/*!
 NSWindowController subclass to handle a preferences window.
 */
@interface NPPreferencesWindowController : NSWindowController

/*!
 An object conforming to the NPWindowControllerDelegate protocol.
 */
@property (weak) id<NPWindowControllerDelegate> delegate;

/*!
 Hook to the box containing the current pane with controls.
 */
@property (weak) IBOutlet NSBox *contentBox;

/*!
 Hook to the view containing the General Prefs pane controls.
 */
@property (strong) IBOutlet NSView *generalPane;

/*!
 Hook to the view displaying the font to be used as default on any new note.
 */
@property (weak) IBOutlet NSTextField *defaultFontText;

/*!
 Hook to the color well used to set default font color.
 */
@property (weak) IBOutlet NSColorWell *defaultFontColorWell;

/*!
 Hook to the popup used to set ruler units.
 */
@property (weak) IBOutlet NSPopUpButton *unitsPopup;

/*!
 Hook to the popup used to set the preferred file format for export.
 */
@property (weak) IBOutlet NSPopUpButton *formatsPopup;

/*!
 Action method to handle the selection of a different preferences panel.
 */
- (IBAction)panelSelected:(id)sender;

/*!
 Action method to handle the toggling of the font panel.
 */
- (IBAction)fontsPanelAction:(id)sender;

/*!
 Action method to handle changes in the default font color well.
 */
- (IBAction)fontColorAction:(id)sender;

/*!
 Action method to handle changes in the ruler units popup.
 */
- (IBAction)unitsPopupAction:(id)sender;
@end
