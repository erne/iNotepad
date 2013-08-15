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
@class Note;

@interface NPNotesArrayController : NPTableManagedObjectsArrayController

@property (weak) IBOutlet NPCategoriesArrayController *categoriesController;
@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;
@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;
@property (unsafe_unretained) IBOutlet NSPageController *pageController;

//@property (strong, nonatomic) NSString *formatForExport;
//@property NSStringEncoding encodingForExport;

@property (strong, nonatomic) Note *emptyNote;
//@property (strong, nonatomic) Note *lastAddedNote;

// notes handling
- (void)newNoteEditingName:(BOOL)editName;

// categories handling
- (NSArray *)selectedCategories;

// filter handling
@property (strong, nonatomic) NSMutableArray *notesToIncludeInFilter;
- (void)filterNotes:(NSString *)findString searchMode:(searchMode)searchMode keepSelection:(BOOL)keepSelection;

// export handling
//- (void)exportNotes:(NSArray *)notesToExport
//              toURL:(NSURL *)noteURL
// exportedFilesNames:(NSMutableArray *)exportedFilesNames;
//- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

@end
