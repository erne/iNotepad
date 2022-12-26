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
//#import "NPTableRowPasteboardItem.h"
#import "NPDocumentController.h"
#import "NPMainWindowController.h"
#import "NPSourceListRowView.h"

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
                              toURL:(NSURL *)categoryURL
               createCategoryFolder:(BOOL)createCategoryFolder;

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
 The popover controller to handle category creation from the tags token field.
 */
@property (strong, nonatomic) NPAddCategoryPopoverViewController *addCategoryPopoverViewController;

// drop helper methods
/*!
 Private method to handle drop of row indexes coming from inside our app.
 @param rowIndexes
 The indexes of dragged objects.
 @param dragSource
 The drag source, typically one of our table array controllers.
 @param atRow
 The row that is destination of the drop.
 @param dropOperation
 The drop operation.
 */
- (BOOL)acceptDroppedIndexes:(NSIndexSet *)rowIndexes
                  fromSource:(id)dragSource
                       atRow:(NSInteger)row
               dropOperation:(NSTableViewDropOperation)operation;

/*!
 Private method to handle drop of row indexes coming from another document of our app.
 @param rowIndexes
 The indexes of dragged objects.
 @param fromSourceController
 One of our table array controllers.
 @param atRow
 The row that is destination of the drop.
 @param dropOperation
 The drop operation.
 */
- (void)droppedExternalIndexes:(NSIndexSet *)rowIndexes
          fromSourceController:(NPTableManagedObjectsArrayController *)sourceController
                         atRow:(NSInteger)row
                 dropOperation:(NSTableViewDropOperation)operation;

/*!
 Private method to handle drop of row indexes coming from our own document.
 @param rowIndexes
 The indexes of dragged objects.
@param fromSourceController
 One of our table array controllers.
 @param atRow
 The row that is destination of the drop.
 @param dropOperation
 The drop operation.
 */
- (void)droppedInternalIndexes:(NSIndexSet *)rowIndexes
          fromSourceController:(NPTableManagedObjectsArrayController *)sourceController
                         atRow:(NSInteger)row
                 dropOperation:(NSTableViewDropOperation)operation;

/*!
 Private method to handle drop of files or folders.
 @param filePaths
 The paths to the dropped files.
 @param atRow
 The row that is destination of the drop.
 @param dropOperation
 The drop operation.
 */
- (BOOL)acceptDroppedFiles:(NSArray<NSString *> *)filePaths
                     atRow:(NSInteger)row
             dropOperation:(NSTableViewDropOperation)operation;

/*!
 Private method to handle drop of files or folders.
 @param filePaths
 The urls to the dropped files.
 @param atRow
 The row that is destination of the drop.
 @param dropOperation
 The drop operation.
 */
- (BOOL)acceptDroppedUrls:(NSArray<NSURL *> *)fileUrls
                     atRow:(NSInteger)row
             dropOperation:(NSTableViewDropOperation)operation;

///*!
// Method to check if Category creation limit for unregistered app has been reached.
// @param categoriesToAdd
// The number of categories user wants to add.
// @param showWarning
// Flag whether a warning should be displayed.
// */
//- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning;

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
            
            // setup findbar
//            self.tableScrollView.findBarView = self.bottomBarView;
//            self.tableScrollView.findBarVisible = YES;
            
            // setup for vibrancy
//            Class vibrantClass = NSClassFromString(@"NSVisualEffectView");
//            if (vibrantClass)
//            {
//                NSVisualEffectView *vibrant = [[vibrantClass alloc] initWithFrame:self.bottomBarView.bounds];
//                [vibrant setBlendingMode:mode];
//                [self addSubview:vibrant positioned:NSWindowBelow relativeTo:nil];
//                
//            }

            
            // observe context
            [[NSNotificationCenter defaultCenter] addObserver:self
                                                     selector:@selector(contextChanged:)
                                                         name:NSManagedObjectContextObjectsDidChangeNotification
                                                       object:self.managedObjectContext];
           
            // init drag operation mask
            [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
            // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
            [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSPasteboardTypeFileURL]];

        }
        
    }
    
    // be sure to call super
    [super awakeFromNib];

}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (self.ignoreObservation) {
        return;
    }
    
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
                if ([undoManager isUndoRegistrationEnabled] && ![undoManager isUndoing]) {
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
        self.noCategory.predicate = [NSPredicate predicateWithFormat:@"SUBQUERY(categories, $var, $var.categoryID = nil).@count = 0", kDefaultCategoryIdentifier];

    } else {
        // "No Category" fetched category found, just store it into our property
        self.noCategory = fetchResult[0];
       
    }

    // set the predicate here to fix documents created with default categories but predicate did not take it into account
