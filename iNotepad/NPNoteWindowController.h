//
//  NPNoteWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteDataProvider.h"
#import "NPTextView.h"

@class NPDocument;
@class NPNote;
@class NPBottomBarController;

/*!
 NSWindowController subclass to display the contents of a Note object.
 */
@interface NPNoteWindowController : NSWindowController <NSWindowDelegate, NSMenuDelegate, NPNoteDataProvider, NPTextViewDelegate>

/*!
 The designated initializer, takes a Note object as argument.
 */
- (id)initWithNote:(NPNote *)note;

/*!
 Returns our custom document controller.
 */
- (NPDocument *)document;

/*!
 The hook to the Note text view.
 */
@property (unsafe_unretained) IBOutlet NPTextView *noteTextView;

/*!
 @var bottomBarController
 
 An NSViewController subclass that handles the bottom tags bar.
 */
@property (strong) IBOutlet NPBottomBarController *bottomBarController;

/*!
 @var categoriesTokenField
 
 An NSTokenField that handles the category tags.
 */
@property (weak) IBOutlet NSTokenField *categoriesTokenField;

/*!
 The Note object the window refers to.
 */
@property (strong, nonatomic) NPNote *noteItem;

/*!
 Dirty flag, required also by NoteDataProvider protocol.
 */
@property BOOL noteDirty;

// Actions
/*!
 Action method to delete the Note object the window refers to.
 */
- (IBAction)deleteCurrentNote:(id)sender;

/*!
 Action method to select the Note object the window refers to in the main window notes list.
 */
- (IBAction)showNoteInMainWindow:(id)sender;

/*!
 Action method to export as text file the Note object the window refers to.
 */
- (IBAction)exportCurrentNote:(id)sender;

/*!
 Action method to apply the default text style to the selected text.
 */
- (IBAction)setDefaultStyle:(id)sender;

- (IBAction)toggleRuler:(id)sender;

- (IBAction)showSharingServicePicker:(id)sender;

- (IBAction)toggleTagsBar:(id)sender;

- (IBAction)removeTag:(id)sender;

@end
