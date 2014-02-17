//
//  NPCategoriesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArrayController.h"
#import "NPCategoriesArraySortDescriptor.h"
//#import "NPCategoryProxy.h"
//#import "NPAllNotesCategoryProxy.h"
#import "NPCategoriesTableRowView.h"
#import "NPFetchedNotesCategory.h"
#import "NPNotesArrayController.h"
#import "NPDocumentPreference.h"
#import "NPNote+Additions.h"
#import "NPControllerObjectProxy.h"

//#import "NPCategoryObserver.h"

@interface NPCategoriesArrayController ()

//pragma mark events handling
- (void)notesToCheckChanged;
//- (void)selectionChanged;
//- (void)notesChanged;
- (void)searchScopeChanged;
- (void)filterChanged;
- (void)triggerSelectionObserving;

// categories handling
- (BOOL)isPlainCategory:(NPCategory *)category;
- (BOOL)isPlainCategoryAtIndex:(NSInteger)index;
- (BOOL)isUserCategory:(NPCategory *)category;
- (BOOL)isUserCategoryAtIndex:(NSInteger)index;
- (BOOL)isDefaultCategory:(NPCategory *)category;
- (BOOL)isDefaultCategoryAtIndex:(NSInteger)index;
- (NSArray *)plainCategoriesInCategories:(NSArray *)categories;
- (NSArray *)userCategoriesInCategories:(NSArray *)categories;
- (NSArray *)calculatedCategoriesInCategories:(NSArray *)categories;
- (NSArray *)defaultCategoriesInCategories:(NSArray *)categories;
- (NPCategory *)newCategory;
- (void)attemptCategoriesDeletion:(NSArray *)categories;

// data handling
- (void)addCategories:(NSArray *)categories;
- (void)removeCategories:(NSArray *)categories deletingLinkedNotes:(BOOL)deleteLinkedNotes;
- (void)complainForAttemptingDefaultCategoriesDeletion:(NSArray *)categories;

// import handling
- (void)importNotes:(NSArray *)notes intoCategories:(NSArray *)categories;
- (void)importNotesAtURLs:(NSArray *)URLs intoCategories:(NSArray *)categories;
- (void)importCategoriesAtURLS:(NSArray *)URLs;
- (NPNote *)noteWithNote:(NPNote *)note forCategories:(NSArray *)categories;

// export handling
- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
           exportedFoldersNames:(NSMutableArray *)exportedFoldersNames;
- (NSString *)exportNotesInCategory:(NPCategory *)category
                              toURL:(NSURL *)categoryURL;
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// drop handling
- (BOOL)onlyFoldersInFilePaths:(NSArray *)filePaths;

// notes change observing
- (void)contextChanged:(NSNotification *)notification;
//@property NSArray *observedCategories;

@property (strong, nonatomic) NSSet *allNotesCategorySet;

@end

//static void* const KVO_CONTEXT_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_SELECTION_CHANGED";
//static void* const KVO_CONTEXT_NOTES_CHANGED = (void *)@"KVO_CONTEXT_NOTES_CHANGED";
static void* const KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED = (void *)@"KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED";
static void* const KVO_CONTEXT_SEARCH_SCOPE_CHANGED = (void *)@"KVO_CONTEXT_SEARCH_SCOPE_CHANGED";
static void* const KVO_CONTEXT_FILTER_CHANGED = (void *)@"KVO_CONTEXT_FILTER_CHANGED";

@implementation NPCategoriesArrayController

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {
//        // observe selection
//        [self addObserver:self
//               forKeyPath:@"selection"
//                  options:0
//                  context:KVO_CONTEXT_SELECTION_CHANGED];

        // observe notes to check
        [self addObserver:self
               forKeyPath:@"notesToCheckIfContained"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED];
        
        // observe search scope changes
        [self addObserver:self
               forKeyPath:@"searchScope"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_SEARCH_SCOPE_CHANGED];
        
        // observe filter changes
        [self addObserver:self
               forKeyPath:@"showRecentNotesCategory"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_FILTER_CHANGED];
        [self addObserver:self
               forKeyPath:@"showNoCategory"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_FILTER_CHANGED];
        
        // observe context
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(contextChanged:)
                                                     name:NSManagedObjectContextObjectsDidChangeNotification
                                                   object:self.managedObjectContext];

   }
    
    return self;
    
}

- (void)dealloc
{
    
//    [self.observedCategories removeObserver:self
//                       fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                 forKeyPath:@"notes"
//                                    context:KVO_CONTEXT_NOTES_CHANGED];
//    
//    [self removeObserver:self
//              forKeyPath:@"selection"];
    
    [self removeObserver:self
              forKeyPath:@"notesToCheckIfContained"];

    [self removeObserver:self
              forKeyPath:@"searchScope"];
    
    [self removeObserver:self
              forKeyPath:@"showRecentNotesCategory"];

    [self removeObserver:self
              forKeyPath:@"showNoCategory"];

    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    // remove reference to context, may be alrady dealloced when reaching here thus breaking observation removing mechanism!!!
//                                                    name:NSManagedObjectContextObjectsDidChangeNotification
//                                                  object:self.managedObjectContext];

}

- (void)awakeFromNib
{

    @synchronized(self) {
        
        if (!_awaken) {
            
            [super awakeFromNib];

            // init drag operation mask
            [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
            // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
            [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSFilenamesPboardType]];
            
        } else {
            
            [super awakeFromNib];

        }
        
    }

}

//- (void)addObserver:(NSObject *)anObserver forKeyPath:(NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void *)context
//{
//
//    [super addObserver:anObserver
//            forKeyPath:keyPath
//               options:options
//               context:context];
//    
//}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    

    if (context == KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED) {
        
        [self notesToCheckChanged];
        
    } else if (context == KVO_CONTEXT_SEARCH_SCOPE_CHANGED) {
        
        [self searchScopeChanged];
 
        //    if (context == KVO_CONTEXT_SELECTION_CHANGED) {
        //
        //        [self selectionChanged];
        //
        //    }
        
        //    if (context == KVO_CONTEXT_NOTES_CHANGED) {
        //  
        //        [self notesChanged];
        //
        //    }

    } else if (context == KVO_CONTEXT_FILTER_CHANGED) {
        
        [self filterChanged];

    } else {
        
        // check for special categories
        for (NPCategory *category in self.selectedObjects) {
            if ([category isKindOfClass:[NPFetchedNotesCategory class]]) {
                // we're going to fetch this one, so make sure we're up to date
                NSError * __autoreleasing error;
                
                // we're about to query the store, so make sure it's up to date
//                static BOOL saving = NO;
                if ([self.managedObjectContext hasChanges]) {
//                    saving = YES;  // avoid recursive calling
                    [self.managedObjectContext processPendingChanges];
                    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
                        if (![self.managedObjectContext save:&error]) {
                            NSLog(@"save failed in fetched notes: %@", error.localizedDescription);
                            
                        }
                    }
                    // we're done
                    break;
//                    saving = NO;
                }
            }
        }
        
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }

}

