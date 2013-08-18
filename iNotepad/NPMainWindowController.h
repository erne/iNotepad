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

@class NPDocument;
@class NPManagedObjectsArrayController;
@class NPCategoriesArrayController;
@class NPNotesArrayController;
@class NPSearchScopeBarController;
@class NPBottomBarController;
@class Note;
@class NPFadingText;
@class NPFlashingView;

@interface NPMainWindowController : NSWindowController <NPMainWindowDelegate, NPTextViewDelegate, NSToolbarDelegate, NSSplitViewDelegate, NPTableManagedObjectsArrayControllerDelegate, NSLayoutManagerDelegate, NPPageControllerDelegate, NSTextFieldDelegate, NPNoteDataProvider>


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
@property (unsafe_unretained) IBOutlet NSTextView *noteText;
@property (weak) IBOutlet NPFadingText *messageView;
@property (weak) IBOutlet NPFlashingView *turnaroundView;

// Toolbar items
@property (weak) IBOutlet NSSearchField *searchField;

// Sidebar properties
@property (readwrite) BOOL showNoCategory;
@property (readwrite) BOOL showLastImport;
@property (readwrite) BOOL showNoteCreatedColumn;
@property (readwrite) BOOL showNoteModifiedColumn;

// Text style properties
@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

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

// document events handling
- (void)documentClosing;

// data handling
- (NSManagedObjectContext *)managedObjectContext;
- (NPDocument *)document;

// Categories handling
- (NSArray *)selectedCategoryIDs;
- (BOOL)selectCategories:(NSArray *)categories scrollingToSelection:(BOOL)scrollToSelection;

// Notes handling
- (NSArray *)selectedNoteIDs;
- (Note *)selectedNote;
- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection;

// Windows handling
- (void)openNoteWindowsForNotes:(NSArray *)notes;

// Actions
- (IBAction)toggleLists:(id)sender;
- (IBAction)searchNotes:(id)sender;
- (IBAction)continueSearch:(id)sender;
//- (IBAction)setSearchScope:(id)sender;
- (IBAction)changeSearchMode:(id)sender;
- (IBAction)addCategory:(id)sender;
- (IBAction)addNote:(id)sender;

@end
