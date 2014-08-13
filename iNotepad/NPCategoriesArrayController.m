//
//  NPCategoriesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArrayController.h"
#import "NPCategoriesArraySortDescriptor.h"
#import "NPCategoriesTableRowView.h"
#import "NPFetchedNotesCategory.h"
#import "NPNotesArrayController.h"
#import "NPDocumentPreference.h"
#import "NPNote+Additions.h"
#import "NPControllerObjectProxy.h"
#import "NSFileManager+Additions.h"
#import "NPAddCategoryPopoverViewController.h"

@interface NPCategoriesArrayController ()

//pragma mark events handling
/*!
 Called when notesToCheckIfContained have changed and refreshes the hilite on the appropriate category rows.
 */
- (void)notesToCheckChanged;

/*!
 Called when the search scope has changed and refreshes the bound notes appropriately.
 */
- (void)searchScopeChanged;

/*!
 Called when the filter predicate has changed and refreshes the displayed categories appropriately.
 */
- (void)filterChanged;

/*!
 Called to force a refresh of bound notes.
 */
- (void)triggerSelectionObserving;

// categories handling
/*!
 Returns YES if the passed Category object is a plain category. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (BOOL)isPlainCategory:(NPCategory *)category;

/*!
 Returns YES if the Category object at the passed index is a plain category. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (BOOL)isPlainCategoryAtIndex:(NSInteger)index;

/*!
 Returns YES if the passed Category object is a calculated category. Calculated categories are those whose Note objects are fetched via predicate.
 */
- (BOOL)isCalculatedCategory:(NPCategory *)category;

/*!
 Returns YES if the Category object at the passed index is a calculated category. Calculated categories are those whose Note objects are fetched via predicate.
 */
- (BOOL)isCalculatedCategoryAtIndex:(NSInteger)index;

/*!
 Returns YES if the passed Category object is a user defined category. User defined categories Note objects are either plain relationship or fetched via predicate.
 */
- (BOOL)isUserCategory:(NPCategory *)category;

/*!
 Returns YES if the Category object at the passed index is a user defined category. User defined categories Note objects are either plain relationship or fetched via predicate.
 */
- (BOOL)isUserCategoryAtIndex:(NSInteger)index;

/*!
 * @function isBuiltInCategory
 *
 * @abstract 
 *
 * Returns YES if the passed Category object is a built-in category.
 *
 * @discussion
 *
 * Built-in categories are defined by the application and their Note objects are fetched via predicate.
 *
 * Currently we have 3 built-in categories:
 *
 * "All Notes" shows all notes in the store.
 *
 * "Recent Notes" shows the recently modified notes.
 *
 * "No Category" shows the notes which have no related user category.
 *
*/
- (BOOL)isBuiltInCategory:(NPCategory *)category;

/*!
 * @function isBuiltInCategoryAtIndex
 *
 * @abstract
 *
 * Returns YES if the Category object at the passed index is a built-in category.
 *
 * @discussion
 *
 * Built-in categories are defined by the application and their Note objects are fetched via predicate.
 *
 * Currently we have 3 built-in categories:
 *
 * "All Notes" shows all notes in the store.
 *
 * "Recent Notes" shows the recently modified notes.
 *
 * "No Category" shows the notes which have no related user category.
 *
 */
- (BOOL)isBuiltInCategoryAtIndex:(NSInteger)index;

/*!
 Returns an array of the plain Category objects contained in the passed array. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (NSArray *)plainCategoriesInCategories:(NSArray *)categories;

/*!
 Returns an array of the user defined Category objects contained in the passed array. User defined categories Note objects are either plain relationship or fetched via predicate.
 */
- (NSArray *)userCategoriesInCategories:(NSArray *)categories;

/*!
 Returns an array of the calculated Category objects contained in the passed array. Calculated categories are those whose Note objects are fetched via predicate.
 */
- (NSArray *)calculatedCategoriesInCategories:(NSArray *)categories;

/*!
 * @function builtInCategoriesInCategories
 *
 * @abstract
 *
 *  Returns an array of the built-in Category objects contained in the passed array.
 *
 * @discussion
 *
 * Built-in categories are defined by the application and their Note objects are fetched via predicate.
 *
 * Currently we have 3 built-in categories:
 *
 * "All Notes" shows all notes in the store.
 *
 * "Recent Notes" shows the recently modified notes.
 *
 * "No Category" shows the notes which have no related user category.
 *

 */
- (NSArray *)builtInCategoriesInCategories:(NSArray *)categories;

/*!
 Creates and returns a new Category object.
 */
- (NPCategory *)newCategory;

/*!
 Creates and returns a new Category object.
 */
- (NPCategory *)newCategoryWithName:(NSString *)name;

/*!
 Ask the user how to behave in category deletion, if appropriate.
 */
- (void)attemptCategoriesDeletion:(NSArray *)categories;

// data handling
/*!
 Adds the passed categories to our managed array.
 */
- (void)addCategories:(NSArray *)categories;

/*!
 Removes the passed categories from our managed array deleting the linked notes from the store if requested.
 @param deleteLinkedNotes
 If YES the notes linked to the passed categories will be deleted from the permanent store.
 */
- (void)removeCategories:(NSArray *)categories deletingLinkedNotes:(BOOL)deleteLinkedNotes;

/*!
 User attempted to delete some default categories, ask him how to procede.
 */
- (void)complainForAttemptingDefaultCategoriesDeletion:(NSArray *)categories;

// import handling
/*!
 Import the passed Note objects into our store and assign them the passed category objects.
 */
- (void)importNotes:(NSArray *)notes intoCategories:(NSArray *)categories;

/*!
 Import the text files located at the passed URL objects into our store and assign them the passed category objects. This implementation defers the job to our delegate.
 */