//- (void)updateAllNotesCategory{
// 
//    static NSManagedObjectModel *model;
//    static NSFetchRequest *fetchAllNotes;
//
//    if (!model) {
//        model = [NSManagedObjectModel mergedModelFromBundles:nil];
//    }
//    if (!fetchAllNotes) {
//        fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
//    }
//    
//    // clear relations
//    [self.allNotesCategory removeNotes:self.allNotesCategory.notes];
//    
//    NSError *error;
//    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
//    if (allNotesArray && allNotesArray.count > 0) {
//        [self.allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
//    } else {
//        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
//    }   
//    
//}

- (void)prepareContent
{
    
//    NSManagedObjectModel *model = [NSManagedObjectModel mergedModelFromBundles:nil];
//    NSFetchRequest *fetchAllCategories = [model fetchRequestTemplateForName:@"FetchAllCategories"];
//    NSError * __autoreleasing error;
//    NSArray *allCategoriesArray = [self.managedObjectContext executeFetchRequest:fetchAllCategories error:&error];
//    if (!allCategoriesArray) {
//        NSLog(@"Error fetching all categories: %@", error.localizedDescription);
//    }
//    
//    self.allNotesCategory = [[NPAllNotesCategoryProxy alloc]
//                             initWithDictionary:@{@"identifier" : kAllNotesCategoryIdentifier,
//                             @"categoryName" : NSLocalizedString(@"All Notes", @"All Notes"),
//                             @"position" : @(-1)}
//                             inManagedObjectContext:self.managedObjectContext];
//        
//    NSMutableArray *contentArray = [allCategoriesArray mutableCopy];
////    [contentArray addObject:[[NPCategoryProxy alloc] initWithCategory:self.allNotesCategory]];
//    [contentArray addObject:self.allNotesCategory];
//    
//    [self setContent:contentArray];
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];

    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kAllNotesCategoryIdentifier]];
    
    NSError *error;
    NSArray *fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        self.allNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                             inManagedObjectContext:self.managedObjectContext];
        self.allNotesCategory.categoryID = kAllNotesCategoryIdentifier;
        
        // this will be overridden by Calculated Category subclass
        self.allNotesCategory.categoryName = NSLocalizedString(@"All Notes", @"All Notes");
        
    } else {
        
        self.allNotesCategory = fetchResult[0];
        
    }
    
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kRecentNotesCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        self.recentNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                                    inManagedObjectContext:self.managedObjectContext];
        self.recentNotesCategory.categoryID = kRecentNotesCategoryIdentifier;
        self.recentNotesCategory.categoryName = NSLocalizedString(@"Recent Notes", @"Recent Notes");
        
        self.recentNotesCategory.predicate = [NSPredicate predicateWithFormat:@"noteModified >= $dateBeforeNow"];
        
    } else {
        
        self.recentNotesCategory = fetchResult[0];
        self.recentNotesCategory.predicate = [NSPredicate predicateWithFormat:@"noteModified >= $dateBeforeNow"];
        
    }

    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kNoCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        self.noCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                                    inManagedObjectContext:self.managedObjectContext];
        self.noCategory.categoryID = kNoCategoryIdentifier;
        self.noCategory.categoryName = NSLocalizedString(@"No Category", @"No Category");
        
        // we accomplish this with a subquery
        self.noCategory.predicate = [NSPredicate predicateWithFormat:@"SUBQUERY(categories, $var, $var.categoryID = nil).@count = 0"];
        
    } else {
        
        self.noCategory = fetchResult[0];
//        self.noCategory.predicate = [NSPredicate predicateWithFormat:@"SUBQUERY(categories, $var, $var.categoryID = nil).@count = 0"];
       
    }

    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];

    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"Category"];
    [fetchRequest setIncludesSubentities:YES];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    [self setContent:[fetchResult mutableCopy]];

    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];
    
}

//- (BOOL)setSelectedObjects:(NSArray *)objects
//{
//    
//    BOOL success;
//    
//    success = [super setSelectedObjects:objects];
//    
//    if (success) {
//        // remove observation on previous selection
//        [self.observedCategories removeObserver:self
//                           fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                     forKeyPath:@"notes"
//                                        context:(__bridge void *)(KVO_CONTEXT_NOTES_CHANGED)];
//        // add observation on current selection
//        [objects addObserver:self
//          toObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, objects.count)]
//                  forKeyPath:@"notes"
//                     options:NSKeyValueObservingOptionNew
//                     context:(__bridge void *)(KVO_CONTEXT_NOTES_CHANGED)];
//        self.observedCategories = objects;
//    }
//    
//    return success;
//    
//}

- (void)rearrangeObjects
{
    
    NSArray *selectedObjects = self.selectedObjects;
    
    [super rearrangeObjects];
    
    [self setSelectedObjects:selectedObjects];
    
}

// binding tweak
- (id)selection
{
    
    if (self.searchScope == searchScopeAll) {
        
        return [[NPControllerObjectProxy alloc] initWithManagedObject:self.allNotesCategory];
        
    }
    
    return [super selection];
    
}

#pragma mark events handling

