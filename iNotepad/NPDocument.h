//
//  NPDocument.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWrappedPersistentDocument.h"

@class NPTableView;

//@interface NPDocument : BSManagedDocument <NSTableViewDelegate, NSTextFieldDelegate>
@interface NPDocument : NPWrappedPersistentDocument <NSTextFieldDelegate>

//@property (strong) IBOutlet NSArrayController *categoriesController;
//@property (strong) IBOutlet NSArrayController *notesController;
//@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
//@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;

//@property (weak) IBOutlet NSSplitView *splitView;
//@property (weak) IBOutlet NSTableView *categoriesTable;
//@property (weak) IBOutlet NPTableView *notesTable;
//@property (unsafe_unretained) IBOutlet NSTextView *noteText;

//@property BOOL appTerminating;

// Data handling
- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray;
- (void)cleanNotesDatabase;
- (void)deleteNotes:(NSArray *)notesToDelete;

// Windows handling
- (NSWindow *)mainWindow;
- (NSWindow *)keyWindow;

@end
