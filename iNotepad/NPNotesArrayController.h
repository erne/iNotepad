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

@property (strong, nonatomic) NSString *formatForExport;
@property NSStringEncoding encodingForExport;

// notes handling
- (Note *)newEmptyNote:(BOOL)selectRow editNoteName:(BOOL)editName;

// filter handling
- (void)filterNotes:(NSString *)findString searchMode:(searchMode)searchMode keepSelection:(BOOL)keepSelection;

// export handling
- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

@end