- (void)contextChanged:(NSNotification *)notification
{
    
//    NSLog(@"Categories Controller - Context changed: %@", notification);
    
//    return;
    
    if ([self managedObjectContext] != [notification object]) {
        // not interested - weird we get here since we're registered observers only of our context
        return;
    }
    // we're interested only in Category change (in particular changes that affect the notes relationship)
    Class interestingClass = [NPNote class]; //[NPCategory class];
    NSSet *interestingObjects = [NSSet set];
    
    // we look for refreshes
//    NSSet *changedObjects = [notification.userInfo[NSRefreshedObjectsKey] objectsPassingTest:^BOOL(id obj, BOOL *stop) {
//        return [obj isKindOfClass:interestingClass];
//    }];
//    
//    interestingObjects = [interestingObjects setByAddingObjectsFromSet:changedObjects];
//    
//    // we look for updates
//    changedObjects = [notification.userInfo[NSUpdatedObjectsKey] objectsPassingTest:^BOOL(id obj, BOOL *stop) {
//        return [obj isKindOfClass:interestingClass];
//    }];
//    
//    interestingObjects = [interestingObjects setByAddingObjectsFromSet:changedObjects];
    
    // interested right now in insertions or deletions of notes
    NSSet *changedObjects = [notification.userInfo[NSInsertedObjectsKey] objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [obj isKindOfClass:interestingClass];
    }];
    
    interestingObjects = [interestingObjects setByAddingObjectsFromSet:changedObjects];
    
    changedObjects = [notification.userInfo[NSDeletedObjectsKey] objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [obj isKindOfClass:interestingClass];
    }];
    
    interestingObjects = [interestingObjects setByAddingObjectsFromSet:changedObjects];
    
    // no interesting objects, bail out
    if (interestingObjects.count == 0) {
        return;
    }
    
    // we have inserted or deleted some notes, if we've selected some fetched notes category it may need to be refreshed
    for (NPCategory *category in self.selectedObjects) {
        
        if ([category isMemberOfClass:[NPFetchedNotesCategory class]]) {
            // fetched notes categories need to be refreshed
            [self.managedObjectContext refreshObject:category mergeChanges:YES];
            
        }
        
    }
    
    // look among selected objects
//    for (NPCategory *category in self.selectedObjects) {
//        if ([interestingObjects containsObject:category]) {
//            // a selected category is affected by changes
//            // trick to refresh the selection bindings
//            [self triggerSelectionObserving];
//            
//            //            dispatch_queue_t mainQueue = dispatch_get_main_queue();
//            //            dispatch_async(mainQueue, ^{
//            //                // trick to refresh the selection bindings
//            //                [self willChangeValueForKey:@"selection"];
//            //                [self didChangeValueForKey:@"selection"];
//            //            });
//            
//            // job done, let's move on
//            break;
//        }
//    }
    
    //    for (NPCategory *category in self.selectedObjects) {
    //        if ([category isAffectedByContextChange:notification]) {
    //            [self willChangeValueForKey:@"selection"];
    //            [self didChangeValueForKey:@"selection"];
    //            break;
    //        }
    //    }
    
}

- (void)notesToCheckChanged
{
    
    [self.tableView enumerateAvailableRowViewsUsingBlock:^(NSTableRowView *rowView, NSInteger row) {
        if (row > 0) {
            NPCategoriesTableRowView *myRowView = (NPCategoriesTableRowView *)rowView;
            BOOL hilite = NO;
            
            if (self.notesToCheckIfContained) {
                if (![self.selectionIndexes containsIndex:row]) {
                    NPCategory *category = self.arrangedObjects[row];
                    hilite = [category.notes.allObjects containsObjects:self.notesToCheckIfContained];
                }
            }
            
            if (myRowView.hilite != hilite) {
                myRowView.hilite = hilite;
            }
        }
    }];

}

//- (void)selectionChanged
//{
//    
//    if ([self.observedCategories isEqualToArray:self.selectedObjects]) {
//        // Nothing to do here, move one
//        return;
//    }
//    
//    // remove observation on previous selection
//    [self.observedCategories removeObserver:self
//                       fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                 forKeyPath:@"notes"
//                                    context:KVO_CONTEXT_NOTES_CHANGED];
//    
//    // add observation on current selection
//    self.observedCategories = self.selectedObjects;
//    [self.observedCategories addObserver:self
//                      toObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                              forKeyPath:@"notes"
//                                 options:NSKeyValueObservingOptionNew
//                                 context:KVO_CONTEXT_NOTES_CHANGED];
//
//}

//- (void)notesChanged
//{
//
//    [self triggerSelectionObserving];
//
//}

- (void)searchScopeChanged
{
    
//    if (self.searchScope == searchScopeAll) {
//        
//        // unbind current storage
//        [self.notesArrayController unbind:@"contentSet"];
//        
//        // restore our local binding
//        [self.notesArrayController bind:@"contentSet"
//          toObject:self.bindingInfo[NSObservedObjectKey]
//       withKeyPath:self.bindingInfo[NSObservedKeyPathKey]
//           options:self.bindingInfo[NSOptionsKey]];
//
//        
//    } else {
//        
//    }
    
    [self triggerSelectionObserving];

//    [self.tableView enumerateAvailableRowViewsUsingBlock:^(NSTableRowView *rowView, NSInteger row) {
//        if (row > 0) {
//            NPCategoriesTableRowView *myRowView = (NPCategoriesTableRowView *)rowView;
//            BOOL ghostSelect = NO;
//            
//            if (self.searchScopeCategories) {
//                if (![self.selectionIndexes containsIndex:row]) {
//                    NPCategory *category = self.arrangedObjects[row];
//                    ghostSelect = [self.searchScopeCategories containsObject:category];
//                }
//            }
//            
//            if (myRowView.ghostSelect != ghostSelect) {
//                myRowView.ghostSelect = ghostSelect;
//            }
//        }
//    }];

}

- (void)triggerSelectionObserving
{
    
    // force category selection change to update our content
    [self willChangeValueForKey:@"selection"];
    [self didChangeValueForKey:@"selection"];
    
//    for (NPCategory *category in self.selectedObjects) {
//        [self.managedObjectContext refreshObject:category mergeChanges:YES];
//    }
  
}

- (void)filterChanged
{
    
    NSMutableArray *subPredicates = [NSMutableArray arrayWithCapacity:2];
    
    if (!self.showRecentNotesCategory) {
        [subPredicates addObject:[NSPredicate predicateWithFormat:@"categoryID != %@", kRecentNotesCategoryIdentifier]];
    }
    
    if (!self.showNoCategory) {
        [subPredicates addObject:[NSPredicate predicateWithFormat:@"categoryID != %@", kNoCategoryIdentifier]];
    }
    
    self.filterPredicate = [NSCompoundPredicate andPredicateWithSubpredicates:subPredicates];
    
}

#pragma mark data handling

- (void)addCategories:(NSArray *)categories
{
    
    // Undo
    NSUndoManager *undo = self.managedObjectContext.undoManager;
    if (![undo isUndoing]) {
        NSString *actionName;
        if (categories.count == 1) {
            actionName = NSLocalizedString(@"Add Category", @"Add Category Undo");
        } else {
            actionName = NSLocalizedString(@"Add Categories", @"Add Categories Undo");
        }
        [self.managedObjectContext.undoManager setActionName:actionName];
    }
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(removeCategories:deletingLinkedNotes:)
                                                            object:categories];
    [self addObjects:categories];
    
}

