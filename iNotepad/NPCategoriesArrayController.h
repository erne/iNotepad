//
//  NPCategoriesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPTableManagedObjectsArrayController.h"
#import "NPCategory+Additions.h"
//#import "NPAllNotesCategoryProxy.h"

//@class NPAllNotesCategoryProxy;
@class NPFetchedNotesCategory;
@class NPNotesArrayController;

@interface NPCategoriesArrayController : NPTableManagedObjectsArrayController

//enum searchScope {
//    searchScopeCurrent = 0,
//    searchScopeAll = 1
//};

@property (weak) IBOutlet NPNotesArrayController *notesArrayController;
//@property (strong, nonatomic) NPAllNotesCategoryProxy *allNotesCategory;
@property (strong, nonatomic) NPFetchedNotesCategory *allNotesCategory;
@property (strong, nonatomic) NPFetchedNotesCategory *recentNotesCategory;
@property (strong, nonatomic) NPFetchedNotesCategory *noCategory;
@property (readwrite, nonatomic) BOOL showRecentNotesCategory;
@property (readwrite, nonatomic) BOOL showNoCategory;
@property (strong, nonatomic) NSArray *notesToCheckIfContained;
//@property (strong, nonatomic) NSArray *searchScopeCategories;
@property (readwrite) enum searchScope searchScope;

//- (void)newCategoryWithDictionaryData:(NSDictionary *)inCategoryDictionary;
- (void)newCategoryEditingName:(BOOL)editName;
- (BOOL)categorySelected;
- (BOOL)userCategorySelected;
- (BOOL)userCategoryClicked;
- (BOOL)plainCategorySelected;
- (BOOL)plainCategoryClicked;
- (NSString *)categoryNames:(NSArray *)categories;
- (NSString *)selectedCategoryNames;
- (NSArray *)selectedUserCategories;
- (NSArray *)selectedPlainCategories;

@end