- (void)importNotesAtURLs:(NSArray *)URLs intoCategories:(NSArray *)categories;

/*!
 Creates a new Category object for every directory folder located at the passed URL object and imports the text files it contains into our store assigning them the newly created category objects.
 @discussion This implementation assumes that each of the passed URL objects points to a valid Finder folder and assigns its name to new Category object.
 */
- (void)importCategoriesAtURLS:(NSArray *)URLs;

/*!
 Creates a new Note object copying data from the passed note and assigns it the passed Category objects.
 */
- (NPNote *)noteWithNote:(NPNote *)note forCategories:(NSArray *)categories;

// export handling
/*!
 Creates a new directory folder for each of the passed Category objects at the Finder location represented by the passed URL object and creates therein a text file for each Note object it is related to.
 @param categoriesToExport
 An array of the Category objects we want to export as folders.
 @param categoryURL
 The URL pointing to the location where folders should be created.
 @param exportedFoldersNames
 An array passed by reference to be filled with the names of the created folders.
 */
- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
           exportedFoldersNames:(NSMutableArray *)exportedFoldersNames;

/*!
 Creates a new directory folder at the Finder location represented by the passed URL object with the name of passed Category object and creates therein a text file for each Note object the category is related to.
 */
- (NSString *)exportNotesInCategory:(NPCategory *)category
                              toURL:(NSURL *)categoryURL;

/*!
 Creates a text file on disk at the location pointed by the passed URL object for each of the passed Note objects.
 @param notesToExport
 An array of the Note objects we want to export as text files.
 @param noteURL
 The URL pointing to the location where files should be created.
 @param exportedFilesNames
 An array passed by reference to be filled with the names of the created files.
 */
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// drop handling
/*!
 Returns YES if all the passed NSURL objects array represent a Finder folder.
 */
- (BOOL)onlyFoldersInFilePaths:(NSArray *)filePaths;

// notes change observing
/*!
 Called when some change occurred in managed object context.
 */
- (void)contextChanged:(NSNotification *)notification;

/*!
 Flag to be set when some property affecting sort has changed.
 */
@property BOOL restoreSelection;

/*!
 Flag to be set when some property affecting sort has changed.
 */
@property (strong, nonatomic) NPAddCategoryPopoverViewController *addCategoryPopoverViewController;

@end

// context constants to deal with KVO
static void* const KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED = (void *)@"KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED";
static void* const KVO_CONTEXT_SEARCH_SCOPE_CHANGED = (void *)@"KVO_CONTEXT_SEARCH_SCOPE_CHANGED";
static void* const KVO_CONTEXT_FILTER_CHANGED = (void *)@"KVO_CONTEXT_FILTER_CHANGED";
//static void* const KVO_CONTEXT_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_SELECTION_CHANGED";

const NSInteger kCategoriesListContextMenuRenameTag = 201;
const NSInteger kCategoriesListContextMenuDeleteTag = 202;

@implementation NPCategoriesArrayController

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {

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

//        [self addObserver:self
//               forKeyPath:@"selection"
//                  options:NSKeyValueObservingOptionNew
//                  context:KVO_CONTEXT_SELECTION_CHANGED];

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
    
    // remove observation
    [self removeObserver:self
              forKeyPath:@"notesToCheckIfContained"];

    [self removeObserver:self
              forKeyPath:@"searchScope"];
    
    [self removeObserver:self
              forKeyPath:@"showRecentNotesCategory"];

    [self removeObserver:self
              forKeyPath:@"showNoCategory"];

//    [self removeObserver:self
//              forKeyPath:@"selection"];
 
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)awakeFromNib
{

    @synchronized(self) {
        
        if (!_awaken) {
            
            // init drag operation mask
            [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
            // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
            [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSFilenamesPboardType]];

        }
        
    }
    
    // be sure to call super
    [super awakeFromNib];

}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    

    if (context == KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED) {
        
        [self notesToCheckChanged];
        
    } else if (context == KVO_CONTEXT_SEARCH_SCOPE_CHANGED) {
        
        [self searchScopeChanged];

    } else if (context == KVO_CONTEXT_FILTER_CHANGED) {
        
        [self filterChanged];

//    } else if (context == KVO_CONTEXT_SELECTION_CHANGED) {
//        
//        if (self.restoreSelection) {
//            if ([self.selectedObjects isEqualToArray:@[self.allNotesCategory]]) {
////                [self selectObjects:self.lastSelectedObjects scrollingToSelection:NO];
//                self.restoreSelection = NO;
//                self.lastSelectedObjects = nil;
//            }
//        }
        
    } else {
        
        // check for special categories in selection
        for (NPCategory *category in self.selectedObjects) {
            if ([category isKindOfClass:[NPFetchedNotesCategory class]]) {
                // we're going to fetch this one, so make sure we're up to date
                NSError * __autoreleasing error;
                
                // we're about to query the store, so make sure it's up to date
                if ([self.managedObjectContext hasChanges]) {
                    [self.managedObjectContext processPendingChanges];
                    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
                        if (![self.managedObjectContext save:&error]) {
                            NSLog(@"save failed in categories controller: %@\n%@", error.localizedDescription, error.localizedFailureReason);
                            
                        }
                    }
                    // we're done
                    break;
                }
            }
        }
        
        if ([keyPath isEqualToString:@"categoryName"]) {
            if ([object isRefreshing]) {
                // we're dealing with a calculated category being refreshed, ignore the notification
            } else {
                // categoryName has been changed, set a proper undo title
                NSUndoManager *undoManager = self.managedObjectContext.undoManager;
                if (![undoManager isUndoing]) {
                    [undoManager setActionName:NSLocalizedString(@"Change Category Name", @"Undo Change Category Name")];
                }
                // categoryName change will affect sort, we want to restore the selection
                self.restoreSelection = YES;
            }
        }
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }

}