- (void)complainForAttemptingDefaultCategoriesDeletion:(NSArray *)categories
{

    NSArray *defaultCategories = [self defaultCategoriesInCategories:categories];
    
    if (defaultCategories.count == categories.count) {
        
        // got only default categories, complain with a beep
        NSBeep();
        
    } else {
        // can't delete default categories, ask user if he wants to delete the other selected ones
        NSString *message;
        if (defaultCategories.count == 1) {
            message = [NSString stringWithFormat:NSLocalizedString(@"Cannot delete the default category “%@”.\r Do you want to delete the other selected categories?",@"Cannot Delete All Notes Category Message"), [defaultCategories componentsJoinedByString:@", "]];
        } else {
            message = [NSString stringWithFormat:NSLocalizedString(@"Cannot delete these default categories: %@.\r Do you want to delete the other selected categories?",@"Cannot Delete All Notes Category Message"), [defaultCategories componentsJoinedByString:@", "]];
        }

        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self selectedCategoryNames]];
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:selectedCategories
                              alertStyle:NSInformationalAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete Others", @"Delete Other Selected Categories")]
                  suppressionButtonTitle:nil
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                   
                                   // get indexes of valid categories
                                   NSIndexSet *indexSet = [categories indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                                       return (obj != self.allNotesCategory);
                                   }];
                                   
                                   // try to delete purged categories array
                                   [self removeCategories:[categories objectsAtIndexes:indexSet] deletingLinkedNotes:suppress];
                                   
                               }
                                onCancel:^{
                                    // do nothing
                                }];
        
    }

}

- (void)removeCategories:(NSArray *)categories deletingLinkedNotes:(BOOL)deleteLinkedNotes
{
    
    NSArray *defaultCategories = [self defaultCategoriesInCategories:categories];
    
    if (defaultCategories.count > 0) {
        
        [self complainForAttemptingDefaultCategoriesDeletion:categories];
        
        return;
        
    }
    
    if (deleteLinkedNotes) {
        if ([self.delegate respondsToSelector:@selector(deleteNotes:)]) {
            for (NPCategory *category in categories) {
                // leave it to the delegate
                [self.delegate deleteNotes:category.notes.allObjects];
            }
        }
    }
    
    // Undo
    NSUndoManager *undo = self.managedObjectContext.undoManager;
    if (![undo isUndoing]) {
        NSString *actionName;
        if (self.selectedObjects.count == 1) {
            actionName = NSLocalizedString(@"Delete Category", @"Delete Category Undo");
        } else {
            actionName = NSLocalizedString(@"Delete Categories", @"Delete Categories Undo");
        }
        [self.managedObjectContext.undoManager setActionName:actionName];
    }
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(addCategories:)
                                                           object:categories];

    [self removeObjects:categories];
    
}

- (NPCategory *)newCategory{
    
    NSString *categoryName = NSLocalizedString(@"New Category", @"New Category Name");
    
    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
	// Create new category
	NPCategory *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                          inManagedObjectContext:self.managedObjectContext];
    newCategory.categoryName = categoryName;
//    newCategory.position = @(0);  position is 0 by default
	
	// add new object to controller, will be selected as set in IB
    [self addCategories:@[newCategory]];
//    [self addObjectWithUndo:newCategory];
    
    return newCategory;
    
}

- (void)attemptCategoriesDeletion:(NSArray *)categories
{
   
    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = (flags == NSAlternateKeyMask);
    
    //    if (self.selectedObjects.count > 1) {
    //        [NSAlert showSheetModalForWindow:self.tableView.window
    //                                 message:NSLocalizedString(@"Can't delete more than one category at once.",@"Can't delete more than a category at once")
    //                         informativeText:NSLocalizedString(@"Select only one category and try again.",@"Select only one category and try again")
    //                              alertStyle:NSInformationalAlertStyle
    //                       cancelButtonTitle:nil
    //                       otherButtonTitles:nil
    //                  suppressionButtonTitle:nil
    //                               onDismiss:NULL
    //                                onCancel:NULL];
    //
    //        return;
    //
    //    }
    
	if (optionPressed) {
		// option key pressed so don't bother with the dialog
		[self removeCategories:categories deletingLinkedNotes:NO];
        
	} else {
        
        NSArray *defaultCategories = [self defaultCategoriesInCategories:categories];
        
        if (defaultCategories.count > 0) {
            
            [self complainForAttemptingDefaultCategoriesDeletion:categories];
            
            return;
            
        }
        
		// show a dialog to confirm deletion
        NSString *message = nil;
        if (categories.count > 1) {
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ categories?",@"Delete Selected Categories Message"), [self categoryNames:categories]];
        } else {
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ category?",@"Delete Selected Category Message"), [self categoryNames:categories]];
        }
        //        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self selectedCategoryNames]];
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:nil
                              alertStyle:NSInformationalAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Categories")]
                  suppressionButtonTitle:NSLocalizedString(@"Delete also all contained notes", @"Delete also all contained notes")
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                   
                                   [self removeCategories:categories deletingLinkedNotes:suppress];
                                   
                               }
                                onCancel:^{
                                    // do nothing
                                }];
		
	}

}

- (BOOL)isDefaultCategory:(NPCategory *)category
{
    
    return [category isBuiltInCategory];
    
//    static NSSet *defaultCategoriesIDS;
//    
//    if ([category isKindOfClass:[NPCalculatedCategory class]]) {
//        if (!defaultCategoriesIDS) {
//            defaultCategoriesIDS = [NSSet setWithObjects:kAllNotesCategoryIdentifier, kNoCategoryIdentifier, kRecentNotesCategoryIdentifier, nil];
//        }
//        return ([defaultCategoriesIDS containsObject:[(NPCalculatedCategory *)category categoryID]]);
//    }
//    
//    return NO;
    
}

