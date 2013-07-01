//
//  NPCategoriesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPTableManagedObjectsArrayController.h"
#import "Category+Additions.h"

@interface NPCategoriesArrayController : NPTableManagedObjectsArrayController

extern NSString * const kAllNotesCategoryIdentifier;

@property (strong, nonatomic) Category *allNotesCategory;

- (BOOL)categorySelected;
- (NSString *)selectedcategoryNames;
- (void)updateAllNotesCategory;

@end