- (void)prepareContent
{

    // disable undo
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];

    // check for the existence of the default "All Notes" fetched category
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kAllNotesCategoryIdentifier]];
    
    NSError *error;
    NSArray *fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        // "All Notes" fetched category not found, must create it and store it into our property
        self.allNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                             inManagedObjectContext:self.managedObjectContext];
       
        // set the identifier
        self.allNotesCategory.categoryID = kAllNotesCategoryIdentifier;
        
        // this will be overridden by Calculated Category subclass for localization, so use only english name here
        self.allNotesCategory.categoryName = @"All Notes";
        
    } else {
        // "All Notes" fetched category found, just store it into our property
        self.allNotesCategory = fetchResult[0];
        
    }
    
    // check for the existence of the default "Recent Notes" fetched category
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kRecentNotesCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        // "Recent Notes" fetched category not found, must create it and store it into our property
        self.recentNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                                    inManagedObjectContext:self.managedObjectContext];
        // set the identifier
        self.recentNotesCategory.categoryID = kRecentNotesCategoryIdentifier;

        // this will be overridden by Calculated Category subclass for localization, so use only english name here
        self.recentNotesCategory.categoryName = @"Recent Notes";
        
        // the predicate to be used to fetch the related notes
        self.recentNotesCategory.predicate = [NSPredicate predicateWithFormat:@"noteModified >= $dateBeforeNow"];
        
    } else {
        // "Recent Notes" fetched category found, just store it into our property
        self.recentNotesCategory = fetchResult[0];
        
    }
    
    // check for the existence of the default "No Category" fetched category
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kNoCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        // "No Category" fetched category not found, must create it and store it into our property
        self.noCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                                    inManagedObjectContext:self.managedObjectContext];
        // set the identifier
        self.noCategory.categoryID = kNoCategoryIdentifier;

        // this will be overridden by Calculated Category subclass for localization, so use only english name here
        self.noCategory.categoryName = @"No Category";
        
        // we accomplish this with a subquery
        self.noCategory.predicate = [NSPredicate predicateWithFormat:@"SUBQUERY(categories, $var, $var.categoryID = nil).@count = 0"];
        
    } else {
        // "No Category" fetched category found, just store it into our property
        self.noCategory = fetchResult[0];
       
    }

    // enable the undo
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];

    // set up the fetch for the controller content
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"Category"];
    // include subentities since we want to retrieve FetchedNotesCategory subclasses
    [fetchRequest setIncludesSubentities:YES];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    // set the content to a mutable copy of the fetched array
    [self setContent:[fetchResult mutableCopy]];

    // sort the results by custom position (not yet implemented) and category name
    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];
    
}

- (void)rearrangeObjects
{

    // static flag to avoid recursive calling
    static BOOL rearrangingObjects = NO;
    
    if (!rearrangingObjects) {
        // we're not rearranging yet, set the flag
        rearrangingObjects = YES;
 
        // selection persistence when rearranging objects
        NSArray *selectedObjects = nil;
        
        if (self.restoreSelection) {
            // selection persistence required, store previous selected objects
            selectedObjects = self.selectedObjects;
        }
        
        // let super do its job
        [super rearrangeObjects];
        
        if (self.restoreSelection) {
            // selection persistence required, select previously selected objects
            [self selectObjects:selectedObjects scrollingToSelection:NO];
            // clear the persistence flag
            self.restoreSelection = NO;
        }

        // we're done, clear the recursion flag
        rearrangingObjects = NO;
        
    }
    
}

// binding tweak
- (id)selection
{
    
    if (self.searchScope == searchScopeAll) {
        // the search scope is all the stored notes, ignore the actual selection and pass a custom proxy representing the "All Notes" category
        return [[NPControllerObjectProxy alloc] initWithManagedObject:self.allNotesCategory];
        
    }
    
    return [super selection];
    
}

#pragma mark events handling

- (void)contextChanged:(NSNotification *)notification
{
    
    if ([self managedObjectContext] != [notification object]) {
        // not interested - weird we get here since we're registered observers only of our context
        return;
    }
    // we're interested only in Note change
    Class interestingClass = [NPNote class];
    NSSet *interestingObjects = [NSSet set];
    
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
        
        if ([self isCalculatedCategory:category]) {
            // fetched notes categories need to be refreshed
            [category refresh];
//            [self.managedObjectContext refreshObject:category mergeChanges:YES];
            
        }
        
    }
    
}

- (void)notesToCheckChanged
{
    
    [self.tableView enumerateAvailableRowViewsUsingBlock:^(NSTableRowView *rowView, NSInteger row) {
        // scans the tableView rows
        if (row > 0) {
            // ignore row 0 since it represents all notes
            // get our custom table row view
            NPCategoriesTableRowView *myRowView = (NPCategoriesTableRowView *)rowView;
            // init var
            BOOL hilite = NO;
            
            if (self.notesToCheckIfContained) {
                // some notes to check
                if (![self.selectionIndexes containsIndex:row]) {
                    // this row is not selected already, get corresponding category
                    NPCategory *category = self.arrangedObjects[row];
                    // check if all wanted notes are contained in it
                    hilite = [category.notes.allObjects containsObjects:self.notesToCheckIfContained];
                }
            }
            
            if (myRowView.hilite != hilite) {
                // update interface
                myRowView.hilite = hilite;
            }
        }
    }];

}

- (void)searchScopeChanged
{
    
    // just refresh the bound notes
    [self triggerSelectionObserving];

}