- (BOOL)isDefaultCategoryAtIndex:(NSInteger)index
{
    
    if ([NPGlobalConstants indexValid:index inArray:self.arrangedObjects]) {
        return [self isDefaultCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (BOOL)isUserCategory:(NPCategory *)category
{
    
    return ![self isDefaultCategory:category];
    
}

- (BOOL)isUserCategoryAtIndex:(NSInteger)index
{
    
    if ([NPGlobalConstants indexValid:index inArray:self.arrangedObjects]) {
        return [self isUserCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (BOOL)isPlainCategory:(NPCategory *)category
{
    
    return [category isMemberOfClass:[NPCategory class]];
    
}

- (BOOL)isPlainCategoryAtIndex:(NSInteger)index
{
    
    if ([NPGlobalConstants indexValid:index inArray:self.arrangedObjects]) {
        return [self isPlainCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (NSArray *)plainCategoriesInCategories:(NSArray *)categories
{
    
    NSSet *categoriesSet = [NSSet setWithArray:categories];
    categoriesSet = [categoriesSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [self isPlainCategory:obj];
    }];
    
    return categoriesSet.allObjects;
    
}

- (NSArray *)userCategoriesInCategories:(NSArray *)categories
{
    
    NSSet *categoriesSet = [NSSet setWithArray:categories];
    categoriesSet = [categoriesSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [self isUserCategory:obj];
    }];
    
    return categoriesSet.allObjects;
    
}

- (NSArray *)calculatedCategoriesInCategories:(NSArray *)categories
{
    
    NSSet *categoriesSet = [NSSet setWithArray:categories];
    categoriesSet = [categoriesSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
//        return [obj isKindOfClass:[NPCalculatedCategory class]];
        return [obj isKindOfClass:[NPFetchedNotesCategory class]];

    }];
    
    return categoriesSet.allObjects;
    
}

- (NSArray *)defaultCategoriesInCategories:(NSArray *)categories
{
    
//    static NSSet *defaultCategoriesIDS;
//    if (!defaultCategoriesIDS) {
//        defaultCategoriesIDS = [NSSet setWithObjects:kAllNotesCategoryIdentifier, kRecentNotesCategoryIdentifier, nil];
//    }
    
    NSSet *categoriesSet = [NSSet setWithArray:[self calculatedCategoriesInCategories:categories]];
    categoriesSet = [categoriesSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [self isDefaultCategory:obj];
//        return ([defaultCategoriesIDS containsObject:[obj categoryID]]);
    }];
    
    return categoriesSet.allObjects;
    
}

#pragma mark - import handling

- (void)importNotes:(NSArray *)notes intoCategories:(NSArray *)categories
{
    
    // add them to the store and link category
    // iterate dragged notes
    for (NPNote *note in notes) {
        // copy the note into our store
        [self noteWithNote:note forCategories:categories];
    }

}

- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
{
	
    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotesAtURLs:intoCategories:completionHandler:)]) {
        [self.delegate tableArrayController:self
                          importNotesAtURLs:URLs
                             intoCategories:categories
                          completionHandler:NULL];
    }
    
}

- (void)importCategoriesAtURLS:(NSArray *)URLs
{
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    
    for (NSURL *folderURL in URLs) {
        // assume we got only valid folders from caller
        NPCategory *category = [self newCategory];
        category.categoryName = [[folderURL path] lastPathComponent];
        
        NSError __autoreleasing *error = nil;
        if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
            [self.managedObjectContext save:&error];
        }
        
        if (!error) {
            [self importNotesAtURLs:@[folderURL] intoCategories:@[category]];
        } else {
            NSLog(@"error saving context %@", error.localizedDescription);
        }
        
    }
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
//    if ([self.delegate respondsToSelector:@selector(tableArrayController:importCategoriesAtURLs:completionHandler:)]) {
//        [self.delegate tableArrayController:self
//                          importCategoriesAtURLs:URLs
//                          completionHandler:NULL];
//    }
    
}

- (NPNote *)noteWithNote:(NPNote *)note forCategories:(NSArray *)categories;
{
    
	// this method returns a dictionary with note item's custom name and data
	// called by the duplicate note method
	
	if (!note) {
		return nil;
	}
    
    NPNote *newNote = [NPNote newNoteInManagedObjectContext:self.managedObjectContext
                                                   withName:note.noteName
                                              forCategories:[NSSet setWithArray:categories]];
    
    // make sure to add it also to our virtual all notes category
    //    [self.categoriesController.allNotesCategory addNotesObject:newNote];
    
    newNote.noteTitle = note.noteTitle;
    newNote.noteStyles = note.noteStyles;
    newNote.noteText = note.noteText;
    
	return newNote;
	
}

#pragma mark - export handling

- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
             exportedFoldersNames:(NSMutableArray *)exportedFoldersNames
{
    
//    NSMutableArray *exportedFilesNames = [NSMutableArray arrayWithCapacity:categoriesToExport.count];
    
    for (NPCategory *category in categoriesToExport) {

        NSString *categoryFolderName = [self exportNotesInCategory:category toURL:categoryURL];
        
        if (categoryFolderName) {
            [exportedFoldersNames addObject:categoryFolderName];
        }
        
    }
    
}

- (NSString *)exportNotesInCategory:(NPCategory *)category
                              toURL:(NSURL *)categoryURL
{

    NSString *categoryFolderName = nil;
    
    NSURL *exportedCategoryURL = nil;
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    BOOL isDirectory = NO;

    if ([fileManager fileExistsAtPath:categoryURL.path isDirectory:&isDirectory] && isDirectory) {
        
        // get a name for the file
        categoryFolderName = category.categoryName;
        
        // try to avoid overwrite existing folders
        if ([fileManager fileExistsAtPath:[categoryURL.path stringByAppendingPathComponent:categoryFolderName]]) {
            
            NSString *tempName;
            NSInteger i = 0;
            do {
                i++;
                tempName = [NSString stringWithFormat:@"%@ %ld", categoryFolderName, (long)i];
            } while ([fileManager fileExistsAtPath:[categoryURL.path stringByAppendingPathComponent:tempName]]);
            categoryFolderName = tempName;
            
        }
        
        // build an URL for the folder
        // replace question mark, why cannnot be done by stringByAddingPercentEscapesUsingEncoding function?
        CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                         (CFStringRef)categoryFolderName,
                                                                         NULL,
                                                                         CFSTR("?"),
                                                                         kCFStringEncodingUTF8);
        
        exportedCategoryURL = [NSURL URLWithString:(__bridge NSString *)escapedURL
                                 relativeToURL:categoryURL];
        
        // release the escapedURL
        CFRelease(escapedURL);
        
        // create the folder
        NSError * __autoreleasing error;
        if ([fileManager createDirectoryAtURL:exportedCategoryURL
                  withIntermediateDirectories:NO
                                   attributes:nil
                                        error:&error]) {
            
            [self exportNotes:category.notes.allObjects
                        toURL:exportedCategoryURL
           exportedFilesNames:nil];

        } else {
            
            NSLog(@"Couldn't create folder “%@” for export, error: %@", categoryFolderName, error.localizedDescription);
            
        }
        
    }
    
    return categoryFolderName;

}

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
    
    if ([self.delegate respondsToSelector:@selector(tableArrayController:exportNotes:toURL:exportedFilesNames:)]) {
        [self.delegate tableArrayController:self
                                exportNotes:notesToExport
                                      toURL:noteURL
                         exportedFilesNames:exportedFilesNames];
    }
    
}