//    self.noCategory.predicate = [NSPredicate predicateWithFormat:@"SUBQUERY(categories, $var, ($var.categoryID = nil OR $var.categoryID = %@)).@count = 0", kDefaultCategoryIdentifier];
    
    
    // check for the existence of categories with the default "Default Category" identifier, introduced on 1.2 but not used
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"Category"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kDefaultCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count > 0) {
        for (NPCategory *category in fetchResult) {
            // remove the category ID
            category.categoryID = nil;
        }
    }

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
    
    // enable the undo
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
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
    
//    if ([self managedObjectContext] != [notification object]) {
//        // not interested - weird we get here since we're registered observers only of our context
//        return;
//    }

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
                              alertStyle:NSAlertStyleInformational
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

- (NPCategory *)newCategory{
    
    // set a default name for the new category
    NSString *categoryName = NSLocalizedString(@"New Category", @"New Category Name");
    
    // call utility method
    return [self newCategoryWithName:categoryName selectIt:YES];
    
//	// Create new category
//	NPCategory *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
//                                                          inManagedObjectContext:self.managedObjectContext];
//    
//    // assign the name to the category
//    newCategory.categoryName = categoryName;
//	
//	// add new object to controller, will be selected as set in IB
//    [self addCategories:@[newCategory]];
//    
//    return newCategory;
    
}

- (void)attemptCategoriesDeletion:(NSArray *)categories
{
    
    // ask the delegate
    if ([self.delegate respondsToSelector:@selector(tableArrayController:canDeleteObjects:)]) {
        if (![self.delegate tableArrayController:self
                                canDeleteObjects:categories]) {
            // the delegate denied the operation
            return;
        }
    }

    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);
    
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
        NSString *suppressionButtonTitle = nil;
        NSUInteger taggedNotes = 0;
        for (NPCategory *category in categories) {
            // count the notes associated with the selected tags
            taggedNotes += category.notes.count;
        }
        if (categories.count > 1) {
            // more than 1 category selected
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ categories?",@"Delete Selected Categories Message"), [self categoryNames:categories]];
            if (taggedNotes > 0) {
                // some notes are associated
                if (taggedNotes == 1) {
                    // only 1 note
                    suppressionButtonTitle = NSLocalizedString(@"Delete also the note associated with these tags", @"Delete also the note associated with these tags");
                } else {
                    // more than 1 note
                    suppressionButtonTitle = [NSString stringWithFormat:NSLocalizedString(@"Delete also all the %lu notes associated with these tags", @"Delete also all the notes associated with these tags"), (unsigned long)taggedNotes];
                }
            }
        } else {
            // only 1 category selected
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the %@ category?",@"Delete Selected Category Message"), [self categoryNames:categories]];
            if (taggedNotes > 0) {
                // some notes are associated
                if (taggedNotes == 1) {
                    // only 1 note
                    suppressionButtonTitle = NSLocalizedString(@"Delete also the note associated with this tag", @"Delete also the note associated with this tag");
                } else {
                    // more than 1 note
                    suppressionButtonTitle = [NSString stringWithFormat:NSLocalizedString(@"Delete also all the %lu notes associated with this tag", @"Delete also all the notes associated with this tag"), (unsigned long)taggedNotes];
                }
            }
        }
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:nil
                              alertStyle:NSAlertStyleInformational
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete")]
                  suppressionButtonTitle:suppressionButtonTitle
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

//- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning
//{
//    
//    if (![NPGlobalConstants isCool]) {
//        
//        if (![controller checkAddCategoryRegistrationLimit:categoriesToAdd showWarning:showWarning]) {
//            
//            return NO;
//            
//        }
//        
//    }
//    
//    return YES;
//    
//}

- (void)moveCategoriesAtIndexes:(NSIndexSet *)rowIndexes
                          atRow:(NSInteger)row
           groupMovedCategories:(BOOL)groupMovedCategories
{
    
    // temporarily disable the automatic sorting
    self.automaticallyRearrangesObjects = NO;
    
    // keep handy the count of built-in categories
    NSInteger builtInCount = [self builtInCategoriesInCategories:self.arrangedObjects].count;
    
    // get the moved categories, but only the user defined ones
    NSIndexSet *moveableIndexes = [rowIndexes indexesPassingTest:^BOOL(NSUInteger idx, BOOL * _Nonnull stop) {
        return [self isUserCategory:self.arrangedObjects[idx]];
    }];
    NSArray *categories = [self.arrangedObjects objectsAtIndexes:moveableIndexes];
//    NSLog(@"Moving %@ to row %ld", categories, (long)row);
    
    for (NPCategory *category in categories) {
        // make sure they get a new position,
        // if groupMovedCategories is YES, set that positions to identical values thus resetting the alphabetic order inside of them
        NSUInteger offset = (groupMovedCategories ? 0 : category.position.unsignedIntegerValue);
        category.position = @(NSNotFound -1 - offset);
    }
    
    // get a mutable copy of our arranged objects
    NSMutableArray *arrangedObjects = [NSMutableArray arrayWithArray:self.arrangedObjects];
    // remove the built-in ones
    [arrangedObjects removeObjectsInRange:NSMakeRange(0, builtInCount)];
    // update the row index accordingly
    NSUInteger __block rowIndex = row - builtInCount;
    // check if we're moving rows down
    [moveableIndexes enumerateIndexesUsingBlock:^(NSUInteger idx, BOOL * _Nonnull stop) {
        if (idx < row) {
            // we're moving this one down, decrement the row index
            rowIndex--;
        }
    }];
    // remove the ones we're moving
    [arrangedObjects removeObjectsInArray:categories];
    // insert the moved ones at the passed row
    NSIndexSet *indexSet = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(rowIndex, categories.count)];
    [arrangedObjects insertObjects:categories atIndexes:indexSet];
