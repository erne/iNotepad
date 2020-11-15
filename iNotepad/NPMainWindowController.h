//
//  NPMainWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTextView.h"
#import "NPPageController.h"
#import "NPMainWindow.h"
#import "NPTableManagedObjectsArrayController.h"
#import "NPNoteDataProvider.h"

@class NPDocument;
@class NPManagedObjectsArrayController;
@class NPCategoriesArrayController;
@class NPNotesArrayController;
@class NPSearchScopeBarController;
@class NPBottomBarController;
@class NPNote;
@class NPFadingText;
@class NPFlashingView;

/*!
 @class NPMainWindowController
 
 A subclass of NSWindowController that will handle the core of iNotepad interaction between UI and data.
 */
@interface NPMainWindowController : NSWindowController <NSMenuDelegate, NPMainWindowDelegate, NPTextViewDelegate, NSToolbarDelegate, NSSplitViewDelegate, NPTableManagedObjectsArrayControllerDelegate, NSLayoutManagerDelegate, NPPageControllerDelegate, NSTextFieldDelegate, NSSharingServicePickerDelegate, NPNoteDataProvider>


// IB objects
/*!
 @var categoriesController
 
 An NSArrayController subclass that manages the categories array and its table view display.
 */
@property (strong) IBOutlet NPCategoriesArrayController *categoriesController;

/*!
 @var NPNotesArrayController
 
 An NSArrayController subclass that manages the notes array and its table view display.
 */
@property (strong) IBOutlet NPNotesArrayController *notesController;

/*!
 @var pageController
 
 An NSPageController subclass that manages the notes history and the swipe gestures.
 */
@property (strong) IBOutlet NPPageController *pageController;

/*!
 @var searchScopeBarController
 
 An NSViewController subclass that handles the search scope bar.
 */
@property (strong) IBOutlet NPSearchScopeBarController *searchScopeBarController;

/*!
 @var bottomBarController
 
 An NSViewController subclass that handles the bottom status and navigation bar.
 */
@property (strong) IBOutlet NPBottomBarController *bottomBarController;

// Window items
/*!
 @var splitView
 
 The main split view, holds the Category and Note lists on the left side and the Note Text on the right side.
 */
@property (weak) IBOutlet NSSplitView *splitView;

/*!
 @var listsSplitView
 
 The secondary split view, holds the Category list on the left side and the Note list on the right side.
 */
@property (weak) IBOutlet NSSplitView *listsSplitView;

/*!
 @var listsSplitViewConstraint
 
 The width constraint of the secondary split view, used to programmatically collapse the lists pane.
 */
@property (weak) IBOutlet NSLayoutConstraint *listsSplitViewConstraint;

/*!
 @var noteTextView
 
 The NSTextView subclass used to display the Note Text.
 */
@property (nonatomic, unsafe_unretained) IBOutlet NPTextView *noteTextView;

/*!
 @var messageView
 
 An NSTextField subclass used to display status messages such as how many notes are selected, it fades in and out as appropriate in place of the Note Text view.
 */
@property (weak) IBOutlet NPFadingText *messageView;

/*!
 @var turnaroundView
 
 An NSImageView subclass used to display an arrow loop image representing that the search has reached the boundaries of the searched scope and is starting over, it fades in and out as appropriate over of the Note Text view and points upward or downward depending on the direction of the search.
 */
@property (weak) IBOutlet NPFlashingView *turnaroundView;

//@property (weak) IBOutlet NSTokenField *categoriesTokenField;

// Toolbar items
/*!
 @var searchField
 
 The search field in the toolbar.
 */
@property (weak) IBOutlet NSSearchField *searchField;

/*!
 @var lockToolbarButton
 
 The button to be used as the view of the lock item in the toolbar.
 */
@property (strong) IBOutlet NSButton *lockToolbarButton;

/*!
 @var editImageToolbarButton
 
 The button to be used as the view of the edit image item in the toolbar.
 */
@property (strong) IBOutlet NSButton *editImageToolbarButton;


/*!
 @var tagsToolbarButton
 
 The button to be used as the view of the tags item in the toolbar.
 */
@property (strong) IBOutlet NSButton *tagsToolbarButton;