- (void)triggerSelectionObserving
{
    
    // force category selection change to update our content
    [self willChangeValueForKey:@"selection"];
    [self didChangeValueForKey:@"selection"];
  
}

- (void)filterChanged
{
    
    // init an empty array
    NSMutableArray *subPredicates = [NSMutableArray arrayWithCapacity:2];
    
    if (!self.showRecentNotesCategory) {
        // we don't want to see the "Recent Notes" category, filter it out in a subPredicate
        [subPredicates addObject:[NSPredicate predicateWithFormat:@"categoryID != %@", kRecentNotesCategoryIdentifier]];
    }
    
    if (!self.showNoCategory) {
        // we don't want to see the "No Category" category, filter it out in a subPredicate
        [subPredicates addObject:[NSPredicate predicateWithFormat:@"categoryID != %@", kNoCategoryIdentifier]];
    }
    
    // update our filter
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
    // don't understand why this action is not automatically registered by the framework
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(removeCategories:deletingLinkedNotes:)
                                                            object:categories];
    // add the categories to the array
    [self addObjects:categories];
    
}

- (void)complainForAttemptingDefaultCategoriesDeletion:(NSArray *)categories
{

    // get an array of default categories contained in passed array
    NSArray *defaultCategories = [self builtInCategoriesInCategories:categories];
    
    if (defaultCategories.count == categories.count) {
        
        // got only default categories, complain with a beep
        NSBeep();
        
    } else {
        // can't delete default categories, ask user if he wants to delete the other selected ones
        NSString *message;
        if (defaultCategories.count == 1) {
            message = [NSString stringWithFormat:NSLocalizedString(@"Cannot delete the default category “%@”.\r Do you want to delete the other selected categories?",@"Cannot Delete Default Category Message"), [defaultCategories componentsJoinedByString:@", "]];
        } else {
            message = [NSString stringWithFormat:NSLocalizedString(@"Cannot delete these default categories: %@.\r Do you want to delete the other selected categories?",@"Cannot Delete Default Categories Message"), [defaultCategories componentsJoinedByString:@", "]];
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
    
    // look for default categories among passed categories
    NSArray *defaultCategories = [self builtInCategoriesInCategories:categories];
    
    if (defaultCategories.count > 0) {
        // can't delete some of the passed categories, tell it to the user and bail out
        [self complainForAttemptingDefaultCategoriesDeletion:categories];
        
        return;
        
    }
    
    if (deleteLinkedNotes) {
        // we are requested to delete from the store all notes lined to passed categories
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
    // don't understand why this action is not automatically registered by the framework
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(addCategories:)
                                                           object:categories];
    // remove the categories from the array
    [self removeObjects:categories];
    
}

- (NPCategory *)newCategoryWithName:(NSString *)name
{
    
	// Create new category
	NPCategory *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                            inManagedObjectContext:self.managedObjectContext];
    
    // assign the name to the category
    newCategory.categoryName = name;
	
	// add new object to controller, will be selected as set in IB
    self.selectsInsertedObjects = NO;
    [self addCategories:@[newCategory]];
    self.selectsInsertedObjects = YES;
    
    return newCategory;
    
}

- (NPCategory *)newCategory{
    
    // set a default name for the new category
    NSString *categoryName = NSLocalizedString(@"New Category", @"New Category Name");
    
	// Create new category
	NPCategory *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                          inManagedObjectContext:self.managedObjectContext];
    
    // assign the name to the category
    newCategory.categoryName = categoryName;
	
	// add new object to controller, will be selected as set in IB
    [self addCategories:@[newCategory]];
    
    return newCategory;
    
}

- (void)attemptCategoriesDeletion:(NSArray *)categories
{
   
    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = (flags == NSAlternateKeyMask);
    
	if (optionPressed) {
		// option key pressed so don't bother with the dialog
		[self removeCategories:categories deletingLinkedNotes:NO];
        
	} else {
        
        // check for default categories in the passed array
        NSArray *defaultCategories = [self builtInCategoriesInCategories:categories];
        
        if (defaultCategories.count > 0) {
            // some default categories found, they can't be deleted so tell it to the user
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
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:nil
                              alertStyle:NSInformationalAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete")]
                  suppressionButtonTitle:NSLocalizedString(@"Delete also all contained notes", @"Delete also all contained notes")
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                   // do it
                                   [self removeCategories:categories deletingLinkedNotes:suppress];
                                   
                               }
                                onCancel:^{
                                    // do nothing
                                }];
		
	}

}

- (BOOL)isBuiltInCategory:(NPCategory *)category
{
    
    return [category isBuiltInCategory];
    
}