#pragma mark - Table View Delegate

//- (NSTableRowView *)tableView:(NSTableView *)tableView rowViewForRow:(NSInteger)row
//{
//    
//    NPCategoriesTableRowView *rowView = [tableView rowViewAtRow:row makeIfNecessary:YES];
//    if (!rowView) {
//        rowView = [[NPCategoriesTableRowView alloc] initWithFrame:NSMakeRect(0, 0, 10, 10)];
//    }
//
//    if ([self isCategoryAtIndex:row]) {
//		if (self.notesToCheckIfContained) {
//			if (!(row == [self selectionIndex])) {
//                Category *category = self.arrangedObjects[row];
//				if ([category.notes.allObjects containsObjects:self.notesToCheckIfContained]) {
//					// use selected text background color to hilite linked categories
//                    rowView.hilite = YES;
////					rowView.emphasized = YES;
////                    rowView.selected = YES;
////                    rowView.backgroundColor = [NSColor selectedTextBackgroundColor];
//				}
//			}
//		}
//	}
//
//    return rowView;
//    
//}

- (void)tableView:(NSTableView *)aTableView willDisplayCell:(id)aCell forTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex
{
	
	if ([self isPlainCategoryAtIndex:rowIndex]) {
		if (self.notesToCheckIfContained) {
			if (!(rowIndex == [self selectionIndex])) {
				if ([self.arrangedObjects[rowIndex] containsObjects:self.selectedObjects]) {
					// use selected text background color to hilite linked categories
					[[NSColor selectedTextBackgroundColor] set];
					NSRectFill([aTableView rectOfRow:rowIndex]);
				}
			}
		}
    }
	
}

// NPTableViewDelegate
//- (void)deleteSelection
//{
//    
//    [self attemptCategoriesDeletion:self.selectedObjects];
//    
//    return;
//    
//    // check for option key pressed
//    NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
//    BOOL optionPressed = (flags == NSAlternateKeyMask);
//
////    if (self.selectedObjects.count > 1) {
////        [NSAlert showSheetModalForWindow:self.tableView.window
////                                 message:NSLocalizedString(@"Can't delete more than one category at once.",@"Can't delete more than a category at once")
////                         informativeText:NSLocalizedString(@"Select only one category and try again.",@"Select only one category and try again")
////                              alertStyle:NSInformationalAlertStyle
////                       cancelButtonTitle:nil
////                       otherButtonTitles:nil
////                  suppressionButtonTitle:nil
////                               onDismiss:NULL
////                                onCancel:NULL];
////        
////        return;
////
////    }
//    
//	if (optionPressed) {
//		// option key pressed so don't bother with the dialog
//		[self removeCategories:self.selectedObjects deletingLinkedNotes:NO];
//        
//	} else {
//        
//        NSArray *categories = self.selectedObjects;
//        
//        NSArray *defaultCategories = [self defaultCategoriesInCategories:categories];
//        
//        if (defaultCategories.count > 0) {
//            
//            [self complainForAttemptingDefaultCategoriesDeletion:categories];
//            
//            return;
//            
//        }
//
//		// show a dialog to confirm deletion
//        NSString *message = nil;
//        if (categories.count > 1) {
//            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ categories?",@"Delete Selected Categories Message"), [self selectedCategoryNames]];
//        } else {
//            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ category?",@"Delete Selected Category Message"), [self selectedCategoryNames]];
//        }
////        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self selectedCategoryNames]];
//        
//        [NSAlert showSheetModalForWindow:self.tableView.window
//                                 message:message
//                         informativeText:nil
//                              alertStyle:NSInformationalAlertStyle
//                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
//                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Categories")]
//                  suppressionButtonTitle:NSLocalizedString(@"Delete also all contained notes", @"Delete also all contained notes")
//                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
//                                
//                                   [self removeCategories:categories deletingLinkedNotes:suppress];
//                                   
//                               }
//                                onCancel:^{
//                                    // do nothing
//                                }];
//		
//	}
//
//}

#pragma mark - Table View Datasource

// drop handling
- (BOOL)onlyFoldersInFilePaths:(NSArray *)filePaths
{
    
    // init return value
    BOOL allFoders = NO;

	if (filePaths) {
		
        // get the file manager
        NSFileManager *fileManager = [[NSFileManager alloc] init];
        // check for folders
        for (NSString *filePath in filePaths) {
            
            // removed check for aliases, already performed by caller
//            NSError * __autoreleasing error = nil;
//            
//            // check for aliases
//            NSNumber __autoreleasing *value = nil;
//            
//            if ([[NSURL fileURLWithPath:filePath] getResourceValue:&value
//                                                            forKey:NSURLIsAliasFileKey
//                                                             error:&error]) {
//                if (value.boolValue) {
//                    // it's an alias, needs to be resolved but sandbox doesn't like it
//                    // so ignore this item
//                    continue;
//                }
//                
//            }
            
            // start assuming it's not a folder
            BOOL isDirectory = NO;
            
            // make sure the file exists
            // this file manager method will tell if it's a folder even if it's actually a symbolic link pointing to a folder
            if ([fileManager fileExistsAtPath:filePath isDirectory:&isDirectory]) {
                
                // must be a folder but not a package
                if (isDirectory && ![[NSWorkspace sharedWorkspace] isFilePackageAtPath:filePath]) {
                    // check passed
                    allFoders = YES;
                } else {
                    // not all items are folders
                    allFoders = NO;
                    break;
                }
                
            }
            
        }
        
	}
    
    return allFoders;
    
}

