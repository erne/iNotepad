//
//  NPNoteWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteDataProvider.h"
#import "NPTextView.h"
#import "NPPasteboardNoteRow.h"

@class NPDocument;
@class NPNote;
@class NPBottomBarController;
@class NPTagsController;

/*!
 NSWindowController subclass to display the contents of a Note object.
 */
@interface NPNoteWindowController : NSWindowController <NSWindowDelegate, NSMenuDelegate, NSToolbarDelegate, NPNoteDataProvider, NPTextViewDelegate, NPPasteboardNoteDelegate, NSSharingServicePickerDelegate, NSDraggingSource>

/*!
 The designated initializer, takes a Note object as argument.
 */
- (id)initWithNote:(NPNote *)note;

/*!
 Returns our custom document controller.
 */
- (NPDocument *)document;

/*!
 Returns our document managed object context.
 */
- (NSManagedObjectContext *)managedObjectContext;

/*!
 The hook to the Note text view.
 */
@property (nonatomic, nonatomic, unsafe_unretained) IBOutlet NPTextView *noteTextView;

/*!
 @var bottomBarController
 
 An NSViewController subclass that handles the bottom tags bar.
 */
@property (strong) IBOutlet NPBottomBarController *bottomBarController;

/*!
 @var tagsController
 
 An object controller that handles the note's tags.
 */
@property (strong) IBOutlet NPTagsController *tagsController;

///*!
// @var categoriesTokenField
// 
// An NSTokenField that handles the category tags.
// */
//@property (weak) IBOutlet NSTokenField *categoriesTokenField;

/*!
 The Note object the window refers to.
 */
@property (strong, nonatomic) NPNote *noteItem;

/*!
 Dirty flag, required also by NoteDataProvider protocol.
 */ 
@property (nonatomic) BOOL noteDirty;

@property BOOL skipTextStorageUpdate;

// Actions
/*!
 Action method to delete the Note object the window refers to.
 */
- (IBAction)deleteSelectedNotes:(id)sender;

/*!
 Action method to select the Note object the window refers to in the main window notes list.
 */
- (IBAction)showNoteInMainWindow:(id)sender;

/*!
 Action method to export as text file the Note object the window refers to.
 */
- (IBAction)exportSelectedNotes:(id)sender;

/*!
 Action method to apply the default text style to the selected text.
 */
- (IBAction)setDefaultStyle:(id)sender;

/*!
 Show or hide the ruler in the note text view.
 */
- (IBAction)toggleRuler:(id)sender;

/*!
 Presents the sharing service picker as a menu below the sender which is assumed to be a control.
 */
- (IBAction)showSharingServicePicker:(id)sender;

/*!
 Shares the string selected in the note text view using the service assumed to be the represented object of the sender.
 */
- (IBAction)shareFromService:(id)sender;

/*!
 Presents the editing window for the image currently selected in the Note text view.
 */
- (IBAction)editImage:(id)sender;

/*!
 Show or hide the bottom bar holding the tags info.
 */
- (IBAction)toggleTagsBar:(id)sender;

//- (IBAction)removeTag:(id)sender;

/*!
 Decrease the zoom factor by 0.25.
 */
- (IBAction)decreaseZoom:(id)sender;

/*!
 Increase the zoom factor by 0.25.
 */
- (IBAction)increaseZoom:(id)sender;

/*!
 Reset the zoom factor to 1.0.
 */
- (IBAction)resetZoom:(id)sender;

- (IBAction)setZoom:(id)sender;

- (void)zoomToFactor:(CGFloat)factor;

@end