- (BOOL)isBuiltInCategoryAtIndex:(NSInteger)index
{
    
    if ([self.arrangedObjects indexValid:index]) {
        return [self isBuiltInCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (BOOL)isCalculatedCategory:(NPCategory *)category
{
    
    return [category isFetchedNotesCategory];
    
}

- (BOOL)isCalculatedCategoryAtIndex:(NSInteger)index
{
    
    if ([self.arrangedObjects indexValid:index]) {
        return [self isCalculatedCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (BOOL)isUserCategory:(NPCategory *)category
{
    
    return [category isUserCategory];
    
}

- (BOOL)isUserCategoryAtIndex:(NSInteger)index
{
    
    if ([self.arrangedObjects indexValid:index]) {
        return [self isUserCategory:self.arrangedObjects[index]];
    }
    
    return NO;
    
}

- (BOOL)isPlainCategory:(NPCategory *)category
{
    
    return [category isPlainCategory];
    
}

- (BOOL)isPlainCategoryAtIndex:(NSInteger)index
{
    
    if ([self.arrangedObjects indexValid:index]) {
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
        return [self isCalculatedCategory:obj];
    }];
    
    return categoriesSet.allObjects;
    
}

- (NSArray *)builtInCategoriesInCategories:(NSArray *)categories
{
    
    NSSet *categoriesSet = [NSSet setWithArray:[self calculatedCategoriesInCategories:categories]];
    categoriesSet = [categoriesSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [self isBuiltInCategory:obj];
    }];
    
    return categoriesSet.allObjects;
    
}

#pragma mark - import handling

- (void)importNotes:(NSArray *)notes intoCategories:(NSArray *)categories
{
    
    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotes:intoCategories:completionHandler:)]) {
        // tell the delegate
        [self.delegate tableArrayController:self
                                importNotes:notes
                             intoCategories:categories
                          completionHandler:NULL];
    } else {
        // do it ourselves
        // add them to the store and link category
        // iterate dragged notes
        for (NPNote *note in notes) {
            // copy the note into our store
            [self noteWithNote:note forCategories:categories];
        }
    }

}

- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
{
	
    // we don't know how to handle this, leave it to the delegate
    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotesAtURLs:intoCategories:completionHandler:)]) {
        [self.delegate tableArrayController:self
                          importNotesAtURLs:URLs
                             intoCategories:categories
                          completionHandler:NULL];
    }
    
}

- (void)importCategoriesAtURLS:(NSArray *)URLs
{
    
    // disable undo when importing
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    
    for (NSURL *folderURL in URLs) {
        // assume we got only valid folders from caller
        // create a new category
        NPCategory *category = [self newCategory];
        // assign it the same name as the importd folder
        category.categoryName = [[folderURL path] lastPathComponent];
        
        NSError __autoreleasing *error = nil;
        if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
            // save the context
            [self.managedObjectContext save:&error];
        }
        
        if (!error) {
            // import the text files contained in the folder
            [self importNotesAtURLs:@[folderURL] intoCategories:@[category]];
        } else {
            NSLog(@"error saving context %@", error.localizedDescription);
        }
        
    }
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
}

- (NPNote *)noteWithNote:(NPNote *)note forCategories:(NSArray *)categories;
{
    
    // call the class method of NPNote to get a note duplicate
    return [NPNote noteWithNote:note
         inManagedObjectContext:self.managedObjectContext
                  forCategories:[NSSet setWithArray:categories]];
	
}

#pragma mark - export handling

- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
             exportedFoldersNames:(NSMutableArray *)exportedFoldersNames
{
    
    for (NPCategory *category in categoriesToExport) {

        NSString *categoryFolderName = [self exportNotesInCategory:category toURL:categoryURL];
        
        if (categoryFolderName) {
            // add the name to the array passed by reference
            [exportedFoldersNames addObject:categoryFolderName];
        }
        
    }
    
}

- (NSString *)exportNotesInCategory:(NPCategory *)category
                              toURL:(NSURL *)categoryURL
{

    // init folder name var
    NSString *categoryFolderName = nil;
    
    // init an URL for the new folder
    NSURL *exportedCategoryURL = nil;
    // get the file manager
    NSFileManager *fileManager = [[NSFileManager alloc] init];

    // init a bool to be filled by reference
//    BOOL isDirectory = NO;

//    if ([fileManager fileExistsAtPath:categoryURL.path isDirectory:&isDirectory] && isDirectory) {
//        // the passed URL points to a valid existing folder - check removed since the createDirectoryAtURL will gracefully handle the creation of intermediate folders if they don't exist
    
    // get an unique name for the folder
    categoryFolderName = [fileManager uniqueFileName:category.categoryName forPath:categoryURL.path];
    
    // build an URL for the folder
    exportedCategoryURL = [NSURL fileURLWithPath:[categoryURL.path stringByAppendingPathComponent:categoryFolderName]];
    
    // create the folder
    NSError * __autoreleasing error;
    if ([fileManager createDirectoryAtURL:exportedCategoryURL
              withIntermediateDirectories:YES
                               attributes:nil
                                    error:&error]) {
        // create a text file for each related note
        [self exportNotes:category.notes.allObjects
                    toURL:exportedCategoryURL
       exportedFilesNames:nil];
        
    } else {
        
        NSLog(@"Couldn't create folder “%@” for export, error: %@", categoryFolderName, error.localizedDescription);
        
    }
    
//    }
    
    // return the name of the created folder
    return categoryFolderName;

}

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
    
    // we don't want to do that, leave it to the delegate
    if ([self.delegate respondsToSelector:@selector(tableArrayController:exportNotes:toURL:exportedFilesNames:)]) {
        [self.delegate tableArrayController:self
                                exportNotes:notesToExport
                                      toURL:noteURL
                         exportedFilesNames:exportedFilesNames];
    }
    
}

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

