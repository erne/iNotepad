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
@property (strong) IBOutlet NPCategoriesArrayController * _Nullable categoriesController;

/*!
 @var NPNotesArrayController
 
 An NSArrayController subclass that manages the notes array and its table view display.
 */
@property (strong) IBOutlet NPNotesArrayController * _Nullable notesController;

/*!
 @var pageController
 
 An NSPageController subclass that manages the notes history and the swipe gestures.
 */
@property (strong) IBOutlet NPPageController * _Nullable pageController;

/*!
 @var searchScopeBarController
 
 An NSViewController subclass that handles the search scope bar.
 */
@property (strong) IBOutlet NPSearchScopeBarController * _Nullable searchScopeBarController;

/*!
 @var bottomBarController
 
 An NSViewController subclass that handles the bottom status and navigation bar.
 */
@property (strong) IBOutlet NPBottomBarController * _Nullable bottomBarController;

// Window items
/*!
 @var splitView
 
 The main split view, holds the Category and Note lists on the left side and the Note Text on the right side.
 */
@property (weak) IBOutlet NSSplitView * _Nullable splitView;

/*!
 @var listsSplitView
 
 The secondary split view, holds the Category list on the left side and the Note list on the right side.
 */
@property (weak) IBOutlet NSSplitView * _Nullable listsSplitView;
@property (weak) IBOutlet NSView * _Nullable categoriesPaneView;
@property (weak) IBOutlet NSView * _Nullable notesPaneView;
@property (weak) IBOutlet NSView * _Nullable noteTextPaneView;

/*!
 @var listsSplitViewConstraint
 
 The width constraint of the secondary split view, used to programmatically collapse the lists pane.
 */
@property (weak) IBOutlet NSLayoutConstraint * _Nullable listsSplitViewConstraint;

/*!
 @var noteTextView
 
 The NSTextView subclass used to display the Note Text.
 */
@property (nonatomic, unsafe_unretained) IBOutlet NPTextView * _Nullable noteTextView;

/*!
 @var messageView
 
 An NSTextField subclass used to display status messages such as how many notes are selected, it fades in and out as appropriate in place of the Note Text view.
 */
@property (weak) IBOutlet NPFadingText * _Nullable messageView;

/*!
 @var turnaroundView
 
 An NSImageView subclass used to display an arrow loop image representing that the search has reached the boundaries of the searched scope and is starting over, it fades in and out as appropriate over of the Note Text view and points upward or downward depending on the direction of the search.
 */
@property (weak) IBOutlet NPFlashingView * _Nullable turnaroundView;

//@property (weak) IBOutlet NSTokenField *categoriesTokenField;

// Toolbar items
/*!
 @var searchField
 
 The search field in the toolbar.
 */
@property (weak) IBOutlet NSSearchField * _Nullable searchField;

/*!
 @var lockToolbarButton
 
 The button to be used as the view of the lock item in the toolbar.
 */
@property (weak) IBOutlet NSButton * _Nullable lockToolbarButton;

/*!
 @var editImageToolbarButton
 
 The button to be used as the view of the edit image item in the toolbar.
 */
@property (weak) IBOutlet NSButton * _Nullable editImageToolbarButton;


/*!
 @var tagsToolbarButton
 
 The button to be used as the view of the tags item in the toolbar.
 */
@property (weak) IBOutlet NSButton * _Nullable tagsToolbarButton;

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
@property (strong, nonatomic) NSString * _Nullable searchString;

/*!
 @var searchScope
 
 An enum that controls the scope used for searching, 0 is for limiting search to the notes in the currently selected category, 1 is for searching all notes.
 */
@property (readwrite, nonatomic) searchScope searchScope;

// data handling
/*!
 Returns the main managed object context associated with our document data
 */
- (NSManagedObjectContext *_Nonnull)managedObjectContext;

/*!
 Returns a secondary managed object context associated with our document preferences, this context will not register undos
 */
- (NSManagedObjectContext *_Nonnull)prefsContext;

/*!
 Returns our document manager
 */
- (NPDocument *_Nonnull)document;

- (void)setupTextView;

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
- (NSArray *_Nonnull)plainCategories;

/*!
 Returns an array of the currently selected category objects.
 */
- (NSArray *_Nonnull)selectedCategories;

/*!
 Returns an array of the currently selected plain category objects, that is not the calculated ones.
 */
- (NSArray *_Nonnull)selectedPlainCategories;

/*!
 Returns an array of the currently selected category identifiers as URI objects
 */