//    NSLog(@"Old Positions: %@", [arrangedObjects valueForKey:@"position"]);
    // get position ranges
    NSMutableArray *ranges = [NSMutableArray array];
    NSRange range = NSNotFoundRange;
    NSUInteger previousPosition = 0;
    for (NSUInteger i = 0; i < arrangedObjects.count; i++) {
        // get the category position
        NPCategory *category = arrangedObjects[i];
        NSUInteger position = category.position.unsignedIntegerValue;
        if (position == previousPosition) {
            // must extend the range length
            if (NSEqualRanges(range, NSNotFoundRange)) {
                // init a valid range
                range = NSMakeRange(i, 1);
            } else {
                // add length to existing range
                range.length++;
            }
        } else {
            if (!NSEqualRanges(range, NSNotFoundRange)) {
                // add range to array
                [ranges addObject:NSStringFromRange(range)];
            }
            // reset the range object
            range = NSMakeRange(i, 1);
            // update the last position
            previousPosition = position;
        }
    }
    if (!NSEqualRanges(range, NSNotFoundRange)) {
        // make sure we add last range to array
        [ranges addObject:NSStringFromRange(range)];
    }
//    NSLog(@"Ranges: %@", ranges);
    
    // set new positions
    for (NSUInteger pos = 0; pos < ranges.count; pos++) {
        NSString *rangeString = ranges[pos];
        NSRange range = NSRangeFromString(rangeString);
        for (NSUInteger i = range.location; i < NSMaxRange(range); i++) {
            NPCategory *category = arrangedObjects[i];
            category.position = @(pos);
        }
    }
//    NSLog(@"New Positions: %@", [arrangedObjects valueForKey:@"position"]);
    
    // rearrange the list
    [self rearrangeObjects];
    
    // re-enable the automatic sorting mechanism
    self.automaticallyRearrangesObjects = YES;
    
}

- (void)resetCategoriesOrder
{
    // count our category objects
    NSUInteger count = [self.arrangedObjects count];
    // count the built in ones
    NSUInteger row = [self builtInCategoriesInCategories:self.arrangedObjects].count;
    if (count == row) {
        // no category other than built-in ones, bail out
        return;
    }

    // make an index set starting at first user defined category and long to the end of the list
    NSIndexSet *indexSet = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(row, count - row)];
    //
    [self moveCategoriesAtIndexes:indexSet
                            atRow:row
             groupMovedCategories:YES];
    
}

- (void)resetSelectedCategoriesOrder
{
    
    if ([self selectionIsContiguous]) {
        // get the selection indexes
        NSMutableIndexSet *selectionIndexes = [self.selectionIndexes mutableCopy];
        // count the built in ones
        NSUInteger count = [self builtInCategoriesInCategories:self.arrangedObjects].count;
        // remove them from index set
        while (selectionIndexes.firstIndex < count) {
            [selectionIndexes removeIndex:selectionIndexes.firstIndex];
        }
        
        if (selectionIndexes.count > 0) {
            [self moveCategoriesAtIndexes:selectionIndexes
                                    atRow:selectionIndexes.firstIndex
                     groupMovedCategories:YES];

        }

    }
    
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

        NSString *categoryFolderName = [self exportNotesInCategory:category
                                                             toURL:categoryURL
                                              createCategoryFolder:YES];
        
        if (categoryFolderName) {
            // add the name to the array passed by reference
            [exportedFoldersNames addObject:categoryFolderName];
        }
        
    }
    
}

- (NSString *)exportNotesInCategory:(NPCategory *)category
               toURL:(NSURL *)categoryURL