#pragma mark - Table View Datasource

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
        
        // init drag operation as link
        NSDragOperation dragOperation = NSDragOperationLink;
        // init accept drop flag to YES
        BOOL acceptDrop = YES;
        // init drop from a different document flag to NO
        BOOL dropFromOtherDocument = NO;
        // init drop from a category list to NO
        BOOL dropFromCategories = NO;
        
        if (sourceController.managedObjectContext != self.managedObjectContext) {
            // source comes from another document, set the flag
            dropFromOtherDocument = YES;
            // check if source is a category list and set the flag accordingly
            dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
            // set the operation to copy
            dragOperation = NSDragOperationCopy;
        }
        
        if (dropFromOtherDocument) {
            // source is a different document
            if ([self isCalculatedCategoryAtIndex:row]) {
                // drop is on a calculated category
                if (self.arrangedObjects[row] != self.allNotesCategory) {
                    // only the All Notes calculated category is allowed to accept drop from a different document
                    acceptDrop = NO;
                }
            }
        } else {
            // source is our own document
            if ([self.selectionIndexes containsIndex:row]
                || [self isCalculatedCategoryAtIndex:row]) {
                // can't drop on a currently selected or any calculated category if source is our own document
                acceptDrop = NO;
            }
        }
        
        if (acceptDrop) {
            // we're still accepting drop
            if (dropFromCategories) {
                if (operation == NSTableViewDropAbove) {
                    // don't support ordering yet, accept it on the whole list
                    [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                }
            } else {
                // don't allow drop above operations for notes, always force a drop on
                [aTableView setDropRow:row dropOperation:NSTableViewDropOn];
            }
            
            // ready to return the wanted operation
            return dragOperation;
            
        }
        
    } else {
        // should be files
        
        // init the accept drop flag to YES
        BOOL acceptDrop = YES;
        
        // make sure we're dropping on a plain category or on the all notes placeholder
        if ([self isCalculatedCategoryAtIndex:row]) {
            if (self.arrangedObjects[row] != self.allNotesCategory) {
                // don't accept drop on calculated folders other than allNotesCategory
                acceptDrop = NO;
            }
        }
        
        if (acceptDrop) {
            // check for files using Filenames pasteboard type, using URL pasteboard type will get only 1 item
            NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
            
            // get them into a set to be filtered
            NSSet *filePathsSet = [NSSet setWithArray:filePaths];
            filePathsSet = [filePathsSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
                
                // check for aliases
                NSNumber __autoreleasing *value = nil;
                
                if ([[NSURL fileURLWithPath:obj] getResourceValue:&value
                                                           forKey:NSURLIsAliasFileKey
                                                            error:nil]) {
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
                        // accept only folders on the whole list
                        [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                        
                        // return the copy operation
                        return NSDragOperationCopy;
                        
                    }
                    
                } else {
                    
                    // return the copy operation
                    return NSDragOperationCopy;
                    
                }
                
            }

        }
        
        
    }
 	
    // if we reach here, drop is not accepted
	return NSDragOperationNone;
    
}

- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
    
    // get the data for the row index type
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
        
        // Init a string for undo handling
        NSString *actionName;
        
        if (dropFromOtherDocument) {
            // drop is from a different document
            BOOL dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
            if (dropFromCategories) {
                // incoming categories
                if (row < 0) {
                    // destination is the list as a whole, add the dragged categories and fill them with their note contents
                    for (NPCategory *category in draggedObjects) {
                        // create a new category
                        NPCategory *newCategory = [self newCategory];
                        // name it same as the dragged one
                        newCategory.categoryName = category.categoryName;
                        
                        // import the note contents
                        [self importNotes:category.notes.allObjects
                           intoCategories:@[newCategory]];

                        // handle the undo title
                        if (draggedObjects.count == 1) {
                            actionName = NSLocalizedString(@"Copy Category", @"Copy Category Undo");
                        } else {
                            actionName = NSLocalizedString(@"Copy Categories", @"Copy Categories Undo");
                        }

                    }
                    
                } else {
                    // destination is a category, add categories contents as notes
                    
                    for (NPCategory *category in draggedObjects) {
                        
                        // import the note contents of the dragged category and link them to the dropped-on category
                        [self importNotes:category.notes.allObjects
                           intoCategories:@[self.arrangedObjects[row]]];
                        
                        // handle the undo title
                        if (draggedObjects.count == 1) {
                            actionName = NSLocalizedString(@"Copy Category Contents", @"Copy Category Contents Undo");
                        } else {
                            actionName = NSLocalizedString(@"Copy Categories Contents", @"Copy Categories Contents Undo");
                        }
                        
                    }

                }
                
            } else {
                // incoming notes
                // import them into the store and link them to the dropped-on category
                [self importNotes:draggedObjects
                   intoCategories:@[self.arrangedObjects[row]]];
                
                // handle the undo title
                if (draggedObjects.count == 1) {
                    actionName = NSLocalizedString(@"Copy Note into Category", @"Copy Note into Category Undo");
                } else {
                    actionName = NSLocalizedString(@"Copy Notes into Category", @"Copy Notes into Category Undo");
                }

            }
            
        } else {
            // drop is from our own document, must be note objects
            // link them to the dropped-on category
            [self.arrangedObjects[row] addNotes:[NSSet setWithArray:draggedObjects]];
            
            // handle the undo title
            if (draggedObjects.count == 1) {
                actionName = NSLocalizedString(@"Add Note to Category", @"Add Note to Category Undo");
            } else {
                actionName = NSLocalizedString(@"Add Notes to Category", @"Add Notes to Category Undo");
            }
            
       }

        // assign the undo title
        [self.managedObjectContext.undoManager setActionName:actionName];

        // we're done
		return YES;
		
	}
	
    // no row index data, check for files
    NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
        
        if (row < 0) {
            // dropped on the whole list, add folders as categories and their contents as notes
            [self importCategoriesAtURLS:URLs];
            
        } else {
            
            // dropped on a category row, import files and folder contents as notes
            
            // init array of category objects to be linked as nil, this is equivalent to a drop on the All Notes category
            NSArray *categories = nil;
            if ([self isPlainCategoryAtIndex:row]) {
                // if it's a plain category, add it to the array of category objects to be linked
                categories = @[self.arrangedObjects[row]];
            }
            
            // do the import
            [self importNotesAtURLs:URLs
                     intoCategories:categories];

        }
		
        // we're done
		return YES;
		
	}

    // if we reach here, then no valid data were found and drop was not accepted
	return NO;
    
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
	
    // declare valid types for our drag
	[pboard declareTypes:@[kRowIndexesDataType, NSFilesPromisePboardType, NSStringPboardType] owner:nil];
    
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
	[pboard setData:data forType:kRowIndexesDataType];
    
	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
					forType:NSFilesPromisePboardType];
    
    // add also comma separated string representation
    NSArray *categoriesArray = [self.arrangedObjects objectsAtIndexes:rowIndexes];
    NSArray *categoryNamesArray = [categoriesArray valueForKey:@"categoryName"];
    NSString *categoryNames = [categoryNamesArray componentsJoinedByString:@","];
    
    [pboard setString:categoryNames forType:NSStringPboardType];
	
	return YES;
    
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
{
	
	NSMutableArray *exportedFoldersNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
	
    // time to create the promised folders and their contents
	[self exportNotesInCategories:[self.arrangedObjects objectsAtIndexes:indexSet]
                            toURL:dropDestination
             exportedFoldersNames:exportedFoldersNames];
	
    // return the names of the created folders
	return exportedFoldersNames;
	
}