// Drag & drop
- (NSDragOperation)tableView:(NSTableView *)aTableView
				validateDrop:(id < NSDraggingInfo >)info
				 proposedRow:(NSInteger)row
	   proposedDropOperation:(NSTableViewDropOperation)operation
{
 
    
//    NSLog(@"dragging on row %ld with operation %lu", (long)row, operation);

    // get the dragging source
    id dragSource = [info draggingSource];
    if ([dragSource isKindOfClass:[NSTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        
        if (sourceController == self) {
            // we're the drag source, cool for reordering and outlining
            // currently not supported
            return NSDragOperationNone;
        }
        
        NSDragOperation dragOperation = NSDragOperationLink;
        BOOL acceptDrop = YES;
        BOOL dropFromOtherDocument = NO;
        BOOL dropFromCategories = NO;
        
        if (sourceController.managedObjectContext != self.managedObjectContext) {
            // source comes from another document, not supported currently
            dropFromOtherDocument = YES;
            dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
            dragOperation = NSDragOperationCopy;
//            return NSDragOperationNone;
        }
        
        // can't drop on current or default category if source is our own document
        if (dropFromOtherDocument) {
            if ([self isDefaultCategoryAtIndex:row]) {
                if (self.arrangedObjects[row] != self.allNotesCategory) {
                    acceptDrop = NO;
                }
            }
        } else {
            if ([self.selectionIndexes containsIndex:row]
                || [self isDefaultCategoryAtIndex:row]) {
                acceptDrop = NO;
            }
        }
        
        if (acceptDrop) {
            if (dropFromCategories) {
                if (operation == NSTableViewDropAbove) {
                    // don't support ordering yet, accept it on the all list
                    [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                }
            } else {
                // don't allow drop above operations for notes
                [aTableView setDropRow:row dropOperation:NSTableViewDropOn];
            }
            
            return dragOperation;
            
        }
        
    } else {
        // should be files
        
        BOOL acceptDrop = YES;
        // don't accept drop on fetched folders other than allNotesCategory
        if ([self isDefaultCategoryAtIndex:row]) {
            if (self.arrangedObjects[row] != self.allNotesCategory) {
                acceptDrop = NO;
            }
        }
        
        // make sure we're dropping on a plain category or on the all notes placeholder
        if (acceptDrop) {
            // check for files using Filenames pasteboard type, using URL pasteboard type will get only 1 item
            NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
            
            // get them into a set
            NSSet *filePathsSet = [NSSet setWithArray:filePaths];
            filePathsSet = [filePathsSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
                
                // check for aliases
                NSNumber __autoreleasing *value = nil;
                
                if ([[NSURL fileURLWithPath:obj] getResourceValue:&value
                                                           forKey:NSURLIsAliasFileKey
                                                            error:NULL]) {
                    if (value.boolValue) {
                        // it's an alias, needs to be resolved but sandbox doesn't like it
                        // so ignore this item
                        return NO;
                    }
                    
                } else {
                    // some error occurred
                    return NO;
                    
                }
                
                return  YES;
                
            }];
            
            // get the filtered set back into the array
            filePaths = filePathsSet.allObjects;
            
            if (filePaths.count > 0) {
                // got some valid path
                [info setNumberOfValidItemsForDrop:filePaths.count];
                
                if (operation == NSTableViewDropAbove) {
                    // we're in blank space
                    
                    if ([self onlyFoldersInFilePaths:filePaths]) {
                        // accept only folders
                        [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                        
                        return NSDragOperationCopy;
                        
                    }
                    
                } else {
                    
                    return NSDragOperationCopy;
                    
                }
                
            }

        }
        
        
    }
 	
	return NSDragOperationNone;
    
}

- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
	if (data) {
		
		// data passed by drag was an index set, the notes list dragged rows want to be linked to category
		NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        // get the dragging source
        id dragSource = [info draggingSource];
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        // check if data come from another document
        BOOL dropFromOtherDocument = (sourceController.managedObjectContext != self.managedObjectContext);
        // get the dragged notes in an array
        NSArray *draggedObjects = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];
        // Undo handling
        NSString *actionName;
        if (dropFromOtherDocument) {
            BOOL dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
            if (dropFromCategories) {
                // incoming categories
                
                if (row < 0) {
                    // add categories and their contents as notes
                    for (NPCategory *category in draggedObjects) {
                        NPCategory *newCategory = [self newCategory];
                        newCategory.categoryName = category.categoryName;
                        
                        [self importNotes:category.notes.allObjects
                           intoCategories:@[newCategory]];
                        
//                        NSError __autoreleasing *error = nil;
//                        [self.managedObjectContext save:&error];
                        
//                        if (!error) {
//                            [self importNotesAtURLs:@[folderURL] intoCategories:@[category]];
//                        } else {
//                            NSLog(@"error saving context %@", error.localizedDescription);

                    }
                    
                } else {
                    // add categories contents as notes
                    
                    for (NPCategory *category in draggedObjects) {
                        
                        [self importNotes:category.notes.allObjects
                           intoCategories:@[self.arrangedObjects[row]]];
                        
                        //                        NSError __autoreleasing *error = nil;
                        //                        [self.managedObjectContext save:&error];
                        
                        //                        if (!error) {
                        //                            [self importNotesAtURLs:@[folderURL] intoCategories:@[category]];
                        //                        } else {
                        //                            NSLog(@"error saving context %@", error.localizedDescription);
                        
                    }

                }
                
            } else {
                // incoming notes
                // add them to the store and link category
                [self importNotes:draggedObjects
                   intoCategories:@[self.arrangedObjects[row]]];
                
                if (draggedObjects.count == 1) {
                    actionName = NSLocalizedString(@"Copy note into Category", @"Copy note into Category Undo");
                } else {
                    actionName = NSLocalizedString(@"Copy notes into Category", @"Copy notes into Category Undo");
                }

            }
            
            [self.managedObjectContext.undoManager setActionName:actionName];
            
        } else {
            // link them to category
            [self.arrangedObjects[row] addNotes:[NSSet setWithArray:draggedObjects]];
            
            if (draggedObjects.count == 1) {
                actionName = NSLocalizedString(@"Add note to Category", @"Add note to Category Undo");
            } else {
                actionName = NSLocalizedString(@"Add notes to Category", @"Add notes to Category Undo");
            }
            [self.managedObjectContext.undoManager setActionName:actionName];
            
       }

		return YES; //[owner linkCategoryAtIndex:row toNotesIndexes:rowIndexes];
		
	}
	
    // check for files
    NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
        
        if (row < 0) {
            // add folders as categories and their contents as notes
            [self importCategoriesAtURLS:URLs];
            
        } else {
            
            // files and folder contents as notes
            NSArray *categories = nil;
            if ([self isPlainCategoryAtIndex:row]) {
                categories = @[self.arrangedObjects[row]];
            }
            
            [self importNotesAtURLs:URLs
                     intoCategories:categories];

        }
		
		return YES;
		
	}

	return NO;
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
	
    // declare valid types for our drag
	[pboard declareTypes:@[kRowIndexesDataType, NSFilesPromisePboardType] owner:nil];
    
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
	[pboard setData:data forType:kRowIndexesDataType];
    
	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
					forType:NSFilesPromisePboardType];
	
	return YES;
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
{
	
	NSMutableArray *exportedFoldersNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
	
	[self exportNotesInCategories:[self.arrangedObjects objectsAtIndexes:indexSet]
                            toURL:dropDestination
             exportedFoldersNames:exportedFoldersNames];
	
	return exportedFoldersNames;
	
}

