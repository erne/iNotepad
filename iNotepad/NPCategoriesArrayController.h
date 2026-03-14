//
//  NPCategoriesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableManagedObjectsArrayController.h"
#import "NPCategory+Additions.h"
#import "NPAddCategoryPopoverViewController.h"
#import "NPPasteboardCategoryRow.h"

@class NPFetchedNotesCategory;
@class NPNotesArrayController;

/*!
 NPTableManagedObjectsArrayController subclass managing an array of NPCategory objects. It conforms to the NSMenuDelegate protocol to handle the Categories table contextual menu.
 */
@interface NPCategoriesArrayController : NPTableManagedObjectsArrayController <NSMenuDelegate, NPPasteboardCategoryRowDelegate>

@property (strong) IBOutlet NSView *bottomBarView;

/*!
 Hook to the Notes Controller.
 */
@property (weak) IBOutlet NPNotesArrayController *notesArrayController;

/*!
 The fetched notes category representing all the notes in the store.
 */
@property (strong, nonatomic) NPFetchedNotesCategory *allNotesCategory;

/*!
 The fetched notes category representing the recently modified notes.
 */
@property (strong, nonatomic) NPFetchedNotesCategory *recentNotesCategory;

/*!
 The fetched notes category representing the notes that have no category relationship.
 */
@property (strong, nonatomic) NPFetchedNotesCategory *noCategory;

/*!
 Flag to determine if the observation must be suspended.
 */
@property (readwrite, nonatomic) BOOL ignoreObservation;

/*!
 Flag to determine if the Recent Notes category should be displayed.
 */
@property (readwrite, nonatomic) BOOL showRecentNotesCategory;

/*!
 Flag to determine if the No Category category should be displayed.
 */
@property (readwrite, nonatomic) BOOL showNoCategory;

/*!
 An array of Note objects to check if contained in a category, used to highlight a category row in when it contains the selected notes.
 */
@property (strong, nonatomic) NSArray *notesToCheckIfContained;

/*!
 An enum representing the scope of the filter predicate, 0 = search in notes in current category selection ; 1 = search in all notes.
 */
@property (readwrite) enum searchScope searchScope;

/*!
 Creates and returns a new Category object with the passed name.
 */
- (NPCategory *)newCategoryWithName:(NSString *)name selectIt:(BOOL)selectIt;

/*!
 Method to add a new Category object, if required intitiates name editing in tableView.
 */
- (void)newCategoryEditingName:(BOOL)editName;

/*!
 Returns YES if only plain categories are currently selected. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (BOOL)plainCategorySelected;

/*!
 Returns YES if plain category has been clicked. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (BOOL)plainCategoryClicked;

/*!
 Returns YES if only user categories are currently selected. User categories are user defined categories whose Note objects are either plain relationship or fetched via predicate.
 */
- (BOOL)userCategorySelected;

/*!
 Returns YES if user defined category has been clicked. User defined categories are those whose Note objects are either plain relationship or fetched via predicate.
 */
- (BOOL)userCategoryClicked;

/*!
 Returns an array of all plain Category objects. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (NSArray *)plainCategories;

/*!
 Returns a comma separated string of the passed Category objects names.
 */
- (NSString *)categoryNames:(NSArray *)categories;

/*!
 Returns a comma separated string of selected Category objects names.
 */
- (NSString *)selectedCategoryNames;

/*!
 Returns an array of the plain categories in selected Category objects. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (NSArray *)selectedPlainCategories;

/*!
 Returns an array of the user defined categories in selected Category objects. User defined categories Note objects are either plain relationship or fetched via predicate.
 */
- (NSArray *)selectedUserCategories;

/*!
 Move the category objects at the passed row indexes at the passed row position.
 @param rowIndexes
 An index set of the current position of the rows we want to move.
 @param row
 The row where we want to move the rows.
 @param groupMovedCategories
 A flag indicating we want to keep the moved row inside a group.
 */
- (void)moveCategoriesAtIndexes:(NSIndexSet *)rowIndexes
                          atRow:(NSInteger)row
           groupMovedCategories:(BOOL)groupMovedCategories;

/*!
 Restore the default alphabetic order for the categories list.
*/
 - (void)resetCategoriesOrder;

/*!
 Restore the default alphabetic order among the selected categories.
 */
- (void)resetSelectedCategoriesOrder;

@end