- (NSArray *_Nonnull)selectedCategoryIDs;

/*!
 Selects the passed category objects and scrolls the Category list to show the selection if required
 
 @param categories
 An array of note category to be selected.
 @param scrollToSelection
 If YES, the associated table view displaying the Category list will be scrolled to show the selection.
 @result
 YES if the passed category objects have been successfully selected, NO otherwise.
 */
- (BOOL)selectCategories:(NSArray *_Nonnull)categories scrollingToSelection:(BOOL)scrollToSelection;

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
- (NSArray *_Nonnull)selectedNotes;

/*!
 Returns an array of the selected note identifiers as URI objects
 */
- (NSArray *_Nonnull)selectedNoteIDs;

/*!
 Returns a single selected note object.
 If more than one note is selected, nil will be returned.
 */
- (NPNote *_Nullable)selectedNote;

/*!
 Selects the passed note objects and scrolls the Note list to show the selection if required.
 
 @param notes
    An array of note objects to be selected.
 @param scrollToSelection
    If YES, the associated table view displaying the Note list will be scrolled to show the selection.
 @result
 YES if the passed note objects have been successfully selected, NO otherwise.
 */
- (BOOL)selectNotes:(NSArray *_Nonnull)notes scrollingToSelection:(BOOL)scrollToSelection;

// Windows handling
/*!
 Opens a separate window for editing each of the passed notes.
*/
- (void)openNoteWindowsForNotes:(NSArray *_Nonnull)notes;

//- (void)documentReverting;

// Actions
/*!
 Add a new Category object.
 */
- (IBAction)addCategory:(id _Nullable )sender;

/*!
 Defers to the categories Controller the deletion of the selected Category objects.
 */
- (IBAction)deleteSelectedCategories:(id _Nullable )sender;

/*!
 Defers to the categories Controller the deletion of the last clicked Category object, useful for contextual menus.
 */
- (IBAction)deleteClickedCategory:(id _Nullable )sender;

/*!
 Defers to the categories Controller the editing of the last clicked Category object making sure it gets selected if it's not.
 */
- (IBAction)renameCategory:(id _Nullable )sender;

/*!
 Defers to the categories Controller the reodering of tags.
 */
- (IBAction)reorderTags:(id _Nullable )sender;

/*!
 Add a new Note object.
 */
- (IBAction)addNote:(id _Nullable )sender;

/*!
 Makes a copy of the selected Note objects and assigns them to the selected Categories.
 */
- (IBAction)duplicateSelectedNotes:(id _Nullable )sender;

/*!
 Makes a copy of the clicked Note object and assigns them to the selected Categories, useful for contextual menus.
 */
- (IBAction)duplicateClickedNote:(id _Nullable )sender;

/*!
 Defers to the notes Controller the deletion of the selected Note objects.
 */
- (IBAction)deleteSelectedNotes:(id _Nullable )sender;

/*!
 Defers to the notes Controller the deletion of the last clicked Note object, useful for contextual menus.
 */
- (IBAction)deleteClickedNote:(id _Nullable )sender;

/*!
 Defers to the notes Controller the deletion of all arranged Note objects, that is all the notes currently displayed in the notes list.
 */
- (IBAction)deleteFoundNotes:(id _Nullable )sender;

/*!
 Defers to the notes Controller the removal of the relationship between the selected Note objects and the selected Category.
 */
- (IBAction)unlinkSelectedNotes:(id _Nullable )sender;

/*!
 Defers to the notes Controller the removal of the relationship between the last clicked Note object and the selected Category, useful for contextual menus.
 */
- (IBAction)unlinkClickedNote:(id _Nullable )sender;

/*!
 Defers to the notes Controller the removal of the relationship between all arranged Note objects, that is all the notes currently displayed in the notes list, and the selected Category.
 */
- (IBAction)unlinkFoundNotes:(id _Nullable )sender;

/*!
 Defers to the notes Controller the editing of the last clicked Note object making sure it gets selected if it's not.
 */
- (IBAction)renameNote:(id _Nullable )sender;

/*!
 Defers to the Document the opening of the selected Notes in a separate editing window.
 */
- (IBAction)openSelectedNotesInSeparateWindow:(id _Nullable )sender;

/*!
 Defers to the Document the opening of the last clicked Note object in a separate editing window, useful for contextual menus.
 */
- (IBAction)openClickedNoteInSeparateWindow:(id _Nullable )sender;

