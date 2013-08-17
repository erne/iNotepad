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
#import "NPAllNotesCategoryProxy.h"

@class NPAllNotesCategoryProxy;

@interface NPCategoriesArrayController : NPTableManagedObjectsArrayController

//extern NSString * const kAllNotesCategoryIdentifier;

@property (strong, nonatomic) NPAllNotesCategoryProxy *allNotesCategory;
@property (strong, nonatomic) NSArray *notesToCheckIfContained;
@property (readwrite) NSInteger searchScope;

//- (void)newCategoryWithDictionaryData:(NSDictionary *)inCategoryDictionary;
- (void)newCategoryEditingName:(BOOL)editName;
- (BOOL)categorySelected;
- (NSString *)selectedcategoryNames;

@end
