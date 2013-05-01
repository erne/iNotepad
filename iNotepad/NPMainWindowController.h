//
//  NPMainWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class NPDocument;
@class NPTableView;
@class NPPageController;
@class NPFadingText;

@interface NPMainWindowController : NSWindowController <NSToolbarDelegate, NSSplitViewDelegate, NSTableViewDelegate, NSLayoutManagerDelegate, NSPageControllerDelegate>

@property (strong) IBOutlet NSArrayController *categoriesController;
@property (strong) IBOutlet NSArrayController *notesController;
@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;
@property (strong) IBOutlet NPPageController *pageController;

@property (weak) IBOutlet NSSplitView *splitView;
@property (weak) IBOutlet NSSplitView *listsSplitView;
@property (weak) IBOutlet NPTableView *categoriesTable;
@property (weak) IBOutlet NPTableView *notesTable;
@property (unsafe_unretained) IBOutlet NSTextView *noteText;
@property (weak) IBOutlet NPFadingText *messageView;

// Sidebar properties
@property (readwrite) BOOL showNoCategory;
@property (readwrite) BOOL showLastImport;
@property (readwrite) BOOL showNoteCreatedColumn;
@property (readwrite) BOOL showNoteModifiedColumn;

// Search properties
@property (readwrite) NSInteger searchMode;
@property (readwrite) NSInteger searchStyle;
@property (strong, nonatomic) NSString *searchString;
@property (readwrite) NSInteger searchScope;
@property (readwrite) NSRange rangeToSelect;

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

@end