///*!
// @var navigationTool
// 
// The segmented control in the toolbar item handling the recent notes navigation.
// */
//@property (weak) IBOutlet NSSegmentedControl *navigationTool;
//
///*!
// @var textSizeTool
// 
// The segmented toolbar item handling the size of the selected text in the note.
// */
//@property (weak) IBOutlet NSToolbarItem *textSizeTool;

// Sidebar properties
/*!
 @var showRecentNotesCategory
 
 A flag that controls if the user wants to see the Recent Notes fetched category in the category list or not.
 */
@property (readwrite, nonatomic) BOOL showRecentNotesCategory;

/*!
 @var showRecentNotesCategory
 
 A flag that controls if the user wants to see the Notes Without Category fetched category in the Category list or not.
 */
@property (readwrite, nonatomic) BOOL showNoCategory;

/*!
 @var showNoteCreatedColumn
 
 A flag that controls if the user wants to see the Creation Date column in the Note list or not.
 */
@property (readwrite, nonatomic) BOOL showNoteCreatedColumn;

/*!
 @var showNoteCreatedColumn
 
 A flag that controls if the user wants to see the Modification Date column in the Note list or not.
 */
@property (readwrite, nonatomic) BOOL showNoteModifiedColumn;

/*!
 @var searchMode
 
 An enum that controls the mode used for searching, 1 is for easy search, 2 is for Regex search.
 */
@property (readwrite, nonatomic) searchMode searchMode;

/*!
 @var searchMode
 
 An enum that controls the style used for searching, 1 is for limiting search when list boundary is reached, 2 is for wrapping around and start over.
 */
@property (readwrite, nonatomic) searchStyle searchStyle;

/*!
 @var searchString
 
 The string we're looking for.
 */
@property (strong, nonatomic) NSString *searchString;

/*!
 @var searchScope
 
 An enum that controls the scope used for searching, 0 is for limiting search to the notes in the currently selected category, 1 is for searching all notes.
 */
@property (readwrite, nonatomic) searchScope searchScope;

// data handling
/*!
 Returns the main managed object context associated with our document data
 */
- (NSManagedObjectContext *)managedObjectContext;

/*!
 Returns a secondary managed object context associated with our document preferences, this context will not register undos
 */
- (NSManagedObjectContext *)prefsContext;

/*!
 Returns our document manager
 */
- (NPDocument *)document;

/*!
 Public method used to end any editing currently in progress in the Main Window.
 */
- (BOOL)endEditing;

/*!
 Public method used to be used by document to notify imminent closing.
 */
- (void)documentWillClose;

// Categories handling

/*!
 Returns an array of all plain Category objects. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (NSArray *)plainCategories;

/*!
 Returns an array of the currently selected category objects.
 */
- (NSArray *)selectedCategories;

/*!
 Returns an array of the currently selected plain category objects, that is not the calculated ones.
 */
- (NSArray *)selectedPlainCategories;

/*!
 Returns an array of the currently selected category identifiers as URI objects
 */
- (NSArray *)selectedCategoryIDs;

/*!
 Selects the passed category objects and scrolls the Category list to show the selection if required
 
 @param categories
 An array of note category to be selected.
 @param scrollToSelection
 If YES, the associated table view displaying the Category list will be scrolled to show the selection.
 @result
 YES if the passed category objects have been successfully selected, NO otherwise.
 */
- (BOOL)selectCategories:(NSArray *)categories scrollingToSelection:(BOOL)scrollToSelection;

// a bunch of utility status checker methods useful for interface handling
/*!
 Utility method to update the Note text view with the attributed string of current selected Note object.
 */
- (void)refreshNoteText;

/*!
 Return YES if the notes list displays at least 1 note, useful for fine tuning menus in bindings.
 */
- (BOOL)hasAvailableNotes;

/*!
 Return YES if the notes list displays at least 1 note and there is at least 1 user defined catgory selected, useful for fine tuning menus in bindings.
 */
- (BOOL)hasAvailableNotesAndCategorySelected;

/*!
 Return YES if we have at least 1 note selected, useful for fine tuning menus in bindings.
 */
- (BOOL)isNoteSelected;

/*!
 Return YES if we have clicked some note, useful for fine tuning menus in bindings.
 */
- (BOOL)isNoteClicked;

/*!
 Return YES if we have clicked some note and there is at least 1 user defined category selected, useful for fine tuning menus in bindings.
 */
- (BOOL)isNoteClickedAndCategorySelected;