#pragma mark - public methods

- (void)newCategoryEditingName:(BOOL)editName;
{
    
    // group the undo
    [self.managedObjectContext.undoManager beginUndoGrouping];
    
    // create the new category
    [self newCategory];
    
    [self.managedObjectContext.undoManager endUndoGrouping];

	if (editName) {
		// edit the newly added category name
        [self.tableView editColumn:0
                               row:self.selectionIndex
                         withEvent:nil
                            select:YES];
	}

}

- (BOOL)plainCategorySelected
{
    
    // get an array of calculated categories among selection
    NSArray *calculatedCategories = [self calculatedCategoriesInCategories:self.selectedObjects];
    
    // return YES only if no calculated categories were found
    return (calculatedCategories.count == 0);
    
}

- (BOOL)plainCategoryClicked
{
    
    // get the clicked row index
    NSInteger clickedRow = [self clickedRow];
    
    if ([self.arrangedObjects indexValid:clickedRow]) {
        
        // get the category object at the clicked row index
        NPCategory *category = self.arrangedObjects[clickedRow];
        
        // return YES if it is a plain category
        return [self isPlainCategory:category];
        
    }
    
    return NO;
    
}

- (BOOL)userCategorySelected
{

    // get an array of built-in categories among selection
    NSArray *builtInCategories = [self builtInCategoriesInCategories:self.selectedObjects];

    // return YES only if no built-in categories were found
    return (builtInCategories.count == 0);
    
}

- (BOOL)userCategoryClicked
{
    
    // get the clicked row index
    NSInteger clickedRow = [self clickedRow];
    
    if ([self.arrangedObjects indexValid:clickedRow]) {
        
        // get the category object at the clicked row index
        NPCategory *category = self.arrangedObjects[clickedRow];
        
        // return YES if it is an user category
        return [self isUserCategory:category];

    }
    
    return NO;
    
}

- (NSArray *)plainCategories
{
    
    return [self plainCategoriesInCategories:self.arrangedObjects];
    
}

- (NSString *)categoryNames:(NSArray *)categories
{
  
    // get an array of user categories among those in the passed array
    NSArray *userCategories = [self userCategoriesInCategories:categories];
    // init an array to hold the names
    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:userCategories.count];
    
    for (NPCategory *category in userCategories) {
        // format the category name between smart quotes
        [categoryNames addObject:[NSString stringWithFormat:@"“%@”", category.categoryName]];;
    }
    
    // return the names as comma separated string
    return [categoryNames componentsJoinedByString:@", "];

}

- (NSString *)selectedCategoryNames
{
    
    return [self categoryNames:self.selectedObjects];
    
}

- (NSArray *)selectedPlainCategories
{
    
    return [self plainCategoriesInCategories:self.selectedObjects];
    
}

- (NSArray *)selectedUserCategories
{
    
    return [self userCategoriesInCategories:self.selectedObjects];
    
}

#pragma mark - Actions

- (void)deleteSelection:(id)sender
{
    
    // call private method asking user how to handle deletion
    [self attemptCategoriesDeletion:self.selectedObjects];
    
    return;

}

- (void)deleteClicked:(id)sender
{
    
    if (![self canRemove]) {
        
        NSBeep();
        
    } else {
        
        NSInteger clickedRow = [self clickedRow];
        
        if ([self.arrangedObjects indexValid:clickedRow]) {
            
            // call private method asking user how to handle deletion
           [self attemptCategoriesDeletion:@[self.arrangedObjects[clickedRow]]];
            
        }
        
    }
    
}

#pragma mark Menu Delegate
// we're the delegate of our contextual menu, this breaks the MVC paradigm since the target of the menu actions is the Main window controller but it's handy to have separate menu delegation handling so to avoid checking which menu is calling delegate methods in Main window controller.
- (void)menuNeedsUpdate:(NSMenu *)menu {
	
	NSInteger clickedRow = [self clickedRow];
	
	NSIndexSet *selectedRows = [self selectionIndexes];
	NSMenuItem *item = nil;
	
	if ([selectedRows containsIndex:clickedRow]) {
		item = [menu itemWithTag:kCategoriesListContextMenuDeleteTag];
		[item setTitle:NSLocalizedString(@"Delete Selected Categories…", @"Delete Selected Categories Menu")];
		[item setAction:@selector(deleteSelectedCategories:)];
		
	} else {
		item = [menu itemWithTag:kCategoriesListContextMenuDeleteTag];
		[item setTitle:NSLocalizedString(@"Delete Category…", @"Delete Category Menu")];
		[item setAction:@selector(deleteClickedCategory:)];
	}
	
}


#pragma mark - Token Field delegate

