//
//  NPNotesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableManagedObjectsArrayController.h"
#import "NPPasteboardNoteRow.h"

@class NPCategoriesArrayController;
@class NPNote;

/*!
NPTableManagedObjectsArrayController subclass managing an array of NPNote objects. It conforms to the NSMenuDelegate protocol to handle the Notes table contextual menu.
*/
@interface NPNotesArrayController : NPTableManagedObjectsArrayController <NSMenuDelegate, NPPasteboardNoteRowDelegate>

extern const NSInteger kNotesListContextMenuOpenSeparateWindowTag;

NS_ASSUME_NONNULL_BEGIN

/*!
 Hook to the Categories Controller.
 */
@property (weak) IBOutlet NPCategoriesArrayController *categoriesController;

/*!
 Hook to the formatter for the creation date.
 */
@property (strong) IBOutlet NSDateFormatter *createdDateFormatter;

/*!
 Hook to the formatter for the modification date.
 */
@property (strong) IBOutlet NSDateFormatter *modifiedDateFormatter;

/*!
 Hook to the Page Controller handling history navigation.
 */
@property (unsafe_unretained) IBOutlet NSPageController *pageController;

/*!
 Flag to determine if the observation must be suspended.
 */
@property (readwrite, nonatomic) BOOL ignoreObservation;

/*!
 Public method to toggle the visible state of the Creation Date column.
 */
- (void)toggleNoteCreatedColumn;

/*!
 Public method to get the visible state of the Creation Date column.
 */
- (BOOL)noteCreatedColumnVisible;

/*!
 Public method to set the visible state of the Creation Date column.
 */
- (void)setNoteCreatedColumnVisible:(BOOL)value;

/*!
 Public method to toggle the visible state of the Modification Date column.
 */
- (void)toggleNoteModifiedColumn;

/*!
 Public method to get the visible state of the Modification Date column.
 */
- (BOOL)noteModifiedColumnVisible;

/*!
 Public method to set the visible state of the Modification Date column.
 */
- (void)setNoteModifiedColumnVisible:(BOOL)value;

/*!
 Public method to set the column by which the list will be sorted.
 */
- (void)setSortColumn:(NSString *)columnIdentifier toKey:(NSString *)key;

/*!
 A property that will hold reference to a new empty note if there is one.
 */
@property (strong, nonatomic) NPNote * _Nullable emptyNote;

// notes handling
/*!
 Public method to add a new Note object, if required intitiates name editing in tableView
 */
- (void)newNoteEditingName:(BOOL)editName;

/*!
 Public method to remove a new Note object
 */
- (void)removeNewNote;

/*!
Public method to define a file type for exported notes, required by NPNoteFilePromiseProviderDelegate protocol.
*/
- (NSString *_Nonnull)fileType;

/*!
 Public method to get an appropriate title for the Delete menu
 */
- (NSString *)titleForDeleteMenu;

// categories handling
/*!
 Returns an array of the plain categories in the Category Controller selected objects. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (NSArray *)selectedCategories;

- (BOOL)canEditTags;

// filter handling
/*!
 Returns a set of Note objects to be displayed regadless they match the search criteria or not.
 */
@property (strong, nonatomic) NSMutableSet *notesToIncludeInFilter;

/*!
 Public method to set a filter predicate for the Notes Controller.
 @param findString
 A string that must be contained in the Note object, either in its text or title, for it to be included in the filtered list.
 @param searchMode
 How the find string must be treated, 1 = simple string 2 = regex expression.
 @param keepSelection
 If YES this method will attempt to select the Notes selected before the filter is applied if they're present in the filtered notes.
 @param error
 A reference to an error object to be filled if a failure occurs in applying the filter.
 @result
 YES for success, NO for failure.
 */
- (BOOL)filterNotes:(NSString *)findString
         searchMode:(searchMode)searchMode
      keepSelection:(BOOL)keepSelection
              error:(NSError * __autoreleasing *)error;

- (void)resetFilter;

NS_ASSUME_NONNULL_END

// actions
/*!
 Action method to remove the relationship between the selected Note objects and the Category objects selected in the Category controller
 */
- (IBAction)unlinkSelectedNotes:(id _Nullable)sender;

/*!
 Action method to remove the relationship between the clicked Note object and the Category objects selected in the Category controller
 */
- (IBAction)unlinkClickedNote:(id _Nullable)sender;

/*!
 Action method to remove the relationship between the all the Note objects in the list and the Category objects selected in the Category controller
 */
- (IBAction)unlinkAllNotes:(id _Nullable)sender;


@end
