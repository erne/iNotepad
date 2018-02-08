//
//  NPTagsController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPAddCategoryPopoverViewController.h"

#define kCategories @"categories"
#define kCategoryName @"categoryName"
#define kTokenField @"tokenField"

@class NPCategoriesArrayController;
@class NPNotesArrayController;
@class NPNote;

/*!
 A controller for the tag representation of Category objects in a mutable dictionary.
 */
@interface NPTagsController : NSObjectController <NSTokenFieldDelegate, NPAddCategoryPopoverViewControllerDelegate>

/*!
 A delegate that MUST respond to NSEditorRegistration protocol (weird that I cannot require this conformance in code)
 */
@property (weak) IBOutlet id delegate;

/*!
 Hook to the Categories array controller, we need it to keep track of selected categories and handle autocompletion for tags adding.
 */
@property (strong) IBOutlet NPCategoriesArrayController *categoriesController;

/*!
 Hook to the Notes array controller, used to use the controller in a multiple notes mode.
 */
@property (strong) IBOutlet NPNotesArrayController *notesController;

/*!
 The Note object whose assigned categories we want to represent.
 */
@property (strong, nonatomic) NPNote *noteItem;

/*!
 Convenience set up method, used to set up the controller in a single note window mode.
 @param note
 The Note object whose assigned categories we want to represent.
 @param categoryController
 The Categories array controller we refer to.
 */
- (void)setUpWithNoteItem:(NPNote *)note categoryController:(NPCategoriesArrayController *)categoryController;

/*!
 Rebuilds the contents dictionary, called when some relevant change event has been detected.
 */
- (void)refreshContents;

/*!
 The action performed when the Token field is exited.
 */
- (IBAction)tagsAction:(id)sender;

/*!
 Removes a tag from the contents dictionary. The tag is stored in the sender's represented object as a dictionary entry.
 */
- (IBAction)removeTag:(id)sender;

@end
