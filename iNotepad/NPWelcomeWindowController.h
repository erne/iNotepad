//
//  NPWelcomeWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

@class NPGradientView;

/*!
 NSWindowController Subclass to handle an accessory panel for the save dialog.
 */
@interface NPWelcomeWindowController : NSWindowController <NSWindowDelegate, NSTableViewDelegate>

/*!
 Public method to trigger the update of the recent files list.
 */
- (void)updateRecentsList;

/*!
 Public method to open the notepad files represented in the passed array of noteDictionary objects.
 */
- (void)openNoteFiles:(NSArray *)noteDictionaries;

/*!
 Public method to show in Finder the notepad file passed in the noteDictionary object.
 */
- (void)showRecentNote:(NSDictionary *)recentDictionary;

/*!
 Public method to remove the notepad file passed in the noteDictionary object from the recents list.
 */
- (void)removeRecentNote:(NSDictionary *)recentDictionary;

/*!
 Action method to show in Finder the notepad file represented in the clicked row.
 */
- (IBAction)showRecent:(id)sender;

/*!
 Action method to remove the notepad file represented in the clicked row.
 */
- (IBAction)removeRecent:(id)sender;

/*!
 Action method to open the notepad files represented in the selected rows.
 */
- (IBAction)openSelection:(id)sender;

/*!
 A delegate object conforming to the NPWindowControllerDelegate protocol.
 */
@property (weak) id<NPWindowControllerDelegate> delegate;

/*!
 Hook to the array controller managing the recent opened files list.
 */
@property (strong) IBOutlet NSArrayController *recentsArrayController;

/*!
 Hook to the gradient view to decorate the window background.
 */
@property (weak) IBOutlet NPGradientView *gradientView;

/*!
 Hook to the table view displaying the recent opened files list.
 */
@property (weak) IBOutlet NSTableView *RecentsTableView;

/*!
 Hook to the button used to create a new notepad file.
 */
@property (weak) IBOutlet NSButton *fileNewButton;

/*!
 Hook to the button used to open the help viewer.
 */
@property (weak) IBOutlet NSButton *helpButton;

@end
