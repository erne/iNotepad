//
//  NPNotesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPTableManagedObjectsArrayController.h"

@class NPCategoriesArrayController;
@class NPNote;

@interface NPNotesArrayController : NPTableManagedObjectsArrayController <NSMenuDelegate>

@property (weak) IBOutlet NPCategoriesArrayController *categoriesController;
@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;
@property (unsafe_unretained) IBOutlet NSPageController *pageController;

//@property (strong, nonatomic) NSString *formatForExport;
//@property NSStringEncoding encodingForExport;
- (void)toggleNoteCreatedColumn;
- (BOOL)noteCreatedColumnVisible;
- (void)setNoteCreatedColumnVisible:(BOOL)value;
- (void)toggleNoteModifiedColumn;
- (BOOL)noteModifiedColumnVisible;
- (void)setNoteModifiedColumnVisible:(BOOL)value;
- (void)setSortColumn:(NSString *)columnIdentifier toKey:(NSString *)key;

@property (strong, nonatomic) NPNote *emptyNote;
//@property (strong, nonatomic) Note *lastAddedNote;

// notes handling
- (void)newNoteEditingName:(BOOL)editName;

// categories handling
- (NSArray *)selectedCategories;

// filter handling
@property (strong, nonatomic) NSMutableArray *notesToIncludeInFilter;
- (BOOL)filterNotes:(NSString *)findString
         searchMode:(searchMode)searchMode
      keepSelection:(BOOL)keepSelection
              error:(NSError * __autoreleasing *)error;

//- (void)refresh;

// export handling
//- (void)exportNotes:(NSArray *)notesToExport
//              toURL:(NSURL *)noteURL
// exportedFilesNames:(NSMutableArray *)exportedFilesNames;
//- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

// actions
- (IBAction)UnlinkSelectedNotes:(id)sender;
- (IBAction)unlinkClickedNote:(id)sender;
- (IBAction)unlinkAllNotes:(id)sender;

@end