createCategoryFolder:(BOOL)createCategoryFolder;
{

    // init folder name var
    NSString *categoryFolderName = nil;
    
    // init an URL for the new folder
    NSURL *exportedCategoryURL = categoryURL;
    // get the file manager
    NSFileManager *fileManager = [[NSFileManager alloc] init];

    // init a bool to be filled by reference
//    BOOL isDirectory = NO;

//    if ([fileManager fileExistsAtPath:categoryURL.path isDirectory:&isDirectory] && isDirectory) {
//        // the passed URL points to a valid existing folder - check removed since the createDirectoryAtURL will gracefully handle the creation of intermediate folders if they don't exist
    
    if (createCategoryFolder) {
        // get an unique name for the folder
        categoryFolderName = [fileManager uniqueFileName:category.categoryName forPath:categoryURL.path];
        // build an URL for the folder
        exportedCategoryURL = [NSURL fileURLWithPath:[categoryURL.path stringByAppendingPathComponent:categoryFolderName]];
    }
    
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

#pragma mark - Table View Delegate

//- (NSTableRowView *)tableView:(NSTableView *)tableView rowViewForRow:(NSInteger)row
//{
//    NPSourceListRowView *rowView = [tableView makeViewWithIdentifier:@"CategoryRowView" owner:nil];
//    if (!rowView) {
//        rowView = [[NPSourceListRowView alloc] init];
//    }
//    return rowView;
//}

#pragma mark - Table View Datasource

- (NSString *_Nonnull)fileType
{
    return (NSString *)kUTTypeFolder;
}

- (NSString *_Nullable)stringForRow:(NSUInteger)row
{
    if ([self.arrangedObjects indexValid:row]) {
        return [self.arrangedObjects[row] categoryName];
    } else {
        return nil;
    }
}

- (NSString *_Nonnull)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
                          fileNameForType:(NSString *)fileType
{
    NSString *categoryName = NSLocalizedString(@"Category", @"Category");
    NSString *ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:fileType];

    if ([filePromiseProvider isKindOfClass:[NPPasteboardNoteRow class]]) {
        NPPasteboardNoteRow *row = (NPPasteboardNoteRow *)filePromiseProvider;
        NPCategory *category = self.arrangedObjects[[row rowIndex].firstIndex];
        if (category) {
            // get a name for the category
            categoryName = [[category.categoryName stringByReplacingOccurrencesOfString:@":" withString:@"-"]
                        stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
        }
    }

    if (ext) {
        // add the extension if we got one
        categoryName = [categoryName stringByAppendingPathExtension:ext];
    }
    return categoryName;
}

- (void)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
          writePromiseToURL:(NSURL *)url
          completionHandler:(void (^)(NSError * _Nullable))completionHandler
{
    if ([filePromiseProvider isKindOfClass:[NPPasteboardNoteRow class]]) {
        NPPasteboardNoteRow *row = (NPPasteboardNoteRow *)filePromiseProvider;
        NPCategory *category = self.arrangedObjects[[row rowIndex].firstIndex];

        [self exportNotesInCategory:category toURL:url createCategoryFolder:NO];
    }
    completionHandler(nil);
}

// Drag & drop
- (NSDragOperation)tableView:(NSTableView *)aTableView
				validateDrop:(id < NSDraggingInfo >)info
				 proposedRow:(NSInteger)row
	   proposedDropOperation:(NSTableViewDropOperation)operation
{
 
    
//    NSLog(@"dragging on row %ld with operation %lu", (long)row, operation);
    
    // check for command key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
    BOOL commandPressed = ((flags & NSEventModifierFlagCommand) == NSEventModifierFlagCommand);

    // init accept drop flag to YES
    BOOL acceptDrop = YES;
    // init a drop row var
    NSInteger dropRow = row;
    // init drag operation as link
    NSDragOperation dragOperation = NSDragOperationLink;
    // init drop operation as On
    NSTableViewDropOperation dropOperation = operation;
    // init drop from outside the document to NO
    BOOL dropExternal = NO;

    // get the dragging source
    id dragSource = [info draggingSource];
    
    if ([dragSource isKindOfClass:[NPTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        
        if (sourceController == self) {
            // we're the drag source, cool for reordering and outlining
            if ([self isBuiltInCategoryAtIndex:dropRow]) {
                return NSDragOperationNone;
            }
//            [aTableView setDropRow:dropRow dropOperation:NSTableViewDropAbove];
            dropOperation = NSTableViewDropAbove;
            dragOperation = NSDragOperationMove;
            
        } else {
            
            // init drop from a different document flag to NO
            //        BOOL dropFromOtherDocument = NO;
            // flag if drop comes from a category list
            BOOL dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
            
            if (sourceController.managedObjectContext != self.managedObjectContext) {
                // source comes from another document, set the flag
                dropExternal = YES;
                //            dropFromOtherDocument = YES;
                //            // check if source is a category list and set the flag accordingly
                //            dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
                // set the operation to copy
                dragOperation = NSDragOperationCopy;
            }
            
            //        if (dropFromOtherDocument) {
            if (dropExternal) {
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
                if ([self isCalculatedCategoryAtIndex:row]
                    //                || ([self.selectionIndexes containsIndex:row] && self.searchScope != searchScopeAll)
                    || row >= aTableView.numberOfRows) {
                    // accept drop on a currently selected but not on any calculated category if source is our own document
                    acceptDrop = NO;
                }
            }
            
            if (acceptDrop) {
                // we're still accepting drop
                
                if (dropFromCategories) {
                    if (!dropExternal) {
                        // force drop above if drag comes from our very list
                        dropOperation = NSTableViewDropAbove;
                    }
                    
                    if (commandPressed) {
                        // we want drop in blank space
                        dropRow = -1;
                    }

                } else {
                    if (!dropExternal) {
                        // force drop on if drag are notes that come from our document
                        dropOperation = NSTableViewDropOn;
                    }
                }
            
            }

        }
        
    } else {
        // should be files
        
        // they come from outside our document
        dropExternal = YES;
        // operation should be copy
        dragOperation = NSDragOperationCopy;
        
        // make sure we're dropping on a plain category or on the all notes placeholder
        if ([self isCalculatedCategoryAtIndex:row]) {
            if (self.arrangedObjects[row] != self.allNotesCategory) {
                // don't accept drop on calculated folders other than allNotesCategory
                acceptDrop = NO;
            }
        }
        
        if (acceptDrop) {
            // check for files using Filenames pasteboard type, using URL pasteboard type will get only 1 item
            NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSPasteboardTypeFileURL];
            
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
                    
                    if (commandPressed) {
                        // we want drop in blank space
                        dropRow = -1;
                    }
                    // don't allow drop above operations for notes, always force a drop on
                    acceptDrop = [self onlyFoldersInFilePaths:filePaths];
                    
                }

            }

        }
        
        
    }
    
    if (acceptDrop) {
        
        // check if delegate allows the drop handling
        if ([self.delegate respondsToSelector:@selector(tableArrayController:canHandleDropOnRow:contextInfo:)]) {
            if (![self.delegate tableArrayController:self
                                  canHandleDropOnRow:dropRow
                                         contextInfo:@{kDropOperation: @(operation),
                                                       kDropExternal: @(dropExternal)}]) {
                acceptDrop = NO;
            }
            
        }

    }
    
    if (acceptDrop) {
        // allow animation of dropped items
        info.animatesToDestination = YES; //(dropOperation == NSTableViewDropOn);
        [aTableView setDropRow:dropRow dropOperation:dropOperation];
        // ready to return the wanted operation
        return dragOperation;
    }
 	
    // if we reach here, drop is not accepted
	return NSDragOperationNone;
    
}

