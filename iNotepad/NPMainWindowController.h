//
//  NPMainWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPTextView.h"
#import "NPPageController.h"
#import "NPMainWindow.h"
#import "NPTableManagedObjectsArrayController.h"
#import "NPNoteDataProvider.h"
//#import "NPImageViewController.h"

@class NPDocument;
@class NPManagedObjectsArrayController;
@class NPCategoriesArrayController;
@class NPNotesArrayController;
@class NPSearchScopeBarController;
@class NPBottomBarController;
@class NPNote;
@class NPFadingText;
@class NPFlashingView;
//@class NPImagePanelController;

@interface NPMainWindowController : NSWindowController <NSMenuDelegate, NPMainWindowDelegate, NPTextViewDelegate, NSToolbarDelegate, NSSplitViewDelegate, NPTableManagedObjectsArrayControllerDelegate, NSLayoutManagerDelegate, NPPageControllerDelegate, NSTextFieldDelegate, NPNoteDataProvider>


// IB objects
@property (strong) IBOutlet NPCategoriesArrayController *categoriesController;
@property (strong) IBOutlet NPNotesArrayController *notesController;
//@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
//@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;
@property (strong) IBOutlet NPPageController *pageController;
@property (strong) IBOutlet NPSearchScopeBarController *searchScopeBarController;
@property (strong) IBOutlet NPBottomBarController *bottomBarController;

// Window items
@property (weak) IBOutlet NSSplitView *splitView;
@property (weak) IBOutlet NSSplitView *listsSplitView;
@property (weak) IBOutlet NSLayoutConstraint *listsSplitViewConstraint;
//@property (weak) IBOutlet NPTableView *categoriesTable;
//@property (weak) IBOutlet NPTableView *notesTable;
@property (unsafe_unretained) IBOutlet NPTextView *noteText;
@property (weak) IBOutlet NPFadingText *messageView;
@property (weak) IBOutlet NPFlashingView *turnaroundView;

// Toolbar items
@property (weak) IBOutlet NSSearchField *searchField;
@property (weak) IBOutlet NSToolbarItem *textSizeTool;

// Sidebar properties
@property (readwrite, nonatomic) BOOL showRecentNotesCategory;
@property (readwrite, nonatomic) BOOL showNoCategory;
@property (readwrite, nonatomic) BOOL showNoteCreatedColumn;
@property (readwrite, nonatomic) BOOL showNoteModifiedColumn;

// Text style properties
//@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

//// Search properties
//enum searchStyle {
//	// options used by scope bar (wrap around option actually always active, removed from scope bar user selectable options)
//	searchStyleFoundNotes = 1,  // limit search only to currently selected notes
//	searchStyleWrapAround = 2   // wrap around found notes when navigating results
//};
//
//enum searchMode {
//	// options used by search field
//	searchModeEasy = 1,  // easy search
//	searchModeRegex = 2   // regex search
//};

@property (readwrite, nonatomic) NSInteger searchMode;
@property (readwrite, nonatomic) NSInteger searchStyle;
@property (strong, nonatomic) NSString *searchString;
@property (readwrite, nonatomic) NSInteger searchScope;
@property (readwrite, nonatomic) NSRange rangeToSelect;

// panels
//@property (strong, nonatomic) NPImagePanelController *imagePanelController;

// toolbar handling
- (void)setLock:(BOOL)value;

// document events handling
- (void)documentClosing;

// data handling
- (NSManagedObjectContext *)managedObjectContext;
- (NSManagedObjectContext *)prefsContext;
- (NPDocument *)document;

// Categories handling
- (NSArray *)selectedCategories;
- (NSArray *)selectedCategoryIDs;
- (BOOL)selectCategories:(NSArray *)categories scrollingToSelection:(BOOL)scrollToSelection;

// Notes handling
- (BOOL)isNoteClicked;
- (BOOL)isNoteClickedAndCategorySelected;
- (BOOL)hasAvailableNotes;
- (BOOL)hasAvailableNotesAndCategorySelected;
- (BOOL)isNoteSelected;
- (NSArray *)selectedNotes;
- (NSArray *)selectedNoteIDs;
- (NPNote *)selectedNote;
- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection;

// Windows handling
- (void)openNoteWindowsForNotes:(NSArray *)notes;

// Actions
- (IBAction)addCategory:(id)sender;
- (IBAction)deleteSelectedCategories:(id)sender;
- (IBAction)deleteClickedCategory:(id)sender;
- (IBAction)renameCategory:(id)sender;
- (IBAction)addNote:(id)sender;
- (IBAction)duplicateSelectedNotes:(id)sender;
- (IBAction)duplicateClickedNote:(id)sender;
- (IBAction)renameNote:(id)sender;
- (IBAction)openSelectedNotesInSeparateWindow:(id)sender;
- (IBAction)openClickedNoteInSeparateWindow:(id)sender;

- (IBAction)searchNotes:(id)sender;
- (IBAction)continueSearch:(id)sender;
- (IBAction)changeSearchMode:(id)sender;
- (IBAction)navigate:(id)sender;

- (IBAction)setDefaultStyle:(id)sender;
- (IBAction)resizeText:(id)sender;

- (IBAction)deleteSelectedNotes:(id)sender;
- (IBAction)deleteClickedNote:(id)sender;
- (IBAction)deleteFoundNotes:(id)sender;
- (IBAction)unlinkSelectedNotes:(id)sender;
- (IBAction)unlinkClickedNote:(id)sender;
- (IBAction)unlinkFoundNotes:(id)sender;
- (IBAction)exportSelectedNotes:(id)sender;
- (IBAction)exportClickedNote:(id)sender;
- (IBAction)exportFoundNotes:(id)sender;
- (IBAction)toggleLists:(id)sender;
- (IBAction)setNotesSortDescriptors:(id)sender;
// Sidebar actions
- (IBAction)toggleShowRecentNotesCategory:(id)sender;
- (IBAction)toggleShowNoCategory:(id)sender;
- (IBAction)toggleShowNoteCreatedColumn:(id)sender;
- (IBAction)toggleShowNoteModifiedColumn:(id)sender;


@end