#pragma mark - public methods

- (void)newCategoryEditingName:(BOOL)editName;
{
    
    [self newCategory];
    
	if (editName) {
		// edit the newly added category
        [self.tableView editColumn:0
                               row:self.selectionIndex
                         withEvent:nil
                            select:YES];
	}

}

//- (void)newCategoryWithDictionaryData:(NSDictionary *)inCategoryDictionary
//{
//    
//    NSString *categoryName;
//	NSArray *linkedNotes = nil;
//    
//	BOOL editName = YES;  // new category likely wants to be edited
//                           // handle category data
//	if (inCategoryDictionary) {
//		categoryName = [inCategoryDictionary objectForKey:@"categoryName"];
//		linkedNotes = [inCategoryDictionary objectForKey:@"linkedNotes"];
//		editName = NO;  // don't select existing category
//	} else {
//		categoryName = NSLocalizedString(@"New Category", @"New Category Name");
//	}
//    
//    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
//	// Create new category
//	Category *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
//                                                          inManagedObjectContext:self.managedObjectContext];
//    newCategory.categoryName = categoryName;
//    newCategory.position = 0;
//	
//	// handle category data
//	if (linkedNotes) {
//		// handle linked notes
//        newCategory.notes = [NSSet setWithArray:linkedNotes];
//	}
//	
//	// add new object to controller, will be selected as set in IB
//    [self addObject:newCategory];
//		
//	if (editName) {
//		// edit the newly added category
//        [self.tableView editColumn:0
//                               row:self.selectionIndex
//                         withEvent:nil
//                            select:YES];
//	}
//	    
//}

- (BOOL)categorySelected
{
    
    NSArray *calculatedCategories = [self calculatedCategoriesInCategories:self.selectedObjects];
    
    return (calculatedCategories.count == 0);
    
}

- (BOOL)userCategorySelected
{

    NSArray *defaultCategories = [self defaultCategoriesInCategories:self.selectedObjects];

    return (defaultCategories.count == 0);
    
}

- (BOOL)userCategoryClicked
{
    
    NSInteger clickedRow = [self clickedRow];
    
    if ([NPGlobalConstants indexValid:clickedRow inArray:self.arrangedObjects]) {

        NSArray *defaultCategories = [self defaultCategoriesInCategories:@[self.arrangedObjects[clickedRow]]];

        return (defaultCategories.count == 0);

    }
    
    return NO;
    
}

- (BOOL)plainCategorySelected
{
    
    NSArray *plainCategories = [self plainCategoriesInCategories:self.selectedObjects];
    
    return (plainCategories.count == 0);
    
}

- (BOOL)plainCategoryClicked
{
    
    NSInteger clickedRow = [self clickedRow];
    
    if ([NPGlobalConstants indexValid:clickedRow inArray:self.arrangedObjects]) {
        
        NSArray *plainCategories = [self plainCategoriesInCategories:@[self.arrangedObjects[clickedRow]]];
        
        return (plainCategories.count == 0);
        
    }
    
    return NO;
    
}


- (NSString *)categoryNames:(NSArray *)categories
{
  
    NSArray *userCategories = [self userCategoriesInCategories:categories];
    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:userCategories.count];
    
    for (NPCategory *category in userCategories) {
        [categoryNames addObject:[NSString stringWithFormat:@"“%@”", category.categoryName]];;
    }
    
    return [categoryNames componentsJoinedByString:@", "];

}

- (NSString *)selectedCategoryNames
{
    
    return [self categoryNames:self.selectedObjects];
    
//    NSArray *plainCategories = [self plainCategoriesInCategories:self.selectedObjects];
//    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:plainCategories.count];
//    
//    for (NPCategory *category in plainCategories) {
//        [categoryNames addObject:[NSString stringWithFormat:@"“%@”", category.categoryName]];;
//    }
//    
//    return [categoryNames componentsJoinedByString:@", "];
    
}

//- (NSArray *)selectedObjectsIDURIRepresentations
//{
//    
//    NSArray *selectedObjects = self.selectedObjects;
//    NSMutableArray *IDURIs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
//    for (id obj in selectedObjects) {
//        [IDURIs addObject:[obj identifier]];
////        if ([obj isEqual:self.allNotesCategory]) {
////            [IDURIs addObject:kAllNotesCategoryIdentifier];
////        } else {
////            [IDURIs addObject:obj.objectID.URIRepresentation];            
////        }
//    }
//    
//    // make sure to return an immutable array
//    return [NSArray arrayWithArray:IDURIs];   
//    
//}

// !!BROKEN MECHANISM FOR CONTROLLERS!!
//+ (NSSet *)keyPathsForValuesAffectingValueForKey:(NSString *)key
//{
//    
//    NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
//    
//    if ([key isEqualToString:@"selection"]) {
//        keyPaths = [keyPaths setByAddingObject:@"searchScope"];
//    }
//    
//    return keyPaths;
//    
//}

- (NSArray *)selectedUserCategories
{
    
    return [self userCategoriesInCategories:self.selectedObjects];
    
}

- (NSArray *)selectedPlainCategories
{
    
    return [self plainCategoriesInCategories:self.selectedObjects];
    
}

#pragma mark - Actions

- (void)deleteSelection:(id)sender
{
    
    [self attemptCategoriesDeletion:self.selectedObjects];
    
    return;

}

- (void)deleteClicked:(id)sender
{
    
    if (![self canRemove]) {
        
        NSBeep();
        
    } else {
        
        NSInteger clickedRow = [self clickedRow];
        
        if ([NPGlobalConstants indexValid:clickedRow inArray:self.arrangedObjects]) {
            
            [self attemptCategoriesDeletion:@[self.arrangedObjects[clickedRow]]];
            
        }
        
    }
    
}


@end