/*!
 * Uses the sender's tag to identify the note column by which to sort;
 *
 * 0 = noteName
 *
 * 1 = noteCreated
 *
 * 2 = noteModified
 */
- (IBAction)setNotesSortDescriptors:(id _Nullable )sender;

/*!
 Moves the focus to the search field displaying the toolbar if it's hidden.
*/
- (IBAction)search:(id _Nullable )sender;

/*!
 Use the searchString variable value binded to the search field in the toolbar to filter the notes displayed in the list and try to mantain the current note selection if it satisfies the search criteria. The first occurrence of the searched string will be highlighted and selected.
 */
- (IBAction)searchNotes:(id _Nullable )sender;

/*!
 * Search for the next occurence of the searchString variable value, if the boundary of the current note is reached the search will move to the next note in the list.
 * The search will be performed forward or backward depending on the sender's tag;
 *
 * 0 = backward search
 *
 * 1 = forward search
 */
- (IBAction)continueSearch:(id _Nullable )sender;

/*!
 * The search mode will be set according to the sender's tag;
 *
 * 1 = easy search
 *
 * 2 = regex search
 */
- (IBAction)changeSearchMode:(id _Nullable )sender;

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
- (IBAction)navigate:(id _Nullable )sender;

/*!
 Defers to our page controller the clearing of the history menu;
 */
- (IBAction)clearHistory:(id _Nullable )sender;

/*!
 Defers to the Document the export of the selected Notes.
 */
- (IBAction)exportSelectedNotes:(id _Nullable )sender;

/*!
 Defers to the Document the export of the last clicked Note, useful for contextual menus.
 */
- (IBAction)exportClickedNote:(id _Nullable )sender;

/*!
 Defers to the Document the export of all arranged Note objects, that is all the notes currently displayed in the notes list.
 */
- (IBAction)exportFoundNotes:(id _Nullable )sender;

// Sidebar actions

/*!
 Collapse or expand the lists sidebar.
 */
- (IBAction)toggleLists:(id _Nullable )sender;

/*!
 Show or hide the Recents category.
 */
- (IBAction)toggleShowRecentNotesCategory:(id _Nullable )sender;

/*!
 Show or hide the No Category category.
 */
- (IBAction)toggleShowNoCategory:(id _Nullable )sender;

/*!
 Show or hide the Created Date note column.
 */
- (IBAction)toggleShowNoteCreatedColumn:(id _Nullable )sender;

/*!
 Show or hide the Modified Date note column.
 */
- (IBAction)toggleShowNoteModifiedColumn:(id _Nullable )sender;

// Text actions

/*!
 Apply the default style to the selected portion of the note text.
 */
- (IBAction)setDefaultStyle:(id _Nullable )sender;

/*!
 * Increase or decrease the font size of the selected portion of the note text according to the sender's tag;
 *
 * 4 = decrease
 *
 * 3 = increase
 */
- (IBAction)resizeText:(id _Nullable )sender;

/*!
 Show or hide the ruler in the note text view.
 */
- (IBAction)toggleRuler:(id _Nullable )sender;

/*!
 Presents the sharing service picker as a menu below the sender which is assumed to be a control.
 */
- (IBAction)showSharingServicePicker:(id _Nullable )sender;

/*!
 Shares the string selected in the note text view using the service assumed to be the represented object of the sender.
 */
- (IBAction)shareFromService:(id _Nullable )sender;

/*!
 Presents the editing window for the image currently selected in the Note text view.
 */
//- (IBAction)editImage:(id)sender;

/*!
 Show or hide the bottom bar holding the tags info.
 */
- (IBAction)toggleTagsBar:(id _Nullable )sender;

//- (IBAction)removeTag:(id)sender;

/*!
 Decrease the zoom factor by 0.25.
 */
- (IBAction)decreaseZoom:(id _Nullable )sender;

/*!
 Increase the zoom factor by 0.25.
 */
- (IBAction)increaseZoom:(id _Nullable )sender;

/*!
 Reset the zoom factor to 1.0.
 */
- (IBAction)resetZoom:(id _Nullable )sender;

- (IBAction)setZoom:(id _Nullable )sender;

- (void)zoomToFactor:(CGFloat)factor;

@end

API_AVAILABLE(macos(11.0))
@interface NPMainSplitViewController : NSSplitViewController <NSToolbarDelegate>
@property (nullable, weak) id<NSSplitViewDelegate> delegate;
- (void)installSeparatorWithIdentifier:(NSToolbarItemIdentifier _Nonnull )identifier
                               atIndex:(NSInteger)index;
@end
