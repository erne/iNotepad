//
//  NPMainWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class NPDocument;
@class NPManagedObjectsArrayController;
@class NPCategoriesArrayController;
@class NPNotesArrayController;
@class Note;
//@class NPTableView;
@class NPPageController;
@class NPFadingText;

@interface NPMainWindowController : NSWindowController <NSToolbarDelegate, NSSplitViewDelegate, NSTableViewDelegate, NSLayoutManagerDelegate, NSPageControllerDelegate, NSTextFieldDelegate>


// IB objects
@property (strong) IBOutlet NPCategoriesArrayController *categoriesController;
@property (strong) IBOutlet NPNotesArrayController *notesController;
//@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
//@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;
@property (strong) IBOutlet NPPageController *pageController;

// Window items
@property (weak) IBOutlet NSSplitView *splitView;
@property (weak) IBOutlet NSSplitView *listsSplitView;
//@property (weak) IBOutlet NPTableView *categoriesTable;
//@property (weak) IBOutlet NPTableView *notesTable;
@property (unsafe_unretained) IBOutlet NSTextView *noteText;
@property (weak) IBOutlet NPFadingText *messageView;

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
- (NSManagedObject *)selectedNote;
- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection;

// Actions
- (IBAction)toggleLists:(id)sender;
- (IBAction)searchNotes:(id)sender;
- (IBAction)changeSearchMode:(id)sender;
- (IBAction)addCategory:(id)sender;
- (IBAction)addNote:(id)sender;

@end