/*!
 Return YES if the search scope bar is hidden, useful for fine tuning menus in bindings.
 */
- (BOOL)isSearchScopeBarHidden;

///*!
// Private utility method to get a float normalized to nearest passed quantum step.
// */
//- (CGFloat)normalizedFactor:(CGFloat)factor quantum:(CGFloat)quantum;

///*!
// Inserts the pro items into the toolbar interface.
// */
//- (void)insertCoolToolbarItems;
//
///*!
// Removes the pro items from the toolbar interface.
// */
//- (void)removeCoolToolbarItems;
//
///*!
// Removes the lock item from the toolbar interface.
// */
//- (void)removeLockToolbarItem;
//
///*!
// Removes the edit image item from the toolbar interface.
// */
//- (void)removeEditImageToolbarItem;
//
///*!
// Removes the tag item from the toolbar interface.
// */
//- (void)removeTagToolbarItem;

// Notes handling
/*!
 Returns an array of the selected note objects
 */
- (NSArray *)selectedNotes;

/*!
 Returns an array of the selected note identifiers as URI objects
 */
- (NSArray *)selectedNoteIDs;

/*!
 Returns a single selected note object.
 If more than one note is selected, nil will be returned.
 */
- (NPNote *)selectedNote;

/*!
 Selects the passed note objects and scrolls the Note list to show the selection if required.
 
 @param notes
    An array of note objects to be selected.
 @param scrollToSelection
    If YES, the associated table view displaying the Note list will be scrolled to show the selection.
 @result
 YES if the passed note objects have been successfully selected, NO otherwise.
 */
- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection;

// Windows handling
/*!
 Opens a separate window for editing each of the passed notes.
*/
- (void)openNoteWindowsForNotes:(NSArray *)notes;

//- (void)documentReverting;

// Actions
/*!
 Add a new Category object.
 */
- (IBAction)addCategory:(id)sender;

/*!
 Defers to the categories Controller the deletion of the selected Category objects.
 */
- (IBAction)deleteSelectedCategories:(id)sender;

/*!
 Defers to the categories Controller the deletion of the last clicked Category object, useful for contextual menus.
 */
- (IBAction)deleteClickedCategory:(id)sender;

/*!
 Defers to the categories Controller the editing of the last clicked Category object making sure it gets selected if it's not.
 */
- (IBAction)renameCategory:(id)sender;

/*!
 Defers to the categories Controller the reodering of tags.
 */
- (IBAction)reorderTags:(id)sender;

/*!
 Add a new Note object.
 */
- (IBAction)addNote:(id)sender;

/*!
 Makes a copy of the selected Note objects and assigns them to the selected Categories.
 */
- (IBAction)duplicateSelectedNotes:(id)sender;

/*!
 Makes a copy of the clicked Note object and assigns them to the selected Categories, useful for contextual menus.
 */
- (IBAction)duplicateClickedNote:(id)sender;

/*!
 Defers to the notes Controller the deletion of the selected Note objects.
 */
- (IBAction)deleteSelectedNotes:(id)sender;

/*!
 Defers to the notes Controller the deletion of the last clicked Note object, useful for contextual menus.
 */
- (IBAction)deleteClickedNote:(id)sender;

/*!
 Defers to the notes Controller the deletion of all arranged Note objects, that is all the notes currently displayed in the notes list.
 */
- (IBAction)deleteFoundNotes:(id)sender;

/*!
 Defers to the notes Controller the removal of the relationship between the selected Note objects and the selected Category.
 */
- (IBAction)unlinkSelectedNotes:(id)sender;

/*!
 Defers to the notes Controller the removal of the relationship between the last clicked Note object and the selected Category, useful for contextual menus.
 */
- (IBAction)unlinkClickedNote:(id)sender;

/*!
 Defers to the notes Controller the removal of the relationship between all arranged Note objects, that is all the notes currently displayed in the notes list, and the selected Category.
 */
- (IBAction)unlinkFoundNotes:(id)sender;

/*!
 Defers to the notes Controller the editing of the last clicked Note object making sure it gets selected if it's not.
 */
- (IBAction)renameNote:(id)sender;

/*!
 Defers to the Document the opening of the selected Notes in a separate editing window.
 */
- (IBAction)openSelectedNotesInSeparateWindow:(id)sender;