- (NSString *)tokenField:(NSTokenField *)tokenField displayStringForRepresentedObject:(id)representedObject
{
    
    if ([representedObject respondsToSelector:@selector(categoryName)]) {
        
        NSString *mark = @"";
        
        if ([self.selectedObjects containsObject:representedObject]) {
            mark = @"◆ ";
        }
        
        return [NSString stringWithFormat:@"%@%@", mark, [representedObject categoryName]];
        
    }
    
    return representedObject;
    
}

- (NSArray *)tokenField:(NSTokenField *)tokenField
completionsForSubstring:(NSString *)substring
           indexOfToken:(NSInteger)tokenIndex
    indexOfSelectedItem:(NSInteger *)selectedIndex
{
    
    NSArray *objects = [self plainCategories];
    
    objects = [objects filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName BEGINSWITH[cd] %@", substring]];
    
    return [objects valueForKey:@"categoryName"];
    
}

- (NSString *)tokenField:(NSTokenField *)tokenField editingStringForRepresentedObject:(id)representedObject
{
    
    return nil;
    
}

- (id)tokenField:(NSTokenField *)tokenField representedObjectForEditingString:(NSString *)editingString
{
    
    id representedObject = nil;
    
    NSArray *objects = [self plainCategories];

    objects = [self.arrangedObjects filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", editingString]];
    
    if (objects.count > 0) {
        
        representedObject = objects[0];
        
    } else {
        
        if (!self.addCategoryPopoverViewController) {
            self.addCategoryPopoverViewController = [[NPAddCategoryPopoverViewController alloc] init];
            self.addCategoryPopoverViewController.delegate = self;
        }
        
        if (![self.addCategoryPopoverViewController popoverVisible]) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                [self.addCategoryPopoverViewController showPopoverForCategoryDictionary:@{@"categoryName": editingString}
                                                                               fromView:tokenField
                                                                                inFrame:tokenField.bounds
                                                                            contextInfo:@{@"tokenField": tokenField}];
                
//                [self.addCategoryPopover setupWithDictionary:@{@"categoryName": editingString}];
//                
//                [self.addCategoryPopover showRelativeToRect:tokenField.bounds
//                                                     ofView:tokenField
//                                              preferredEdge:NSMinYEdge];
                
            });
            
        }
        
    }
    
    return representedObject;

}

- (BOOL)tokenField:(NSTokenField *)tokenField hasMenuForRepresentedObject:(id)representedObject
{
    
    return [representedObject isKindOfClass:[NPCategory class]];
    
}

- (NSMenu *)tokenField:(NSTokenField *)tokenField menuForRepresentedObject:(id)representedObject
{
    
    NSMenu *menu = [[NSMenu alloc] init];
    NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Select Tag", @"Select Tag")
                                                      action:@selector(selectTag:)
                                               keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Tag…", @"Edit Tag…")
                                                      action:@selector(editTag:)
                                               keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Remove Tag", @"Remove Tag")
                                          action:@selector(removeTag:)
                                   keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];

    return menu;
    
}

- (NSArray *)tokenField:(NSTokenField *)tokenField readFromPasteboard:(NSPasteboard *)pboard
{
    
    NSString *objectsString = [pboard stringForType:NSStringPboardType];
    
    if (objectsString) {
        
        NSArray *stringsArray = [objectsString componentsSeparatedByString:@","];
        
        __block NSMutableArray *representedObjects = [NSMutableArray arrayWithCapacity:stringsArray.count];
        
        [stringsArray enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
            
            NSArray *objects = [self.arrangedObjects filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", obj]];
            
            if (objects.count > 0) {
                [representedObjects addObject:objects[0]];
            }
            
        }];
        
        if (representedObjects.count > 0) {
            
            return representedObjects;
            
        }

    }

    return nil;
    
}

#pragma mark - AddCategoryPopover View delegate

- (void)addCategoryPopoverViewControllerDidClose:(NPAddCategoryPopoverViewController *)controller
                                     contextInfo:(NSDictionary *)contextInfo
{

    NSTokenField *tokenField = contextInfo[@"tokenField"];
    NSArray *objectValue = [tokenField objectValue];

    objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", controller.categoryDictionary[@"categoryName"]]];

    if (controller.canceled) {
        
//        objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", controller.categoryDictionary[@"categoryName"]]];
        
    } else {
        
        // set undo name for the action
        [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];

        NPCategory *category = [self newCategoryWithName:controller.categoryDictionary[@"categoryName"]];

        // binding does not triggers when setting the object value of the token field
        // workaround to set the binding manually here:
        // -- disabled -- using observation in note window controller instead
//        NSDictionary *bindingInfo = [tokenField infoForBinding:NSValueBinding];
//        id observedObject = bindingInfo[NSObservedObjectKey];
//        NSString *key = [bindingInfo[NSObservedKeyPathKey] stringByDeletingPathExtension];
//        
//        NPNote *note = [observedObject valueForKey:key];
//        
//        [category addNotesObject:note];
        
        objectValue = [objectValue arrayByAddingObject:category];
        
    }
    
    [tokenField setObjectValue:objectValue];

    // force the insertion point after the added token
    [tokenField.window makeFirstResponder:tokenField];
	NSText *fieldEditor = [tokenField currentEditor];
	[fieldEditor setSelectedRange:NSMakeRange([[fieldEditor string] length], 0)];

    // kill our add category view controller
    self.addCategoryPopoverViewController = nil;
    
}

//- (void)addCategoryPopoverViewController:(NPAddCategoryPopoverViewController *)controller
//               addCategoryWithDictionary:(NSDictionary *)categoryDictionary
//                             contextInfo:(NSDictionary *)contextInfo{
//    
//    // the image view controller has edited an image and is passing its attachment index in the contextInfo dictionary
//    [self setImage:image
//    forCellAtIndex:[contextInfo[@"charIndex"] integerValue]];
//    
//}

@end