- (void)tableView:(NSTableView *)tableView draggingSession:(NSDraggingSession *)session willBeginAtPoint:(NSPoint)screenPoint forRowIndexes:(NSIndexSet *)rowIndexes
{
    session.draggingFormation = NSDraggingFormationList;
}

- (void)tableView:(NSTableView *)tableView updateDraggingItemsForDrag:(id<NSDraggingInfo>)draggingInfo {
    // get the dragging source
    id dragSource = [draggingInfo draggingSource];
    if ([dragSource isKindOfClass:[NPTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        // self drop don't change formation
        if (sourceController == self) {
            return;
        }
    }

    draggingInfo.draggingFormation = NSDraggingFormationPile;
}

- (BOOL)tableView:(NSTableView *)aTableView
       acceptDrop:(id<NSDraggingInfo>)info
              row:(NSInteger)row
    dropOperation:(NSTableViewDropOperation)operation
{
    // get the data for the row index type
    NSMutableIndexSet *rowIndexes = [[NSMutableIndexSet alloc] init];
    NSMutableArray<NSURL *> *fileUrls = [[NSMutableArray<NSURL *> alloc] init];
    
    // set drop frames
    NSView *referenceView = aTableView;
    if (row >= 0 && row < aTableView.numberOfRows) {
        referenceView = [aTableView viewAtColumn:0 row:row makeIfNecessary:NO];
    }
    [info enumerateDraggingItemsWithOptions:NSDraggingItemEnumerationClearNonenumeratedImages
                                    forView:referenceView
                                    classes:@[NSPasteboardItem.class, NSURL.class]
                              searchOptions:@{}
                                 usingBlock:^(NSDraggingItem * _Nonnull draggingItem, NSInteger idx, BOOL * _Nonnull stop) {
                                     id item = draggingItem.item;
                                     
                                     if ([item isKindOfClass:NSPasteboardItem.class]) {
                                         NSData *data = [(NSPasteboardItem *)item  dataForType:kRowIndexesDataType];
                                         
                                         if (data) {
                                             NSIndexSet *rowIndex = [NSKeyedUnarchiver unarchivedObjectOfClass:NSIndexSet.class
                                                                                                      fromData:data
                                                                                                         error:nil];
//                                             [NSKeyedUnarchiver unarchiveObjectWithData:data];
                                             [rowIndexes addIndexes:rowIndex];
                                         }
                                     } else if ([item isKindOfClass:NSURL.class]) {
                                         [fileUrls addObject:item];
                                     }
                                     
                                     if (info.animatesToDestination) {
                                         NSRect frame = draggingItem.draggingFrame;
                                         CGFloat y = (row >= 0 && row < aTableView.numberOfRows) ? 0.0 : (referenceView.bounds.size.height / 2) - frame.size.height;
                                         frame.origin = NSMakePoint(referenceView.bounds.size.width / 4, y);
                                         [draggingItem setDraggingFrame:frame];
                                     }
                                 }];
    
//    for (NSPasteboardItem *pasteboardItem in info.draggingPasteboard.pasteboardItems) {
//        NSData *data = [pasteboardItem dataForType:kRowIndexesDataType];
//        if (data) {
//            NSIndexSet *rowIndex = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//            [rowIndexes addIndexes:rowIndex];
//        }
//    }

    if (rowIndexes.count > 0) {
        // get the dragging source
        id dragSource = [info draggingSource];
        
        return [self acceptDroppedIndexes:rowIndexes
                               fromSource:dragSource
                                    atRow:row
                            dropOperation:operation];
    }
    
    if (fileUrls.count > 0) {

        return [self acceptDroppedUrls:fileUrls
                                 atRow:row
                         dropOperation:operation];

    }

//    NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
//	if (data) {
//
//		// data passed by drag was an index set, the notes list dragged rows want to be linked to category
//		NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//        // get the dragging source
//        id dragSource = [info draggingSource];
//
//        return [self acceptDroppedIndexes:rowIndexes
//                               fromSource:dragSource
//                                    atRow:row
//                            dropOperation:operation];
//
//	}
	
    // no row index data, check for files
    NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSPasteboardTypeFileURL];
	if (filePaths) {
        
        return [self acceptDroppedFiles:filePaths
                                  atRow:row
                          dropOperation:operation];
        
		
	}

    // if we reach here, then no valid data were found and drop was not accepted
	return NO;
    
}

- (id<NSPasteboardWriting>)tableView:(NSTableView *)tableView pasteboardWriterForRow:(NSInteger)row
{
    return [[NPPasteboardCategoryRow alloc] initWithRow:[NSIndexSet indexSetWithIndex:row] andDelegate:self];
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
//- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
//{
//    
//    // declare valid types for our drag
//    [pboard declareTypes:@[kRowIndexesDataType, (NSPasteboardType)kPasteboardTypeFileURLPromise, NSPasteboardTypeString] owner:nil];
//
//	// we drag the indexes for internal use and the file promises for external
//	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes
//                                         requiringSecureCoding:YES
//                                                         error:nil];
////    [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
//	[pboard setData:data forType:kRowIndexesDataType];
//    
//	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
//					forType:(NSString *)kPasteboardTypeFileURLPromise];
//    
//    // add also comma separated string representation
//    NSArray *categoriesArray = [self.arrangedObjects objectsAtIndexes:rowIndexes];
//    NSArray *categoryNamesArray = [categoriesArray valueForKey:@"categoryName"];
//    NSString *categoryNames = [categoryNamesArray componentsJoinedByString:@"\n"]; //@","];
//    
//    [pboard setString:categoryNames forType:(NSPasteboardType)kPasteboardTypeFileURLPromise];
//	
//	return YES;
//    
//}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
//- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
//{
//	
//	NSMutableArray *exportedFoldersNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
//	
//    // time to create the promised folders and their contents
//	[self exportNotesInCategories:[self.arrangedObjects objectsAtIndexes:indexSet]
//                            toURL:dropDestination
//             exportedFoldersNames:exportedFoldersNames];
//	
//    // return the names of the created folders
//	return exportedFoldersNames;
//	
//}

// drop helper methods
- (BOOL)acceptDroppedIndexes:(NSIndexSet *)rowIndexes
                  fromSource:(id)dragSource
                       atRow:(NSInteger)row
               dropOperation:(NSTableViewDropOperation)operation
{
    
    // dragging source is one of our application tables, cast it properly and get its controller
    NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
    
    // check if data come from another document
    BOOL dropFromOtherDocument = (sourceController.managedObjectContext != self.managedObjectContext);
    
    // check if delegate allows the external drop handling
    if ([self.delegate respondsToSelector:@selector(tableArrayController:canHandleDropOnRow:contextInfo:)]) {
        if (![self.delegate tableArrayController:self
                              canHandleDropOnRow:row
                                     contextInfo:@{kDropOperation: @(operation),
                                                   kDropExternal: @(dropFromOtherDocument),
                                                   kDropCount: @(rowIndexes.count)}]) {
            return NO;
        }
    }
    
    if (dropFromOtherDocument) {
        // drop is from a different document
        
        [self droppedExternalIndexes:rowIndexes
                fromSourceController:sourceController
                               atRow:row
                       dropOperation:operation];
        
    } else {
        // drop is from our own document
        
        [self droppedInternalIndexes:rowIndexes
                fromSourceController:sourceController
                               atRow:row
                       dropOperation:operation];
        
    }
    
    // we're done
    return YES;
    
}

- (void)droppedExternalIndexes:(NSIndexSet *)rowIndexes
          fromSourceController:(NPTableManagedObjectsArrayController *)sourceController
                         atRow:(NSInteger)row
                 dropOperation:(NSTableViewDropOperation)operation
{

    // get the dragged notes in an array
    NSArray *draggedObjects = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];
    
    // Init a string for undo handling
    NSString *actionName;
    
    // drop is from a different document
    BOOL dropFromCategories = [sourceController isKindOfClass:[NPCategoriesArrayController class]];
    if (dropFromCategories) {
        // incoming categories
        if (operation == NSTableViewDropAbove) { //(row < 0) {
            // destination is between rows, add the dragged categories and fill them with their note contents
            
            //                    // check registration limitations
            //                    if (![self checkAddCategoryRegistrationLimit:draggedObjects.count showWarning:YES]) {
            //
            //                        return NO;
            //
            //                    }
            
            // check for option key pressed
            NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
            BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);
            
            // init an index counter
            NSUInteger index = 0;
            // init an array to hold newly created category objects, we'll need it later to retrieve their indexes
            NSMutableArray *newCategories = [NSMutableArray arrayWithCapacity:draggedObjects.count];
            for (NPCategory *category in draggedObjects) {
                
                // create a new category
                NPCategory *newCategory = [self newCategory];
                // name it same as the dragged one
                newCategory.categoryName = category.categoryName;
                // give it an indexed position
                newCategory.position = @(index);
                // increment index
                index++;
                
                // add the new category to the array
                [newCategories addObject:newCategory];
                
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
            
            if (row != -1) {
                // we need to move the newly created categoty objects,
                // get their indexes
                NSIndexSet *indexSet = [self.arrangedObjects indexesOfObjectsPassingTest:^BOOL(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    return [newCategories containsObject:obj];
                }];
                
                NSUInteger __block rowIndex = row;
                // check if we've inserted rows above row
                [indexSet enumerateIndexesUsingBlock:^(NSUInteger idx, BOOL * _Nonnull stop) {
                    if (idx < row) {
                        // we've inserted this one, increment the row index
                        rowIndex++;
                    }
                }];
                
                // move them at the dropped row position
                [self moveCategoriesAtIndexes:indexSet
                                        atRow:rowIndex
                         groupMovedCategories:optionPressed];
            }
            
            // select the newly inserted categories
            [self setSelectedObjects:newCategories];
            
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
    
    // assign the undo title
    [self.managedObjectContext.undoManager setActionName:actionName];
    
}

- (void)droppedInternalIndexes:(NSIndexSet *)rowIndexes
          fromSourceController:(NPTableManagedObjectsArrayController *)sourceController
                         atRow:(NSInteger)row
                 dropOperation:(NSTableViewDropOperation)operation
{
    
    // Init a string for undo handling
    NSString *actionName;
   
    if (sourceController == self) {
        
        // we're just reordering our own categories
        
        // check for option key pressed
        NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
        BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);
        
        [self moveCategoriesAtIndexes:rowIndexes
                                atRow:row
                 groupMovedCategories:optionPressed];
        
        // handle the undo title
        if (rowIndexes.count == 1) {
            actionName = NSLocalizedString(@"Reorder Category", @"Reorder Category Undo");
        } else {
            actionName = NSLocalizedString(@"Reorder Categories", @"Reorder Categories Undo");
        }
        
    } else {
        // must be note objects
        
        // get the dragged notes in an array
        NSArray *draggedObjects = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];
        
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

}

- (BOOL)acceptDroppedFiles:(NSArray<NSString *> *)filePaths
                    atRow:(NSInteger)row
            dropOperation:(NSTableViewDropOperation)operation
{
    // need to pass an URLs array
    NSMutableArray<NSURL *> *fileUrls = [[NSMutableArray<NSURL *> alloc] initWithCapacity:[filePaths count]];
    for (NSString *filePath in filePaths) {
        [fileUrls addObject:[NSURL fileURLWithPath:filePath]];
    }
    
    return [self acceptDroppedUrls:fileUrls atRow:row dropOperation:operation];
}

- (BOOL)acceptDroppedUrls:(NSArray<NSURL *> *)fileUrls
                     atRow:(NSInteger)row
             dropOperation:(NSTableViewDropOperation)operation
{
    
    // check if delegate allows the external drop handling
    if ([self.delegate respondsToSelector:@selector(tableArrayController:canHandleDropOnRow:contextInfo:)]) {
        if (![self.delegate tableArrayController:self
                              canHandleDropOnRow:row
                                     contextInfo:@{kDropExternal: @(YES),
                                                   kDropCount: @(fileUrls.count)}]) {
            return NO;
        }
    }
    
    if (operation == NSTableViewDropAbove) { //(row < 0) {
        // destination is between rows, add folders as categories and their contents as notes
        
        //            // check registration limitations
        //            if (![self checkAddCategoryRegistrationLimit:filePaths.count showWarning:YES]) {
        //
        //                return NO;
        //
        //            }
        
        // init an array to hold previous category objects, we'll need it later to retrieve their indexes
        NSArray *previousCategories = [NSArray arrayWithArray:self.content];
        
        // import the folders
        [self importCategoriesAtURLS:fileUrls];
        
        // get the indexes of newly created categoty objects
        NSIndexSet *indexSet = [self.arrangedObjects indexesOfObjectsPassingTest:^BOOL(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            return ![previousCategories containsObject:obj];
        }];
        
        if (row != -1) {
            // we need to move the newly created categoty objects
            
            NSUInteger __block rowIndex = row;
            // check if we've inserted rows above row
            [indexSet enumerateIndexesUsingBlock:^(NSUInteger idx, BOOL * _Nonnull stop) {
                if (idx < row) {
                    // we've inserted this one, increment the row index
                    rowIndex++;
                }
            }];
            
            // move them at the dropped row position
            [self moveCategoriesAtIndexes:indexSet
                                    atRow:rowIndex
                     groupMovedCategories:YES];
            
        }
        
        // select the newly created categoty objects
        [self setSelectionIndexes:indexSet];
        
    } else {
        
        // dropped on a category row, import files and folder contents as notes
        
        // init array of category objects to be linked as nil, this is equivalent to a drop on the All Notes category
        NSArray *categories = nil;
        if ([self isPlainCategoryAtIndex:row]) {
            // if it's a plain category, add it to the array of category objects to be linked
            categories = @[self.arrangedObjects[row]];
        }
        
        // do the import
        [self importNotesAtURLs:fileUrls
                 intoCategories:categories];
        
    }
    
    // we're done
    return YES;
    
}

#pragma mark - public methods

- (NPCategory *)newCategoryWithName:(NSString *)name selectIt:(BOOL)selectIt
{
    
    // Create new category
    NPCategory *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                            inManagedObjectContext:self.managedObjectContext];
    
    // assign the name to the category
    newCategory.categoryName = name;
    
    // add new object to controller, handle selection parameter
    BOOL changedSelectionBehavior = NO;
    if (self.selectsInsertedObjects != selectIt) {
        changedSelectionBehavior = YES;
        self.selectsInsertedObjects = selectIt;
    }
    
    [self addCategories:@[newCategory]];
    
    if (changedSelectionBehavior) {
        // restore IB setting
        self.selectsInsertedObjects = !self.selectsInsertedObjects;
    }
    
    return newCategory;
    
}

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


- (void)deleteRow:(NSInteger)row
{
    
    if (![self canRemove]) {
        
        NSBeep();
        
    } else {
                
        if ([self.arrangedObjects indexValid:row]) {
            
            // call private method asking user how to handle deletion
           [self attemptCategoriesDeletion:@[self.arrangedObjects[row]]];
            
        }
        
    }
    
}

- (void)deleteSelection:(id)sender
{
    
    // call private method asking user how to handle deletion
    [self attemptCategoriesDeletion:self.selectedObjects];
    
    return;

}

- (void)deleteClicked:(id)sender
{
    
    NSInteger clickedRow = [self clickedRow];

    [self deleteRow:clickedRow];
    
//    if (![self canRemove]) {
//
//        NSBeep();
//
//    } else {
//
//        NSInteger clickedRow = [self clickedRow];
//
//        if ([self.arrangedObjects indexValid:clickedRow]) {
//
//            // call private method asking user how to handle deletion
//           [self attemptCategoriesDeletion:@[self.arrangedObjects[clickedRow]]];
//
//        }
//
//    }
    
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

@end