/*!
 Defers to the Document the opening of the last clicked Note object in a separate editing window, useful for contextual menus.
 */
- (IBAction)openClickedNoteInSeparateWindow:(id)sender;

/*!
 * Uses the sender's tag to identify the note column by which to sort;
 *
 * 0 = noteName
 *
 * 1 = noteCreated
 *
 * 2 = noteModified
 */
- (IBAction)setNotesSortDescriptors:(id)sender;

/*!
 Moves the focus to the search field displaying the toolbar if it's hidden.
*/
- (IBAction)search:(id)sender;

/*!
 Use the searchString variable value binded to the search field in the toolbar to filter the notes displayed in the list and try to mantain the current note selection if it satisfies the search criteria. The first occurrence of the searched string will be highlighted and selected.
 */
- (IBAction)searchNotes:(id)sender;

/*!
 * Search for the next occurence of the searchString variable value, if the boundary of the current note is reached the search will move to the next note in the list.
 * The search will be performed forward or backward depending on the sender's tag;
 *
 * 0 = backward search
 *
 * 1 = forward search
 */
- (IBAction)continueSearch:(id)sender;

/*!
 * The search mode will be set according to the sender's tag;
 *
 * 1 = easy search
 *
 * 2 = regex search
 */
- (IBAction)changeSearchMode:(id)sender;

/*!
 * Defer the navigation through the notes to our page controller which will move according to the sender's tag;
 *
 * -3 = do nothing
 *
 * -2 = back
 *
 * -1 = forward
 *
 * >=0 = index
 */
- (IBAction)navigate:(id)sender;

/*!
 Defers to our page controller the clearing of the history menu;
 */
- (IBAction)clearHistory:(id)sender;

/*!
 Defers to the Document the export of the selected Notes.
 */
- (IBAction)exportSelectedNotes:(id)sender;

/*!
 Defers to the Document the export of the last clicked Note, useful for contextual menus.
 */
- (IBAction)exportClickedNote:(id)sender;

/*!
 Defers to the Document the export of all arranged Note objects, that is all the notes currently displayed in the notes list.
 */
- (IBAction)exportFoundNotes:(id)sender;

// Sidebar actions

/*!
 Collapse or expand the lists sidebar.
 */
- (IBAction)toggleLists:(id)sender;

/*!
 Show or hide the Recents category.
 */
- (IBAction)toggleShowRecentNotesCategory:(id)sender;

/*!
 Show or hide the No Category category.
 */
- (IBAction)toggleShowNoCategory:(id)sender;

/*!
 Show or hide the Created Date note column.
 */
- (IBAction)toggleShowNoteCreatedColumn:(id)sender;

/*!
 Show or hide the Modified Date note column.
 */
- (IBAction)toggleShowNoteModifiedColumn:(id)sender;

// Text actions

/*!
 Apply the default style to the selected portion of the note text.
 */
- (IBAction)setDefaultStyle:(id)sender;

/*!
 * Increase or decrease the font size of the selected portion of the note text according to the sender's tag;
 *
 * 4 = decrease
 *
 * 3 = increase
 */
- (IBAction)resizeText:(id)sender;

/*!
 Show or hide the ruler in the note text view.
 */
- (IBAction)toggleRuler:(id)sender;

/*!
 Presents the sharing service picker as a menu below the sender which is assumed to be a control.
 */
- (IBAction)showSharingServicePicker:(id)sender;

/*!
 Shares the string selected in the note text view using the service assumed to be the represented object of the sender.
 */
- (IBAction)shareFromService:(id)sender;

/*!
 Presents the editing window for the image currently selected in the Note text view.
 */
//- (IBAction)editImage:(id)sender;

/*!
 Show or hide the bottom bar holding the tags info.
 */
- (IBAction)toggleTagsBar:(id)sender;

//- (IBAction)removeTag:(id)sender;

/*!
 Decrease the zoom factor by 0.25.
 */
- (IBAction)decreaseZoom:(id)sender;

/*!
 Increase the zoom factor by 0.25.
 */
- (IBAction)increaseZoom:(id)sender;

/*!
 Reset the zoom factor to 1.0.
 */
- (IBAction)resetZoom:(id)sender;

- (IBAction)setZoom:(id)sender;

- (void)zoomToFactor:(CGFloat)factor;

@end
