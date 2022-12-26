//
//  NPMainWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindowController.h"
#import "NSWindow+Additions.h"
//#import "NPDocumentController.h"
#import "NPDocument.h"
#import "NPCategoriesArrayController.h"
#import "NPNotesArrayController.h"
#import "NPSearchScopeBarController.h"
#import "NPBottomBarController.h"
#import "NPDocumentPreference+Additions.h"
#import "NPTableView.h"
#import "NPCategoriesArraySortDescriptor.h"
#import "NPNotesArraySortDescriptor.h"
#import "NPFadingText.h"
#import "NPFlashingView.h"
#import "NPNote+Additions.h"
#import "NPCategory+Additions.h"
#import "NSToolbar+Additions.h"
#import "NPControlToolBarItem.h"
#import "NPClock.h"
#import "NPTitlebarTeaserController.h"

//#import "NPImageViewController.h"

@interface NPMainWindowController ()

// Persistence handling
/*!
 Save all document preferences, this implementation will call in turn: saveWindowFramePreferences, saveSplitterFramesPreferences, saveSidebarPreferences, saveSortPreferences, saveSelectionPreferences, saveTextPreferences.
*/
- (void)savePreferences;

/*!
 The window frame rect will be saved as a string.
*/
- (void)storeWindowFramePreferencesSaving:(BOOL)save;

/*!
 The splitter frame rects will be saved as strings, the collapsed status of the sidebar lists pane will be saved as a bool.
 */
- (void)storeSplitterFramesPreferencesSaving:(BOOL)save;

/*!
 The sidebar lists settings such as which default categories and which note columns to show will be saved as bools.
*/
- (void)storeSidebarPreferencesSaving:(BOOL)save;

/*!
 The sort settings for the notes list will be saved as archived data object.
*/
- (void)storeSortPreferencesSaving:(BOOL)save;

/*!
 The search string will be saved as string of course, the other settings (mode, style and scope) will be saved as integers.
*/
- (void)storeSearchPreferencesSaving:(BOOL)save;

/*!
 Gets selected category and note objects as arrays of URI objects and saved as archived data.
*/
- (void)storeSelectionPreferencesSaving:(BOOL)save;

/*!
 The text editing preferences are currently saved and applied application wide and thus stored as bool values in user defaults.
 Only the ruler visibility status will be saved in the document preferences as a bool.
*/
- (void)storeTextPreferencesSaving:(BOOL)save;

/*!
 Saves the selected range of the currently viewed note text.
 */
- (void)saveSelectionRange;

/*!
 Load all document preferences, this implementation will load the window frame, call loadSplitterFramesPreferences, load the sort settings, load the text preferences and make a delayed call to loadListsPreferences.
 */
- (void)loadPreferences;

/*!
 Load splitter frame rects saved as strings, the collapsed status of the sidebar lists pane saved as a bool. Here will also be loaded the sidebar lists settings such as which default categories and which note columns to show saved as bools.
 */
- (void)loadSplitterFramesPreferences;

/*!
 Loads the saved lists status such as which categories and notes are selected, the search options and sets the preferencesInited flag to YES.
 */
- (void)loadListsPreferences;

// events handling
/*!
 Crucial event! We will set the note text here since we removed the note text binding.
 */
- (void)noteSelectionChanged;

/*!
 Event signaling a change in the attributed string of the current selected Note object, used to refresh the Note text view.
 */
//- (void)noteStylesChanged;

/*!
 Most of the work has been accomplished by bindings but we still need to handle the search filter here. If the option key is pressed we mantain the search string but reset the search scope to the selected category, otherwise we reset also the search string.
 */
- (void)categorySelectionChanged;

/*!
 The Show Note Creation Date option has been modified, tell it to the Notes controller here.
 */
- (void)showNoteCreatedColumnChanged;

/*!
 The Show Note Modification Date option has been modified, tell it to the Notes controller here.
 */
- (void)showNoteModifiedColumnChanged;

/*!
 The Show Recent Notes Category option has been modified, tell it to the Categories controller here.
 */
- (void)showRecentNotesCategoryChanged;

/*!
 The Show Notes Without Category Category option has been modified, tell it to the Categories controller here.
 */
- (void)showNoCategoryChanged;

/*!
 App cool state changed.
 */
- (void)coolStateChanged;

// Interface handling
/*!
 Crucial method! Displays the content of the Note object into the Note text field. It also takes care to update the page controller and the Note info window if visible.
 */
- (void)updateNoteText:(NPNote *)note;

/*!
 Private method to store the attributed string contents of the passed Note object into the text storage of the Note text view.
 */
- (void)setNoteText:(NPNote *)note;

/*!
 Private method to store the text storage of the passed Note object into the text storage of the Note text view.
 */
- (void)setTextStorage:(NSTextStorage *)textStorage;

/*!
 Update the message to display on top of the Note text field if required.
 */
- (void)updateNoteMessage;

/*!
 Update the Note text selection according to the value stored in the Note object.
 */
- (void)updateSelectionInNote:(NPNote *)note;

/*!
 Select the passed range in the Note text field and highlight it if required.
 */
- (void)selectRange:(NSRange)range hilite:(BOOL)hilite;

/*!
 Handles the display of the Search scope bar and the selection of the passed range as appropriate.
 */
- (void)handleScopeBarWithRange:(NSRange)matchedRange;

/*!
 Updates the check marks in the Search field menu and the placeholder string in the the Search field.
 */
- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem;

/*!
 Defers to the Search scope bar controller the updating of its Bar interface according to the passed array of Category objects.
 */
- (void)updateSearchScopeBarForCategories:(NSArray *)categories;

/*!
 We got notified that the ruler units preferences have been modified, tell it to our Note text Ruler.
 */
- (void)handleRulerUnitsChange:(NSNotification *)aNotification;

/*!
 Private method to handle the notification sent by note view to advertise zoom change.
 */
- (void)handleMagnifyTextView:(NSNotification *)aNotification;

/*!
 Private method to update zoom popup interface.
 */
- (void)updateZoomPopup:(NSPopUpButton *)popup withFactor:(CGFloat)zoomFactor;

/*!
 Private method to update zoom interface.
 */
- (void)updateZoomFactor:(CGFloat)zoomFactor;

/*!
 Collapse or expand the lists sidebar.
 */
- (void)toggleLists;

/*!
 Appropriate title for the Delete menu.
 */
- (NSString *)titleForDeleteMenu;

// toolbar handling
/*!
 Private method retrieving the toolbar Lock item and setting the appropriate image and label to it.
 */
- (void)setLockImage:(BOOL)value;

/*!
 Private method setting appropriate image and label for the passed toolbar Lock item.
 */
- (void)setLockImage:(BOOL)value forToolbarItem:(NSToolbarItem *)item;

/*!
 Private method useful to guess an appropriate location to insert one or more items in a toolbar items array.
 
 @param identifier
 The array of toolbar item identifiers of the items we're about to insert.
 
 @param items
 The array of toolbar items into which insertion will take place.
 
 @param allowedIdentifiers
 An optional pointer to an array where passed identifiers not already present in the toolbar will be stored.
 
 @param insertionOption
 A dictionary to indicate preferred insertion location options, it may be nil.
 
 @result
 An integer indicating at which index the insertion should take place, or NSNotFound if no appropriate location was found or all the items to insert are already present in the passed toolbar items array.
 
 */
- (NSUInteger)guessedInsertionIndexForToolbarItemIdentifiers:(NSArray * _Nonnull)identifiers
                                                   intoItems:(NSArray * _Nonnull)items
                                          allowedIdentifiers:(NSMutableArray * _Nullable * _Nullable)allowedIdentifiers
                                             insertionOption:(NSDictionary  * _Nullable)options;

/*
 Returns an array of toolbar item identifiers that are available only to pro version
 */
- (NSArray *)coolItems;

- (void)insertCoolToolbarItems;

- (void)removeCoolToolbarItems;

- (void)insertTitlebarTeaser;

- (void)removeTitlebarTeaser;

// Data handling
/*!
 Private method, defers to the passed NPManagedObjectsArrayController the task to get the URI objects representing the selected objects of a controller.
 
 @param controller
 The controller holding the wanted objects.
 
 @result
 An NSArray holding the URI representations of the selected objects.

 */
- (NSArray *)selectedURIsInController:(NPManagedObjectsArrayController *)controller;

/*!
 Private method to select the passed objects in a controller.
 
 @param objects
 An NSArray holding the objects we want to select.
 @param controller
 The controller whose objects we want to select.
 @result
 YES if the passed objects have been successfully selected, NO otherwise.

 */
- (BOOL)selectObjects:(NSArray *)objects inController:(NSArrayController *)controller;

// Categories Handling
/*!
 Private method to add a new category object, this implementation will try to end any editing currently in progress and asks the categories controller to do the job.
 */
- (void)addCategory;

/*!
 @var lastCategorySelection
 
 Keep track of the last selected Note object to avoid unnecessary interface updates.
 */
@property (readwrite, nonatomic) NSArray *lastSelectedCategories;

// Notes handling
/*!
 Returns the Note object at the given index of the Notes controller or nil if no note matches the passed row index.
 */
- (NPNote *)noteForRow:(NSInteger)row;

/*!
 Defers to the Notes controller the task to add a new empty note and start editing its title if required.
 
 @param editName
    If YES the Notes table view will start editing the Note title column of the added Note row.
 */
- (void)addEmptyNoteEditingName:(BOOL)editName;

/*!
 @var lastSelectedNote
 
 Keep track of the last selected Note object to avoid unnecessary interface updates.
 */
@property (readwrite, nonatomic) NPNote *lastSelectedNote;

/*!
 Private method to make duplicates of the Note objects at the given index in the Notes controller.
 */
- (void)duplicateNotesAtIndexes:(NSIndexSet *)notesIndexes;

/*!
 Private method called by the noteSelectionChanged event handler. It will return YES if the selected Note object is indeed different from the previous one. It will also set us as observer of the noteStyles property of the currently selectd Note object while removing the observation from the previous one. 
 */
- (BOOL)selectedNoteChanged;

// Search Handling
/*!
 Private method that will set a search filter in the Notes controller.
 
 @param findString
 The string we're looking for.
 @param keepSelection
 if YES and the currently selected note is still among the filtered notes, it will remain the selected one.
 if NO, the first of the filtered note will be selected.
 
 */
- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection;

/*!
 Private method that will search for a string inside the found notes.
 
 @param findString
    The string we're looking for.
 @param upStart
    if YES, the search will start at the beginning of current note.
    if NO, the search will start at the end of the selected range of current note.
 @param backwardSearch
    if YES, it will search backward.
 @param searchFoundNotes
    if YES, it will continue the search in the next found note when reaching the current note boundary.
    if NO, it will search only inside the current note.
 @param wrapAround
    if YES, it will start over when end of search range is reached.
 @param quiet
    if YES, it will not beep when no match is found.
 
 */
- (void)findStringInNotes:(NSString *)findString 	// This method will search for a string inside the found notes
				  upStart:(BOOL)upStart				// if YES, it will start from the beginning of current note
		   backwardSearch:(BOOL)backwardSearch		// if YES, it will search backward
		 searchFoundNotes:(BOOL)searchFoundNotes	// if NO, it will search only inside the current note
			   wrapAround:(BOOL)wrapAround			// if YES, it will keep on searching from the beginning when end of search range is reached
					quiet:(BOOL)quiet;				// if YES, it will not beep when no match is found

/*!
 Private method that will search for the first occurrence of a string inside another string applying the passed search mode within a given range and looking backward if required.
 
 @param findString
 The string we're looking for.
 @param sourceString
 The string we're looking in.
 @param searchMode
 The search mode to apply.
 @param rangeToMatch
 The range of source string inside which the search must be performed.
 @param backwardSearch
 if YES, it will search backward.
 
 */
- (NSRange)findString:(NSString *)findString
             inString:(NSString *)sourceString
           searchMode:(searchMode)searchMode
                range:(NSRange)rangeToMatch
       backwardSearch:(BOOL)backwardSearch;

/*!
 Private method used to reset the search options.
 
 @param ignoreString
    if YES the search string will not be reset, useful when we just want to reset the scope of the search

 */
- (void)resetSearchIgnoringString:(BOOL)ignoreString;

// search properties
/*!
 @var storedMatchedRange
 
 We set this range variable while finding the search string inside the note and use it later when updating the interface.
 */
@property (readwrite, nonatomic) NSRange storedMatchedRange;

/*!
 @var storedSearchScope
 
 We set this search scope option variable so we can remember the user setting between searches in the same note, it will be reset to default whenever the selected note changes.
 */
@property (readwrite, nonatomic) searchScope storedSearchScope;

// Sharing Handling
/*!
Private method to get the current note selected text.
*/
- (NSAttributedString *)selectedString;

- (NSAttributedString *)concatenateNotes;

// Edit Handling
/*!
 Private method used to trigger the editing of the name of the last clicked or the selected item of a controller.
 */
- (void)renameItemInController:(NPTableManagedObjectsArrayController *)controller;

/*!
 @var registeredEditors
 
 An array storing the current editors in window, the Note Text View will register here whenever user is editing it.
 */
@property (strong, nonatomic) NSMutableArray *registeredEditors;

// Message properties
/*!
 @var messageOnNote
 
 The message string that will be displayed on top of the note view.
*/
@property (strong, nonatomic) NSString *messageOnNote;

/*!
 @var shouldDisplayMessageOnNote
 
 Whether the message needs to be displayed on top of the note view or not.
 */
@property (readwrite, nonatomic) BOOL shouldDisplayMessageOnNote;

//// panel properties
///*!
// @var imageViewController
// 
// A strong reference to the image view controller.
// */
//@property (strong, nonatomic) NPImageViewController *imageViewController;

// Status properties
/*!
 @var preferencesInited
 
 Useful flag to prevent events unnecessarily triggering actions before the document has loaded its preferences and persistence status.
 */
@property (readwrite, nonatomic) BOOL preferencesInited;

/*!
 @var swipeNavigating
 
 Flag indicating that we're navigating notes by swiping so we can defer the interface update to the Page controller navigation mechanism.
 */
@property (readwrite, nonatomic) BOOL swipeNavigating;

@property id navigationObject;

/*!
 @var swipeTransitionConfirmed
 
 Flag to tell the pageControllerDidEndLiveTransition event that a navigation occurred and there's some UI job to do.
*/
@property (readwrite, nonatomic) BOOL swipeTransitionConfirmed;

/*!
 @var listsCollapsed
 
 Flag to remember the collapsed status of the Lists pane.
 */
@property (readwrite, nonatomic) BOOL listsCollapsed;

/*!
 @var dividerPosition
 
 This float is used to remember the size of the Lists pane before collapsing and restore it on expanding.
 */
@property (readwrite, nonatomic) float dividerPosition;

/*!
 @var tagsBarVisible
 
 Flag to remember the visible status of the tags bar.
 */
@property (readwrite, nonatomic) BOOL tagsBarVisible;

/*!
 @var searchInProgress
 
 Flag to signal that a search is being performed.
 */
@property (readwrite, nonatomic) BOOL searchInProgress;

/*!
 @var noteTextWasFirstResponderWhileNavigating
 
 Flag to signal that the focus was in the Note text view when a navigation was initiated, we will want to restore that focus after the navigation animation.
 */
@property (readwrite, nonatomic) BOOL noteTextWasFirstResponderWhileNavigating;

/*!
 @var updateTimer
 
 Used to delay the info updates and increase responsivenes while typing.
 */
@property (strong, nonatomic) NSTimer *updateTimer;

// useful undo debug tool
//@property id observer;

@end

const CGFloat LARGE_NUMBER_FOR_TEXT = 1.0e7; // Any larger dimensions and the text could become blurry.

// bunch of void constants used to set observing contexts
static void* const KVO_CONTEXT_COOL_STATE_CHANGED = (void *)@"KVO_CONTEXT_COOL_STATE_CHANGED";
static void* const KVO_CONTEXT_REQUIRE_PASSWORD_CHANGED = (void *)@"KVO_CONTEXT_REQUIRE_PASSWORD_CHANGED";
//static void* const KVO_CONTEXT_NOTE_STYLES_CHANGED = (void *)@"KVO_CONTEXT_NOTE_STYLES_CHANGED";
static void* const KVO_CONTEXT_NOTES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_CATEGORY_NAME_CHANGED = (void *)@"KVO_CONTEXT_CATEGORY_NAME_CHANGED";
static void* const KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED";
static void* const KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED";
static void* const KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED = (void *)@"KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED";
static void* const KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED";
static void* const KVO_CONTEXT_TEXT_OPTIONS_CHANGED = (void *)@"KVO_CONTEXT_TEXT_OPTIONS_CHANGED";
//static void* const KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED = (void *)@"KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED";

@implementation NPMainWindowController

- (NSString *)windowNibName
{
    
    return @"NPDocument";
    
}

- (id)init
{
    
    self = [super init];
    
    if (self) {
        // closing the main window will close also the document
		[self setShouldCloseDocument:YES];
        
        // we handle out windows positioning, so opt out of cascade mechanism
        self.shouldCascadeWindows = NO;
        
        // init to a not found range
        self.storedMatchedRange = NSNotFoundRange;
        
        // init editors array
        self.registeredEditors = [NSMutableArray array];

        // useful undo debug tool
//        self.observer = [[NSNotificationCenter defaultCenter] addObserverForName:NSUndoManagerDidOpenUndoGroupNotification
//                                                                          object:self.managedObjectContext.undoManager
//                                                                           queue:[NSOperationQueue mainQueue]
//                                                                      usingBlock:^(NSNotification *note) {
//                                                                          NSLog(@"Undo manager will open group: %@", note);
//                                                                      }];

    }
    
    return self;
    
}

- (id)initWithWindowNibName:(NSString *)windowNibName
{
    
    NSLog(@"initWithWindowNibName is not appropriate init method for Main Window Controller");

    return nil;
    
}

- (id)initWithWindowNibPath:(NSString *)windowNibPath owner:(id)owner
{
    
    NSLog(@"initWithWindowNibPath is not appropriate init method for Main Window Controller");
    
    return nil;
    
}

- (void)removeObservations
{
    
    // tell it to the document
    [self.document noteDataProviderDidResignMain:self];

#ifdef REG_REQUIRED
    // remove here observation of document since dealloc may be too late
    [self.document removeObserver:self
                       forKeyPath:@"isCool"
                          context:KVO_CONTEXT_COOL_STATE_CHANGED];
#endif  //  REGISTRATION_REQUIRED

    [self.document removeObserver:self
                       forKeyPath:@"requirePassword"
                          context:KVO_CONTEXT_REQUIRE_PASSWORD_CHANGED];
    
    // text editing options
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartCopyPaste"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartQuotes"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartLinks"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkSpelling"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkGrammar"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"autoCorrectSpelling"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"textReplacement"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartDashes"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    // lists selection
    [self.notesController removeObserver:self
                              forKeyPath:@"selectionIndexes"
                                 context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
    
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selectionIndexes"
                                      context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];
    
    // lists options
    [self removeObserver:self
              forKeyPath:@"showNoteCreatedColumn"
                 context:KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED];
    
    [self removeObserver:self
              forKeyPath:@"showNoteModifiedColumn"
                 context:KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED];
    
    [self removeObserver:self
              forKeyPath:@"showRecentNotesCategory"
                 context:KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED];
    
    [self removeObserver:self
              forKeyPath:@"showNoCategory"
                 context:KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED];
    
    // Selected Categories name
    NSIndexSet *allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.lastSelectedCategories count])];
    [self.lastSelectedCategories removeObserver:self
                           fromObjectsAtIndexes:allIndexes
                                     forKeyPath:@"categoryName"];
    
    // unregister notifications
    [[NSNotificationCenter defaultCenter] removeObserver:self];

}

- (void)dealloc
{
    
    // we're about to die, make sure no table refers to us as delegate - crash when restoring versions
//    self.notesController.delegate = nil;
//    self.categoriesController.delegate = nil;
    
    // remove as observer
    // useful undo debug tool
//    [[NSNotificationCenter defaultCenter] removeObserver:self.observer];
//    
//    // text editing options
//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"smartCopyPaste"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"smartQuotes"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"smartLinks"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"checkSpelling"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"checkGrammar"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"autoCorrectSpelling"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"textReplacement"];
//    
//    [userDefaults removeObserver:self
//                      forKeyPath:@"smartDashes"];
//
//    // lists selection
//    [self.notesController removeObserver:self
//                              forKeyPath:@"selectionIndexes"
//                                 context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
//    
//    [self.categoriesController removeObserver:self
//                                   forKeyPath:@"selectionIndexes"
//                                      context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];
//    
//    // lists options
//    [self removeObserver:self
//              forKeyPath:@"showNoteCreatedColumn"
//                 context:KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED];
//    
//    [self removeObserver:self
//              forKeyPath:@"showNoteModifiedColumn"
//                 context:KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED];
//    
//    [self removeObserver:self
//              forKeyPath:@"showRecentNotesCategory"
//                 context:KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED];
//    
//    [self removeObserver:self
//              forKeyPath:@"showNoCategory"
//                 context:KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED];
    
//    [self.categoriesTokenField removeObserver:self
//                                   forKeyPath:@"objectValue"
//     context:KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED];
//    
//    // Selected Categories name
//    NSIndexSet *allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.lastSelectedCategories count])];
//    [self.lastSelectedCategories removeObserver:self
//                           fromObjectsAtIndexes:allIndexes
//                                     forKeyPath:@"categoryName"];
//
//    // unregister notifications
//    [[NSNotificationCenter defaultCenter] removeObserver:self];

    // remove self as delegate of the split views
    if (@available(macOS 11.0, *)) {
    } else {
        self.splitView.delegate = nil;
        self.listsSplitView.delegate = nil;
    }
    
    // make sure to remove our layout manager from the text storage, this is important!
    [self.noteTextView.textStorage removeLayoutManager:self.noteTextView.layoutManager];

    // nil the textView (unsafe_unretained)
    _noteTextView = nil;
    
    // nil the outlets
    _categoriesController = nil;
    _notesController = nil;
    _pageController = nil;
    _searchScopeBarController = nil;
    _bottomBarController = nil;
    _splitView = nil;
    _listsSplitView = nil;
    _listsSplitViewConstraint = nil;
    _messageView = nil;
    _turnaroundView = nil;
    _searchField = nil;
    _lockToolbarButton = nil;
    
}

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
//    return;

    // Bake the Big Sur look
    if (@available(macOS 11.0, *)) {
        // adopt the window full size content view mode
        self.window.styleMask += NSWindowStyleMaskFullSizeContentView;
        // make sure the scope bar resides into safe area
        [self.searchScopeBarController updateConstraints];
        // create the split view controller and install it as the content view of the window
        NPMainSplitViewController *splitViewController = [[NPMainSplitViewController alloc] init];
        splitViewController.splitView.wantsLayer = YES;
        [self.window setContentViewController:splitViewController];
        // update the split view hooks, both pointing to same splitview now
        self.splitView = splitViewController.splitView;
        self.listsSplitView = splitViewController.splitView;
        
        // create a view controller for the categories pane
        NSViewController *categoriesViewController = [[NSViewController alloc] initWithNibName:nil
                                                                                        bundle:nil];
        categoriesViewController.view = self.categoriesPaneView;
        // configure the categories pane as a sidebar
        NSSplitViewItem *categoriesPane = [NSSplitViewItem sidebarWithViewController:categoriesViewController];
        categoriesPane.holdingPriority = NSLayoutPriorityDefaultLow + 100;
        
        // create a view controller for the notes pane
        NSViewController *notesViewController = [[NSViewController alloc] initWithNibName:nil
                                                                                   bundle:nil];
        notesViewController.view = self.notesPaneView;
        // configure the notes pane as a content list
        NSSplitViewItem *notesPane = [NSSplitViewItem contentListWithViewController:notesViewController];
        notesPane.holdingPriority = NSLayoutPriorityDefaultLow + 50;
        
        // create a view controller for the note text content
        NSViewController *notesTextViewController = [[NSViewController alloc] initWithNibName:nil
                                                                                       bundle:nil];
        notesTextViewController.view = self.noteTextPaneView;
//        // Pin the split view to the safe area
//        NSLayoutGuide *safeArea = self.noteTextPaneView.safeAreaLayoutGuide;
//        [[self.noteTextView.enclosingScrollView.topAnchor constraintEqualToAnchor:safeArea.topAnchor] setActive:YES];
        // configure the note text pane split item
        NSSplitViewItem *noteTextPane = [NSSplitViewItem splitViewItemWithViewController:notesTextViewController];
        noteTextPane.holdingPriority = NSLayoutPriorityDefaultLow;
        // install the split items
        splitViewController.splitViewItems = @[categoriesPane, notesPane, noteTextPane];
        // configure the tracking separator
//        [splitViewController installSeparatorWithIdentifier:@"CategoriesSeparator"
//                                                    atIndex:0];
        [splitViewController installSeparatorWithIdentifier:kNotesSeparatorIdentifier
                                                    atIndex:1];
        // get the toolbar
        NSToolbar *toolbar = self.window.toolbar;
//        toolbar.delegate = splitViewController;
        // insert the separator into the toolbar
//        [toolbar insertItemWithItemIdentifier:@"CategoriesSeparator"
//                                      atIndex:0];
//        [toolbar insertItemWithItemIdentifier:@"NotesSeparator"
//                                      atIndex:0];
        // install sidebar separator if needed
//        [toolbar removeItemWithIdentifier:@"NotesSeparator"];
//        return;
        NSInteger sidebarSeparatorIndex = 0;
        NSToolbarItem *sidebarSeparator = nil;
        NSInteger notesSeparatorIndex = -1;
        NSArray<NSToolbarItem *> *items = toolbar.items;
        for (NSInteger index = 0; index < items.count; index += 1) {
            NSToolbarItem *item = items[index];
            if ([item.itemIdentifier isEqualToString:NSToolbarSidebarTrackingSeparatorItemIdentifier]) {
                sidebarSeparatorIndex = index;
                sidebarSeparator = item;
            } else if ([item.itemIdentifier isEqualToString:kNotesSeparatorIdentifier]) {
                notesSeparatorIndex = index;
            }
        }
//        for (NSToolbarItem *item in toolbar.items) {
//            if ([item.itemIdentifier isEqualToString:(NSString *)NSToolbarSidebarTrackingSeparatorItemIdentifier]) {
//                sidebarSeparator = item;
//                break;
//            }
//        }
        if (!sidebarSeparator) {
            [toolbar removeItemWithIdentifier:@"com.apimac.inotepad.sidebartool"];
            [toolbar insertItemWithItemIdentifier:NSToolbarSidebarTrackingSeparatorItemIdentifier
                                          atIndex:sidebarSeparatorIndex];
            [toolbar insertItemWithItemIdentifier:@"com.apimac.inotepad.sidebartool"
                                          atIndex:sidebarSeparatorIndex];
        }
        [toolbar removeItemWithIdentifier:kNotesSeparatorIdentifier];
        if (notesSeparatorIndex == -1) {
            notesSeparatorIndex = sidebarSeparatorIndex + 1;
        }
        [toolbar insertItemWithItemIdentifier:kNotesSeparatorIdentifier
                                      atIndex:notesSeparatorIndex];
    }

}

- (void)windowDidLoad
{
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
    // make sure we call super
    [super windowDidLoad];
     
#ifndef TIME_TRIAL
    if (!self.document.isCool) {
        [self insertTitlebarTeaser];
    }
#endif // TIME_TRIAL

    // this seems broken
//    [self.window setMovableByWindowBackground:YES];
    
    // text system
	// give a margin of 5 pixels to the note text field
	[self.noteTextView setTextContainerInset:NSMakeSize(5, 8)];
    
    // Toolbar stuff
	// the menu for text size segmented tool in text only view
//	NSMenu *textSizeMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Text Size", @"Text Size Title")];
//    
//	NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Bigger", @"Bigger Size Title")
//												   action:@selector(modifyFont:)
//											keyEquivalent:@""];
//	[item setTag:3];
//	[item setTarget:[NSFontManager sharedFontManager]];
//	
//	[textSizeMenu addItem:item];
//	
//	item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Smaller", @"Smaller Size Title")
//                                       action:@selector(modifyFont:)
//                                keyEquivalent:@""];
//	[item setTag:4];
//	[item setTarget:[NSFontManager sharedFontManager]];
//	
//	[textSizeMenu addItem:item];
//	
//	item = [[NSMenuItem alloc] initWithTitle:[textSizeMenu title]
//									   action:NULL
//								keyEquivalent:@""];
//	
//	[item setSubmenu:textSizeMenu];
//    
//	[self.textSizeTool setMenuFormRepresentation:item];
//
    
//    NSToolbarItem *toolBarItem = [self.window.toolbar itemForIdentifier:kShareToolIdentifier];
//    NSButton *button = (NSButton *)toolBarItem.view;
//    [button sendActionOn:NSLeftMouseDownMask];
    
    // search scope stuff
    // set the allNotesCategory property of the scopebar controller
    self.searchScopeBarController.allNotesCategory = self.categoriesController.allNotesCategory;
    
    // time to load our saved status
    [self loadPreferences];
    
    // make sure we start with a clean undo slate
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager removeAllActions];
    
//    /*!
//     Observe when a new object value has been assigned to the categories token field.
//     */
//    [self.categoriesTokenField addObserver:self
//                                forKeyPath:@"objectValue"
//                                   options:NSKeyValueObservingOptionNew
//                                   context:KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED];

    // observe text options, they're stored application wide in user defaults
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults addObserver:self
                   forKeyPath:@"smartCopyPaste"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];

    [userDefaults addObserver:self
                   forKeyPath:@"smartQuotes"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];

    [userDefaults addObserver:self
                   forKeyPath:@"smartLinks"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];

    [userDefaults addObserver:self
                   forKeyPath:@"checkSpelling"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];

    [userDefaults addObserver:self
                   forKeyPath:@"checkGrammar"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"autoCorrectSpelling"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"textReplacement"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"smartDashes"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
 
#ifdef REG_REQUIRED
    // observe several properties of document, we will remove these observation in windowWillClose notification handler since dealloc will be too late
    // observe the isCool property of document
    [self.document addObserver:self
                    forKeyPath:@"isCool"
                       options:NSKeyValueObservingOptionNew
                       context:KVO_CONTEXT_COOL_STATE_CHANGED];
#endif
    
    // observe the requirePassword property of document
    [self.document addObserver:self
                    forKeyPath:@"requirePassword"
                       options:NSKeyValueObservingOptionNew
                       context:KVO_CONTEXT_REQUIRE_PASSWORD_CHANGED];
    
    // observe the notes controller's selection
    [self.notesController addObserver:self
                           forKeyPath:@"selectionIndexes"  //@"selectedObjects"  //
                              options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                              context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];

   // observe the category controller's selection
    [self.categoriesController addObserver:self
                                forKeyPath:@"selectionIndexes"  //@"selectedObjects"  //
                                   options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                                   context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];

    // observe the displayed notes columns option properties
    [self addObserver:self
           forKeyPath:@"showNoteCreatedColumn"
              options:0
              context:KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED];

    [self addObserver:self
           forKeyPath:@"showNoteModifiedColumn"
              options:0
              context:KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED];

    // observe the displayed calculated categories option properties
    [self addObserver:self
           forKeyPath:@"showRecentNotesCategory"
              options:0
              context:KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED];
    
    [self addObserver:self
           forKeyPath:@"showNoCategory"
              options:0
              context:KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED];

    // Observe the ruler preferences change
    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(handleRulerUnitsChange:)
												 name:kRulerUnitsChangeNotification
											   object:nil];
    
    // Observe the note zoom change
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleMagnifyTextView:)
                                                 name:kMagnifyTextViewNotification
                                               object:nil];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_TEXT_OPTIONS_CHANGED) {
        
        // get the bool value of the change
        id new = change[NSKeyValueChangeNewKey];
        if (![new respondsToSelector:@selector(boolValue)]) {
            // something wrong here, bail out
            return;
        }
        BOOL value = [new boolValue];
        
        if ([keyPath isEqualToString:@"smartCopyPaste"]) {
            
            [self.noteTextView setSmartInsertDeleteEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartQuotes"]) {
            
            [self.noteTextView setAutomaticQuoteSubstitutionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartLinks"]) {
            
            [self.noteTextView setAutomaticLinkDetectionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"checkSpelling"]) {
            
            [self.noteTextView setContinuousSpellCheckingEnabled:value];
            
        } else if ([keyPath isEqualToString:@"checkGrammar"]) {
            
            [self.noteTextView setGrammarCheckingEnabled:value];
            
        } else if ([keyPath isEqualToString:@"textReplacement"]) {
            
            [self.noteTextView setAutomaticTextReplacementEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartDashes"]) {
            
            [self.noteTextView setAutomaticDashSubstitutionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"autoCorrectSpelling"]) {
            
            [self.noteTextView setAutomaticSpellingCorrectionEnabled:value];
            
        }
        
    } else if (context == KVO_CONTEXT_NOTES_SELECTION_CHANGED) {
        
        [self noteSelectionChanged];
        
//    } else if (context == KVO_CONTEXT_NOTE_STYLES_CHANGED) {
//        
//        [self noteStylesChanged];

    } else if (context == KVO_CONTEXT_REQUIRE_PASSWORD_CHANGED) {
        
        [self setLockImage:[change[NSKeyValueChangeNewKey] boolValue]];
        
    } else if (context == KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED) {
        
        [self categorySelectionChanged];
    
    } else if (context == KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED) {
        
        [self showNoteCreatedColumnChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED) {
        
        [self showNoteModifiedColumnChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED) {
        
        [self showRecentNotesCategoryChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED) {
        
        [self showNoCategoryChanged];

    } else if (context == KVO_CONTEXT_CATEGORY_NAME_CHANGED) {
        
        if ([self.lastSelectedCategories containsObject:object]) {
            [self updateSearchScopeBarForCategories:self.lastSelectedCategories];
        }
        
        [[NSNotificationCenter defaultCenter] postNotificationName:@"NPCategoryNameChanged"
                                                            object:object];
        
//    } else if (context == KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED) {
//        
//        NSLog(@"Key path: %@ of object: %@", keyPath, object);
//        
//        // binding does not triggers when setting the object value of the token field
//        // workaround to set the binding manually here:
//        // -- could use workaround in Categories Array controller but this one seems better --
//        // get the new object value
//        id newValue = change[NSKeyValueChangeNewKey];
//        
////        NSValueTransformer *transformer = [NSValueTransformer valueTransformerForName:@"NPSetToArrayValueTransformer"];
////        NSSet *set = [transformer reverseTransformedValue:newValue];
////        
////        for (NPNote *note in self.selectedNotes) {
////            if (![set isEqualToSet:note.categories]) {
////                
////                [note setCategories:set];
////                
////            }
////            
////        }
//    
////        // autosave here to avoid autosave come in the way later
////        [self.document autosaveWithImplicitCancellability:YES
////                                        completionHandler:^(NSError *errorOrNil) {
////                                            if (errorOrNil) {
////                                                NSLog(@"Document did not autosave");
////                                            }
////                                        }];
//        
        
    } else if (context == KVO_CONTEXT_COOL_STATE_CHANGED) {
        
        [self coolStateChanged];
        
    } else {
        
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }
    
}

#pragma mark - Persistence handling

- (void)savePreferences
{
    
	// the window frame
    [self storeWindowFramePreferencesSaving:NO];
	
	// the Lists Frames
    [self storeSplitterFramesPreferencesSaving:NO];
    
	// categories sidebar prefs
    [self storeSidebarPreferencesSaving:NO];
    
	// notes sort
    [self storeSortPreferencesSaving:NO];
    
    // search
    [self storeSearchPreferencesSaving:NO];
    
	// cursor persistence
    [self storeSelectionPreferencesSaving:NO];
	
	// ruler status
    [self storeTextPreferencesSaving:NO];
	
    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext performBlock:^{
            [self.prefsContext save:NULL];
        }];
    }

}

- (void)storeWindowFramePreferencesSaving:(BOOL)save
{
    
    [NPDocumentPreference setPrefString:[self.window stringWithSavedFrame]
                              forType:@"Window"
                             withName:@"Frame"
               inManagedObjectContext:self.prefsContext];

    [NPDocumentPreference setPrefInteger:self.noteTextView.zoomFactor * 100
                                 forType:@"Window"
                                withName:@"ZoomFactor"
                  inManagedObjectContext:self.prefsContext];
    
    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeSplitterFramesPreferencesSaving:(BOOL)save
{
    
    // the categories list frame
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.listsSplitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"CategoriesFrame"
               inManagedObjectContext:self.prefsContext];
	
    // the notes list frame
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"NotesFrame"
               inManagedObjectContext:self.prefsContext];
    
	// the note text frame
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:1] frame])
                              forType:@"Splitter"
                             withName:@"NoteTextFrame"
               inManagedObjectContext:self.prefsContext];
    
 	// the tags bar status
    [NPDocumentPreference setPrefBoolean:self.tagsBarVisible
                                 forType:@"Splitter"
                                withName:@"TagsBarVisible"
                  inManagedObjectContext:self.prefsContext];
   

    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeSidebarPreferencesSaving:(BOOL)save
{
    
	// the collapsed status
    [NPDocumentPreference setPrefBoolean:self.listsCollapsed
                                 forType:@"Sidebar"
                                withName:@"ListsCollapsed"
                  inManagedObjectContext:self.prefsContext];
    
    // categories list prefs, the calculated categories to be shown
    [NPDocumentPreference setPrefBoolean:self.showNoCategory
                                 forType:@"Sidebar"
                                withName:@"ShowNoCategory"
                  inManagedObjectContext:self.prefsContext];

    [NPDocumentPreference setPrefBoolean:self.showRecentNotesCategory
                                 forType:@"Sidebar"
                                withName:@"ShowLastImport"
                  inManagedObjectContext:self.prefsContext];

	// notes list prefs
    // the notes list columns widths and position
    [NPDocumentPreference setPrefString:[self.notesController.tableView saveColumnsString]
                                forType:@"Sidebar"
                               withName:@"NotesColumns"
                 inManagedObjectContext:self.prefsContext];

    // the notes list columns to be shown
    [NPDocumentPreference setPrefBoolean:self.showNoteCreatedColumn
                                 forType:@"Sidebar"
                                withName:@"ShowNoteCreatedColumn"
                  inManagedObjectContext:self.prefsContext];
    
    [NPDocumentPreference setPrefBoolean:self.showNoteModifiedColumn
                                 forType:@"Sidebar"
                                withName:@"ShowNoteModifiedColumn"
                  inManagedObjectContext:self.prefsContext];

    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeSortPreferencesSaving:(BOOL)save
{

	// sort prefs
	NSData *sortDescriptorsData;
 
    // notes sort
	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[self.notesController sortDescriptors]
                                                requiringSecureCoding:YES
                                                                error:nil];
//    [NSKeyedArchiver archivedDataWithRootObject:[self.notesController sortDescriptors]];
    [NPDocumentPreference setPrefBlob:sortDescriptorsData
                            forType:@"Sidebar"
                           withName:@"NotesSortDescriptors"
             inManagedObjectContext:self.prefsContext];

    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeSearchPreferencesSaving:(BOOL)save
{

    // search mode (1 simple, 2 regex)
    [NPDocumentPreference setPrefInteger:self.searchMode
                               forType:@"Find"
                              withName:@"SearchMode"
                inManagedObjectContext:self.prefsContext];

	// search style (1 found notes, 2 wrap around)
    [NPDocumentPreference setPrefInteger:self.searchStyle
                               forType:@"Find"
                              withName:@"SearchStyle"
                inManagedObjectContext:self.prefsContext];

	// search string
    [NPDocumentPreference setPrefString:self.searchString
                              forType:@"Find"
                             withName:@"SearchString"
               inManagedObjectContext:self.prefsContext];

	// search scope
    [NPDocumentPreference setPrefInteger:self.searchScope
                               forType:@"Find"
                              withName:@"SearchScope"
                inManagedObjectContext:self.prefsContext];

    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeSelectionPreferencesSaving:(BOOL)save
{
    
    // selection persistence
    
	// Current categories ids
    [NPDocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]
                                                            requiringSecureCoding:YES
                                                                            error:nil]
//     [NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]]
                              forType:@"Notes"
                             withName:@"Categories"
               inManagedObjectContext:self.prefsContext];
    
	// Current notes ids
    [NPDocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]
                                                            requiringSecureCoding:YES
                                                                            error:nil]
     //     [NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]]
                              forType:@"Notes"
                             withName:@"List"
               inManagedObjectContext:self.prefsContext];

    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)storeTextPreferencesSaving:(BOOL)save
{
    
    // the text edit preferences, they're stored application wide in user defaults
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
	[userDefaults setBool:[self.noteTextView smartInsertDeleteEnabled] forKey:@"smartCopyPaste"];
	[userDefaults setBool:[self.noteTextView isAutomaticQuoteSubstitutionEnabled] forKey:@"smartQuotes"];
	[userDefaults setBool:[self.noteTextView isAutomaticLinkDetectionEnabled] forKey:@"smartLinks"];
	[userDefaults setBool:[self.noteTextView isContinuousSpellCheckingEnabled] forKey:@"checkSpelling"];
	[userDefaults setBool:[self.noteTextView isGrammarCheckingEnabled] forKey:@"checkGrammar"];
    [userDefaults setBool:[self.noteTextView isAutomaticTextReplacementEnabled] forKey:@"textReplacement"];
    [userDefaults setBool:[self.noteTextView isAutomaticDashSubstitutionEnabled] forKey:@"smartDashes"];
    [userDefaults setBool:[self.noteTextView isAutomaticSpellingCorrectionEnabled] forKey:@"autoCorrectSpelling"];
    
    // ruler status, it's document specific
    [NPDocumentPreference setPrefBoolean:[self.noteTextView isRulerVisible]
                                 forType:@"Notes"
                                withName:@"RulerVisible"
                  inManagedObjectContext:self.prefsContext];
    
    // if save required, make sure prefs get saved in context
    if (save && self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }
    
}

- (void)saveSelectionRange
{
    
    NSRange selectedRange = self.noteTextView.selectedRange;
    NPNote *note = self.selectedNote;
    
    [self setSelectionRange:selectedRange
                    forNote:note
                     saving:YES];
    
//    if (!NSEqualRanges(selectedRange, note.selectedRange)) {
//        
//        // we don't want this action to be registered by the undo system
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager disableUndoRegistration];
//        
//        note.selectedRange = selectedRange;
//        // save right away
//        if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
//            [self.managedObjectContext save:nil];
//        }
//        
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager enableUndoRegistration];
//        
//    }
    
}

- (void)setSelectionRange:(NSRange)range forNote:(NPNote *)note saving:(BOOL)save
{
    
    if (!NSEqualRanges(range, note.selectedRange)) {
        
        // we don't want this action to be registered by the undo system
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        
        note.selectedRange = range;

//        if (save && self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
//            [self.managedObjectContext save:nil];
//        }
        
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];

        // but still need to inform the document that data is dirty
        [self.document updateChangeCount:NSChangeDone];
        
    }

}

- (void)setAttributedString:(NSAttributedString *)attributedString forNote:(NPNote *)note
{
    // we don't want this action to be registered by the undo system
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    
    note.attributedString = attributedString;
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
    // but still need to inform the document data is dirty
    [self.document updateChangeCount:NSChangeDone];
    
}

- (void)loadPreferences
{
  
    // the window settings
    NSString *savedWindowFrame = [NPDocumentPreference prefStringForType:@"Window"
                                                                withName:@"Frame"
                                                            defaultValue:nil
                                                  inManagedObjectContext:self.prefsContext];
    
    if (savedWindowFrame) {
		[self.window setFrameFromString:savedWindowFrame];
		// ensure window visibility
		[self.window validateWindowPosition];
    } else {
        [self.window setFrame:NSMakeRect(0.0, 0.0, 1000.0, 720.0) display:NO];
        [self.window center];
    }
    
//    CGFloat zoomFactor = [NPDocumentPreference prefIntegerForType:@"Window"
//                                                         withName:@"ZoomFactor"
//                                                     defaultValue:100
//                                           inManagedObjectContext:self.prefsContext] / 100.0;
//    // get the popup
//    NSToolbarItem *zoomTool = [[self.window toolbar] itemForIdentifier:kZoomToolIdentifier];
//    NSPopUpButton *zoomPopup = (NSPopUpButton *)zoomTool.view;
//    if (zoomPopup) {
//        [self zoomToFactor:zoomFactor];
//        [self updateZoomPopup:zoomPopup withFactor:zoomFactor];
//    }

    // the splitters settings
	[self loadSplitterFramesPreferences];
    
    // pro teaser counter
    NSInteger count = [NPDocumentPreference prefIntegerForType:@"Window"
                                                      withName:@"TeaserCounter"
                                                  defaultValue:0
                                        inManagedObjectContext:self.prefsContext];
    
    NSArray *teaseArray = @[NSLocalizedString(@"to edit and create custom tags", @"Tags Teaser"),
                            NSLocalizedString(@"to enable password protection", @"Password Teaser"),
                            NSLocalizedString(@"to open notes in separate windows", @"Separate Windows Teaser")];
    
    self.bottomBarController.proTeaserText.stringValue = teaseArray[count];
#ifdef REG_REQUIRED
#ifndef TIME_TRIAL
    if (!self.document.isCool) {
        self.bottomBarController.view.startingColor = [NSColor yellowColor];
    }
#endif
#endif

    count ++;
    if (count == teaseArray.count) {
        count = 0;
    }
    
    [NPDocumentPreference setPrefInteger:count
                                 forType:@"Window"
                                withName:@"TeaserCounter"
                  inManagedObjectContext:self.prefsContext];

    // prefs data
	NSData *data = nil;
	NSArray *array = nil;
    
	// notes sort
    data = [NPDocumentPreference prefBlobForType:@"Sidebar"
                                      withName:@"NotesSortDescriptors"
                                  defaultValue:nil
                        inManagedObjectContext:self.prefsContext];

	if (data) {

        @try {
            if (@available(macOS 11.0, *)) {
                array = [NSKeyedUnarchiver unarchivedArrayOfObjectsOfClass:NSSortDescriptor.class
                                                                  fromData:data
                                                                     error:nil];
            } else {
                // Fallback on earlier versions
                array = [NSKeyedUnarchiver unarchivedObjectOfClasses:[NSSet setWithArray:@[NSArray.class, NSSortDescriptor.class]]
                                                                  fromData:data
                                                                     error:nil];
            }
//            [NSKeyedUnarchiver unarchiveObjectWithData:data];
            // make sure we have proper custom sort descriptor
            for (id descriptor in array) {
                if (![descriptor isKindOfClass:[NPNotesArraySortDescriptor class]]) {
                    // invalidate the array
                    array = nil;
                    break;
                } else {
                    [(NPNotesArraySortDescriptor *)descriptor allowEvaluation];
                }
            }
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                // couldn't unarchive data, make sure array is nil
                array = nil;
            }
        }
        
	}
	
	if (!array || [array count] == 0) {
        // create the default descriptors here, this will ensure automatic sort will use our descriptor subclass
        NPNotesArraySortDescriptor *sort1 = [[NPNotesArraySortDescriptor alloc] initWithKey:kNoteTitleColumnIdentifier
                                                                                  ascending:YES
                                                                                   selector:@selector(localizedCaseInsensitiveCompare:)];
        NPNotesArraySortDescriptor *sort2 = [[NPNotesArraySortDescriptor alloc] initWithKey:kNoteCreatedColumnIdentifier
                                                                                  ascending:YES
                                                                                   selector:@selector(compare:)];
        NPNotesArraySortDescriptor *sort3 = [[NPNotesArraySortDescriptor alloc] initWithKey:kNoteModifiedColumnIdentifier
                                                                                  ascending:YES
                                                                                   selector:@selector(compare:)];
		array = @[sort1, sort2, sort3];
	}
	
    self.notesController.sortDescriptors = array;

    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];

    // text options stored on application wide basis
	[self.noteTextView setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
	[self.noteTextView setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
	[self.noteTextView setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
	[self.noteTextView setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
	[self.noteTextView setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
	[self.noteTextView setAutomaticTextReplacementEnabled:[userDefaults boolForKey:@"textReplacement"]];
	[self.noteTextView setAutomaticDashSubstitutionEnabled:[userDefaults boolForKey:@"smartDashes"]];
	[self.noteTextView setAutomaticSpellingCorrectionEnabled:[userDefaults boolForKey:@"autoCorrectSpelling"]];
    // ruler options stored on application wide basis, make ruler visible to create one
    [self.noteTextView setRulerVisible:YES];
    // set the ruler units
	[[[self.noteTextView enclosingScrollView] horizontalRulerView] setMeasurementUnits:[userDefaults stringForKey:kRulerUnitsKey]];
    // start with a hidden ruler
    [self.noteTextView setRulerVisible:NO];

    
    // ruler options stored on a document specific basis
    BOOL showRuler = [NPDocumentPreference prefBooleanForType:@"Notes"
                                                     withName:@"RulerVisible"
                                                 defaultValue:NO
                                       inManagedObjectContext:self.prefsContext];

    // must give some time to let the window appear and correctly update the notes list, (.25 seems to be enough, why? quien sabe...)
    double delayInSeconds = 0.25;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        
        // make sure to start with no control focused
        [self.window makeFirstResponder:nil];
        
        // set focus on the Note text field, needed to correctly display the ruler
        [self.window makeFirstResponder:self.noteTextView];

        if (showRuler) {
            // want a ruler
            [self.noteTextView setRulerVisible:showRuler];
        }
        
        if ([self.window.toolbar isVisible]) {
            // default focus on the search field, but only if toolbar is visible
            [self.window makeFirstResponder:self.searchField];
        }
        
        // load the lists preferences
        [self loadListsPreferences];
       
   });
    
}

- (void)loadSplitterFramesPreferences
{
    
    
    // get the string representing the rect containing the categories list pane
    NSString *rectString = [NPDocumentPreference prefStringForType:@"Splitter"
                                                        withName:@"CategoriesFrame"
                                                    defaultValue:nil
                                          inManagedObjectContext:self.prefsContext];
    
    if (rectString) {
        // get the rect from its string representation
        NSRect rect = NSRectFromString(rectString);
        float categoriesWidth = rect.size.width;
        
        if (categoriesWidth > 112) {
            // width is more than minimum, retrieve the lists pane split view and set the first divider width
            [self.listsSplitView setPosition:categoriesWidth ofDividerAtIndex:0];
        }
    }
    
    // now get the string representing the rect containing the notes list pane
    rectString = [NPDocumentPreference prefStringForType:@"Splitter"
                                                withName:@"NotesFrame"
                                            defaultValue:nil
                                  inManagedObjectContext:self.prefsContext];
    
    if (rectString) {        
        // get the rect from its string representation
        NSRect rect = NSRectFromString(rectString);
        float listsWidth = rect.size.width;
        if (listsWidth > 112 + 150) {
            // width is more than minimum, retrieve the main split view and set the first divider width
            [self.splitView setPosition:listsWidth ofDividerAtIndex:0];
        }
    }
    
    // was the list collapsed?
    BOOL listsCollapsed = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                          withName:@"ListsCollapsed"
                                                      defaultValue:NO
                                            inManagedObjectContext:self.prefsContext];
    
    if (listsCollapsed) {
        // collapse the lists pane
        [self toggleLists];
    }
    
    // was the tags bar visible?
    self.tagsBarVisible = (self.document.isCool ?
                           [NPDocumentPreference prefBooleanForType:@"Splitter"
                                                           withName:@"TagsBarVisible"
                                                       defaultValue:YES
                                             inManagedObjectContext:self.prefsContext] :
                           YES);
    
    if (!listsCollapsed && self.tagsBarVisible) {
        // hide the navigation bar
        [self.bottomBarController hideNavigationBarAnimating:NO];
        // show the tags bar
        [self.bottomBarController showBarAnimating:NO];
    }

    // the category list settings
    self.showNoCategory = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                          withName:@"ShowNoCategory"
                                                      defaultValue:YES
                                            inManagedObjectContext:self.prefsContext];
    self.showRecentNotesCategory = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                                   withName:@"showRecentNotesCategory"
                                                               defaultValue:YES
                                                     inManagedObjectContext:self.prefsContext];
    
    // the notes list columns settings
    [self.notesController.tableView setColumns:[NPDocumentPreference prefStringForType:@"Sidebar"
                                                                              withName:@"NotesColumns"
                                                                          defaultValue:nil
                                                                inManagedObjectContext:self.prefsContext]];
	
	// the notes list settings
	self.showNoteCreatedColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                                 withName:@"ShowNoteCreatedColumn"
                                                             defaultValue:YES
                                                   inManagedObjectContext:self.prefsContext];
    
    self.showNoteModifiedColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                                  withName:@"ShowNoteModifiedColumn"
                                                              defaultValue:YES
                                                    inManagedObjectContext:self.prefsContext];
    
    if (!self.preferencesInited) {
        // we're still initing so call trigger observation methods ourselves
        [self showRecentNotesCategoryChanged];
        [self showNoCategoryChanged];
        [self showNoteCreatedColumnChanged];
        [self showNoteModifiedColumnChanged];
    }
    
}

- (void)loadListsPreferences
{
    
    // pref data
    NSArray *array = nil;
    NSData *data = nil;
    NSArray *selectedObjects = nil;
    
    // Current categories ids
    data = [NPDocumentPreference prefBlobForType:@"Notes"
                                        withName:@"Categories"
                                    defaultValue:nil
                          inManagedObjectContext:self.prefsContext];
    
    if (data) {
        @try {
            if (@available(macOS 11.0, *)) {
                array = [NSKeyedUnarchiver unarchivedArrayOfObjectsOfClass:NSURL.class
                                                                  fromData:data
                                                                     error:nil];
            } else {
                // Fallback on earlier versions
                array = [NSKeyedUnarchiver unarchivedObjectOfClasses:[NSSet setWithArray:@[NSArray.class, NSURL.class]]
                                                            fromData:data
                                                               error:nil];
            }
//            [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                // couldn't unarchive data, make sure array is nil
                array = nil;
            }
        }
    }
    
    // ask the document to get the proper managed objects from their URI representations
    selectedObjects = [self.document managedObjectsFromIDURIArray:array];
    if (!selectedObjects || selectedObjects.count == 0) {
        // no saved categories found , make sure we start with the All Notes category selected
        selectedObjects = @[self.categoriesController.allNotesCategory];
    }
    
    // try to select the wanted categories, ignore the result
    [self selectCategories:selectedObjects scrollingToSelection:YES];
    
    // make sure to update the scopebar
    [self updateSearchScopeBarForCategories:selectedObjects];

    // reset prefs data
    array = nil;
    data = nil;
    selectedObjects = nil;

    // Search prefs
    // search mode (1 simple, 2 regex)
    self.searchMode = [NPDocumentPreference prefIntegerForType:@"Find"
                                                    withName:@"SearchMode"
                                                defaultValue:1
                                      inManagedObjectContext:self.prefsContext];
    self.searchMode = MIN(2, MAX(1, self.searchMode)); // make sure value within valid range
    
    // search style (1 found notes, 2 wrap around) -- disable this prefs setting
    self.searchStyle = (1|2);
    
    // search string
    self.searchString = [NPDocumentPreference prefStringForType:@"Find"
                                                     withName:@"SearchString"
                                                 defaultValue:@""
                                       inManagedObjectContext:self.prefsContext];
    
    // search scope
    self.searchScope = [NPDocumentPreference prefIntegerForType:@"Find"
                                                     withName:@"SearchScope"
                                                 defaultValue:0
                                       inManagedObjectContext:self.prefsContext];
    
    // get the search menu item whose tag corresponds to the search mode
    NSMenuItem *menuItem = [[self.searchField.cell searchMenuTemplate] itemWithTag:self.searchMode];
    // update our search field interface
    [self updateSearchField:self.searchField withMenuItem:menuItem];
    
    // Current notes ids
    data = [NPDocumentPreference prefBlobForType:@"Notes"
                                        withName:@"List"
                                    defaultValue:nil
                          inManagedObjectContext:self.prefsContext];
    
    if (data) {
        @try {
            if (@available(macOS 11.0, *)) {
                array = [NSKeyedUnarchiver unarchivedArrayOfObjectsOfClass:NSURL.class
                                                                  fromData:data
                                                                     error:nil];
            } else {
                // Fallback on earlier versions
                array = [NSKeyedUnarchiver unarchivedObjectOfClasses:[NSSet setWithArray:@[NSArray.class, NSURL.class]]
                                                            fromData:data
                                                               error:nil];
            }
//            array = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                // couldn't unarchive data, make sure array is nil
                array = nil;
            }
        }
        
    }
    
    // flag needed to start recording history items
    self.preferencesInited = YES;
    
    // make sure to start with no selection
    [self.notesController setSelectedObjects:@[]];
    
    BOOL result = NO;
    
    // ask the document to get the proper managed objects from their URI representations
    selectedObjects = [self.document managedObjectsFromIDURIArray:array];
    if (selectedObjects) {
        // try to reload saved selection
        result = [self selectNotes:selectedObjects scrollingToSelection:YES];
    }
    
    if (!result) {
        // no previous selection has been restored, try to get a selected note
        NPNote *note = self.selectedNote;
        if (note) {
            // check if we have some note selected on load and tell History Page controller about it
            [self.pageController navigateForwardToObject:note];
            // make sure to update the interface properly
            [self updateNoteText:note];
       }
    }
    
    CGFloat zoomFactor = [NPDocumentPreference prefIntegerForType:@"Window"
                                                         withName:@"ZoomFactor"
                                                     defaultValue:100
                                           inManagedObjectContext:self.prefsContext] / 100.0;
    // get the popup
    NSToolbarItem *zoomTool = [[self.window toolbar] itemForIdentifier:kZoomToolIdentifier];
    NSPopUpButton *zoomPopup = (NSPopUpButton *)zoomTool.view;
    if (zoomPopup) {
        [self zoomToFactor:zoomFactor];
        [self updateZoomPopup:zoomPopup withFactor:zoomFactor];
    }
    
    if (self.searchString.length > 0) {
        // there's a string to be searched
        [self filterNotes:self.searchString keepSelection:NO];
    }

}

#pragma mark -  events handling

- (void)documentWillClose {

    // remove here observation of document since dealloc may be too late
    [self removeObservations];
    
    // stop the array controllers oberving
    self.categoriesController.ignoreObservation = YES;
    self.notesController.ignoreObservation = YES;

    // if focus is in Note text we may need to save the selection range
    BOOL shouldSaveSelectionRange = (self.window.firstResponder == self.noteTextView);
    
    if (shouldSaveSelectionRange && [self.registeredEditors containsObject:self.noteTextView]) {
        // Note text is being edited so the selection range will be saved when committing
        shouldSaveSelectionRange = NO;
    }
    
    if (shouldSaveSelectionRange) {
        // still need to save the selection range, let's do it now
        [self saveSelectionRange];
    }
    
    // save the document status here
    [self savePreferences];

}

- (void)noteSelectionChanged
{
    
    if (!self.preferencesInited) {
        // preferences not inited yet, just ignore the event
        return;
    }

    NPNote *lastSelectedNote = self.lastSelectedNote;
    
    // beware, the selectedNoteChanged will set the lastSelectedNote object as appropriate and MUST be always called here
    BOOL selectedNoteChanged = [self selectedNoteChanged];
    
    if (!selectedNoteChanged && !self.searchInProgress) {
        // ignore the event if the new selection relates to the same note object selected before
        // but don't ignore it if there's some search in progress since we may need to change the selected text range and give a visual feedback
        // just make sure to handle the scope bar
        [self handleScopeBarWithRange:self.noteTextView.selectedRange];
        return;
    }
    
    if (([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)) {
        
        // if Option key pressed update the notes to check for hilite in the Categories controller
        self.categoriesController.notesToCheckIfContained = self.notesController.selectedObjects;
        
    }
    
    // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
    [self.noteTextView setSelectedRange:NSMakeRange(0, 0)];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        // check the usage of last selected note text storage
        if (![self.document hasWindowForNote:lastSelectedNote]) {
            NSUndoManager *undoManager = lastSelectedNote.undoManager;
            if (!(undoManager.canUndo || undoManager.canRedo)) {
                // nobody is using its text storage, free its memory
                if (!(floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_11)) {
                    [lastSelectedNote.textStorage removeLayoutManager:self.noteTextView.layoutManager];
                }
                lastSelectedNote.textStorage = nil;
            }
        }
        
        // take care to trigger the observation notification in our document
//        [self.document willChangeValueForKey:@"selectedNote"];
        
        if (self.noteTextView.editingViewController.popoverVisible) {
            // close the image editor if it's in use
            [self.noteTextView.editingViewController cancelEdit];
        }
        
        [self updateNoteText:[self selectedNote]];
        
        // take care to trigger the observation notification in our document
//        [self.document didChangeValueForKey:@"selectedNote"];
        

    });
//    
//    // check the usage of last selected note text storage
//    if (![self.document hasWindowForNote:lastSelectedNote]) {
//        NSUndoManager *undoManager = lastSelectedNote.undoManager;
//        if (!(undoManager.canUndo || undoManager.canRedo)) {
//            // nobody is using its text storage, free its memory
//            [lastSelectedNote.textStorage removeLayoutManager:self.noteTextView.layoutManager];
//            lastSelectedNote.textStorage = nil;
//        }
//    }
//
//    // take care to trigger the observation notification in our document
//    [self.document willChangeValueForKey:@"selectedNote"];
//    
//    if (self.noteTextView.editingViewController.popoverVisible) {
//        // close the image editor if it's in use
//        [self.noteTextView.editingViewController cancelEdit];
//    }
//
////    if (!self.swipeNavigating) {
//        // update the note text here unless we're swiping, in which case the text will be updated once the swiping animation is complete;
//        // this to make sure that any visual feedback will be correctly displayed
//    [self updateNoteText:[self selectedNote]];
//
////    }
//    
//    // save here for selection persistence
//    //    [self saveSelectionPreferences];
//
//    // take care to trigger the observation notification in our document
//    [self.document didChangeValueForKey:@"selectedNote"];
//
}

//- (void)noteStylesChanged
//{
//    if (self.document.undoingNoteChanges) {
//        // this was due to an undo/redo operation
//        [self refreshNoteText];
//    }
//    
//}

- (void)categorySelectionChanged
{

    if ([self.categoriesController.selectedObjects isEqualToArray:self.lastSelectedCategories]) {
        // ignore same selection to avoid unnecessary interface updates
        return;
    }

    // remove observation on previously selected categories name
    NSIndexSet *allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.lastSelectedCategories count])];
    [self.lastSelectedCategories removeObserver:self
                                     fromObjectsAtIndexes:allIndexes
                                     forKeyPath:@"categoryName"];
    
    // update the property
    self.lastSelectedCategories = self.categoriesController.selectedObjects;
    
    // add observation on selected categories name
    allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.lastSelectedCategories count])];
    [self.lastSelectedCategories addObserver:self
                          toObjectsAtIndexes:allIndexes
                                  forKeyPath:@"categoryName"
                                     options:NSKeyValueObservingOptionOld
                                     context:KVO_CONTEXT_CATEGORY_NAME_CHANGED];
    
    if (!self.preferencesInited) {
        // preferences not inited yet, just ignore the event
        return;
    }

    // take care to trigger the observation notification in our document
    [self.document willChangeValueForKey:@"selectedCategories"];
    
//    if (!self.categoriesController.searchScopeCategories) {
    
    if (self.searchString.length > 0) {
        
        if (!([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)) {
            
            // if not Option key pressed reset the search string
            [self resetSearchIgnoringString:NO];
            
        } else {
            
            // keep on searching but only in the selected categories
            [self resetSearchIgnoringString:YES];
            
        }
        
    }
    
    // make sure to refresh the notes list
    // this call will also remove any note added to the notesToIncludeInFilter array of the Notes controller
//    if (!self.searchInProgress) {
//        [self filterNotes:self.searchString keepSelection:YES];
//    }
    
    
    // make sure the scopebar interface reflects the category selection
    [self updateSearchScopeBarForCategories:self.categoriesController.selectedObjects];
    
//    if ([self.bottomBarController isBarVisible]) {
//        
//        // trick to force refresh on the tags token field
//        [self.categoriesTokenField setTokenStyle:NSPlainTextTokenStyle];
//        [self.categoriesTokenField setTokenStyle:NSDefaultTokenStyle];
//        [self.categoriesTokenField setNeedsDisplay];
//
//    }

    // take care to trigger the observation notification in our document
    [self.document didChangeValueForKey:@"selectedCategories"];

//    }
    
    // save here for selection persistence
//    [self saveSelectionPreferences];

}

- (void)showNoteCreatedColumnChanged
{
    
    [self.notesController setNoteCreatedColumnVisible:self.showNoteCreatedColumn];
    
//    [self saveSidebarPreferences];
    
}

- (void)showNoteModifiedColumnChanged
{
    
    [self.notesController setNoteModifiedColumnVisible:self.showNoteModifiedColumn];

//    [self saveSidebarPreferences];

}

- (void)showRecentNotesCategoryChanged
{

    self.categoriesController.showRecentNotesCategory = self.showRecentNotesCategory;
    
//    [self saveSidebarPreferences];

}

- (void)showNoCategoryChanged
{
    
    self.categoriesController.showNoCategory = self.showNoCategory;
    
//    [self saveSidebarPreferences];

}

- (void)coolStateChanged
{
    
    if (self.document.isCool) {
        
        [self insertCoolToolbarItems];
#ifndef TIME_TRIAL
        [self removeTitlebarTeaser];
        self.bottomBarController.view.startingColor = [NSColor clearColor];
#endif // TIME_TRIAL
        
    } else {
        
        [self removeCoolToolbarItems];
#ifndef TIME_TRIAL
        [self insertTitlebarTeaser];
        self.bottomBarController.view.startingColor = [NSColor yellowColor];
#endif // TIME_TRIAL

    }

    // make sure the tags bar is visible
    if (!self.tagsBarVisible) {
        [self toggleTagsBar:nil];
    }
    [self.bottomBarController.view setNeedsDisplay:YES];
    
    // take care to update the Note info window if visible
    [self.document updateSelectionForProvider:self];

}

#pragma mark - Interface handling

// public

- (BOOL)hasAvailableNotes
{
    
	// if at least 1 note is available, useful for fine tuning menus in bindings
    return ([self.notesController.arrangedObjects count] > 0);
    
}

- (BOOL)hasAvailableNotesAndCategorySelected
{
    
    // if we have at least 1 note and selected some category, useful for fine tuning menus in bindings
	return [self hasAvailableNotes] && [self.categoriesController plainCategorySelected];
    
}

- (BOOL)isNoteSelected
{
    
	// if we have at least 1 note selected
    return (self.notesController.selectionIndexes.count > 0);
    
}

- (BOOL)isNoteClicked
{
	
	// if we have clicked some note, useful for fine tuning menus in bindings
	return [self.notesController clickedRow] != -1;
	
}

- (BOOL)isNoteClickedAndCategorySelected
{
	
	// if we have clicked some note and selected some category, useful for fine tuning menus in bindings
	return [self isNoteClicked] && [self.categoriesController plainCategorySelected];
	
}

- (BOOL)isSearchScopeBarHidden
{

    return [self.searchScopeBarController scopeBarHidden];
    
}

- (NSArray *)coolItems
{
    
    return @[kTagsToolIdentifier,
             kLockToolIdentifier,
             kImageToolIdentifier,
             kInfoToolIdentifier];
    
}

- (void)insertCoolToolbarItems
{
    
    NSToolbar *toolbar = self.window.toolbar;
    
    NSMutableArray *itemIdentifiers = [NSMutableArray arrayWithCapacity:toolbar.items.count];
    for (NSToolbarItem *item in toolbar.items) {
        [itemIdentifiers addObject:item.itemIdentifier];
    }
    
    NSMutableArray * __autoreleasing allowedItems = nil;
    
    NSUInteger index = [self guessedInsertionIndexForToolbarItemIdentifiers:[self coolItems]
                                                                  intoItems:itemIdentifiers
                                                         allowedIdentifiers:&allowedItems
                                                            insertionOption:@{kToolbarInsertionPreferredLocationKey: @(5),
                                                                              kToolbarInsertionPreferredAdjacentIdentifierKey: kDeleteToolIdentifier}];
    
    if (index != NSNotFound) {
        // we want to enclose the items to be inserted between two flexible spaces
        // check for a flexible space at the insertion point
        if (itemIdentifiers.count > index) {
            // we're not at the end of the array, look forward for a flexible space
            if ([itemIdentifiers[index] isEqualToString:NSToolbarFlexibleSpaceItemIdentifier]) {
                // there it is, increment the insertion index
                index++;
                // check for another flexible space at the new insertion point
                if (itemIdentifiers.count > index) {
                    // we're still not at the end of the array, look forward for a flexible space
                    if (![itemIdentifiers[index] isEqualToString:NSToolbarFlexibleSpaceItemIdentifier]) {
                        // no space, we'll add one
                        [allowedItems addObject:NSToolbarFlexibleSpaceItemIdentifier];
                    }
                }
            } else {
                // no space, we'll insert one at beginning and add one at end
                [allowedItems insertObject:NSToolbarFlexibleSpaceItemIdentifier atIndex:0];
                [allowedItems addObject:NSToolbarFlexibleSpaceItemIdentifier];
            }
        }
        
        // insert items at index
        // make a range starting at index and as long as the count of items to be inserted
        NSRange range = NSMakeRange(index, allowedItems.count);
        // create an index set with this range
        NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
        // get first index in set
        index = indexes.firstIndex;
        for (NSString *identifier in allowedItems) {
            // insert item at index
            [toolbar insertItemWithItemIdentifier:identifier atIndex:index];
            // get next index
            index = [indexes indexGreaterThanIndex:index];
        }
    }

}

- (void)removeCoolToolbarItems
{

    for (NSString *identifier in [self coolItems]) {
        [self.window.toolbar removeItemWithIdentifier:identifier];
    }
    
}

- (void)insertTitlebarTeaser
{
    NPTitlebarTeaserController *teaser = [[NPTitlebarTeaserController alloc] init];
    [self.window addTitlebarAccessoryViewController: teaser];
}

- (void)removeTitlebarTeaser
{
    [self.window removeTitlebarAccessoryViewControllerAtIndex: 0];
}

//- (void)removeLockToolbarItem
//{
//
//    [self.window.toolbar removeItemWithIdentifier:kLockToolIdentifier];
//
//}
//
//- (void)removeEditImageToolbarItem
//{
//
//    [self.window.toolbar removeItemWithIdentifier:kImageToolIdentifier];
//
//}
//
//- (void)removeTagToolbarItem
//{
//    
//    [self.window.toolbar removeItemWithIdentifier:kTagsToolIdentifier];
//    
//}

//- (void)setOpenInSeparateWindowMenuHidden:(BOOL)hidden
//{
//    
//    NSMenu *notesMenu = self.notesController.tableView.menu;
//    NSMenuItem *item = [notesMenu itemWithTag:kNotesListContextMenuOpenSeparateWindowTag];
//    [item setHidden:hidden];
//    
//}

- (void)refreshNoteText
{
    
    // get the current selected Note object
//    NPNote *note = [self selectedNote];
    
    // refresh the Note text view with contents of the Note object
    [self.noteTextView saveSelection];
    [self.noteItem refreshTextStorage];
    [self.noteTextView loadSelection];

//    [self setNoteText:note];
    
    
}

// private
- (void)setTextStorage:(NSTextStorage *)textStorage
{
    
    static NSTextStorage *emptyStorage = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        emptyStorage = [[NSTextStorage alloc] initWithString:@""];
    });

    // make sure to clear any selected range
    self.noteTextView.selectedRange = NSMakeRange(0, 0);
    // split text storage from layout manager
    [self.noteTextView.textStorage removeLayoutManager:self.noteTextView.layoutManager];
    // stick the passed text storage into our layout manager
    [[self.noteTextView layoutManager] replaceTextStorage:(textStorage ? textStorage : emptyStorage)];

    // emergency patch, avoid it if possible
//    @try {
//        // stick the passed text storage into our layout manager
//        [[self.noteTextView layoutManager] replaceTextStorage:(textStorage ? textStorage : emptyStorage)];
//    }
//    @catch (NSException *exception) {
//        
//        if (exception.name == NSRangeException) {
//            // try to recover clearing any selected range
//            NSLog(@"Invalid range setting text storage, %@", exception.reason);
//            self.noteTextView.selectedRange = NSMakeRange(0, 0);
//        } else {
//            // don't know what happens, rethrow
//            @throw;
//        }
//        
//    }
    
    
}

- (void)setNoteText:(NPNote *)note
{

    if (note) {
        
        // make sure to provide a clean slate for undos
//        [self.noteTextView.undoManager removeAllActionsWithTarget:self.noteTextView.textStorage];
        
        if (![self.document hasWindowForNote:note]) {
            // the note text storage may need a refresh
            [note refreshTextStorage];
        }
        
        // put the note contents on display
        [self setTextStorage:note.textStorage];
//        [self.noteTextView.textStorage setAttributedString:note.attributedString];
        
        if (self.noteTextView.string.length == 0) {
            // set default style for empty string
            NSDictionary *styleAttributes = self.document.defaultStringAttributes;
            [self.noteTextView setFont:styleAttributes[NSFontAttributeName]];
            [self.noteTextView setTextColor:styleAttributes[NSForegroundColorAttributeName]];
            // set default alignment
            [self.noteTextView setAlignment:NSTextAlignmentNatural];
        } else {
            // wait a cycle to give time for loading the text into the view
            double delayInSeconds = 0.1;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                
                // take care to update the Note info window if visible
                [self.document updateSelectionForProvider:self];
                
                // Update the text selection according to the value stored in the Note object
                [self updateSelectionInNote:(NPNote *)note];
                
            });            
        }

        
    } else {
        
        [self setTextStorage:nil];
        
    }

}

- (void)updateNoteText:(NPNote *)note
{
    
    // at first, update the message displayed on top of the Note text field
    [self updateNoteMessage];
    
//    id pageControllerObject = (note ? note : [NSNull null]);
//    
//    if (!self.swipeNavigating) {
//        // we're not swiping, so take care of page controller here
//        // init a flag
//        BOOL navigate = NO;
//        if (self.pageController.arrangedObjects.count == 0) {
//            if (note) {
//                // empty page controller so we must record this note
//                navigate = YES;
//            }
//        } else if (self.pageController.arrangedObjects[self.pageController.selectedIndex] != pageControllerObject) {
//            // this note is not the one currently selected in the page controller so we must record it
//            navigate = YES;
//        } else {
//            // this note is the one currently selected in the page controller so we don't want to record it again
//            //                NSLog(@"Note '%@' already in History", [(NPNote *)note noteTitle]);
//        }
//        
//        if (navigate) {
//            // record this note in the page controller, before updating the note text
//            [self.pageController navigateForwardToObject:pageControllerObject];
//        }
//        
//    }

    if (note) {
        
        if (!self.swipeNavigating) {
            // we're not swiping, so take care of page controller here
            // init a flag
            BOOL navigate = NO;
            if (self.pageController.arrangedObjects.count == 0) {
                // empty page controller so we must record this note
                navigate = YES;
            } else if (self.pageController.arrangedObjects[self.pageController.selectedIndex] != note) {
                // this note is not the one currently selected in the page controller so we must record it
                navigate = YES;
            } else {
                // this note is the one currently selected in the page controller so we don't want to record it again
//                NSLog(@"Note '%@' already in History", [(NPNote *)note noteTitle]);
            }
            
            if (navigate) {
                // record this note in the page controller, before updating the note text
                [self.pageController navigateForwardToObject:note];
            }
            
        }
        
        // put the note contents on display
        [self setNoteText:note];
        
    } else {
        // no note selected
        
        // clear text storage
        [self setTextStorage:nil];
        // handle the scope bar
        [self handleScopeBarWithRange:NSNotFoundRange];
        // update the Note info window if visible
        [self.document updateSelectionForProvider:self];
        
    }

}

- (void)updateNoteMessage
{
	// the message to display and if it's required
    
	// init a flag
	BOOL displayMessage = NO;
    // init a string
	NSString *message = nil;
    // count how many Note objects are selected
    NSInteger noteSelectionCount = self.notesController.selectedObjects.count;
    
	if (noteSelectionCount > 1) {
		
		// more than 1 note selected requires message display
		displayMessage = YES;
		[self.messageView setFont:[NSFont boldSystemFontOfSize:18]];
        [self.messageView.cell setBackgroundStyle:NSBackgroundStyleRaised];
        message = [NSString stringWithFormat:NSLocalizedString(@"%ld notes selected", @"Notes Selected Message"), (long)noteSelectionCount];
		
	} else if (noteSelectionCount == 0) {
		
		// no note selected requires message display
		displayMessage = YES;
		[self.messageView setFont:[NSFont boldSystemFontOfSize:18]];
        [self.messageView.cell setBackgroundStyle:NSBackgroundStyleRaised];
		message = [NSString stringWithFormat:NSLocalizedString(@"no note selected", @"No Note Selected Message"), noteSelectionCount];
        
//        if ([self.notesController.arrangedObjects count] == 0) {
//            message = [message stringByAppendingString:NSLocalizedString(@"\n(Click the “+” button at the bottom of the Note list to add a new note)", @"Add note tip")];
//        }
		
	}
	
	if (message && ![self.messageOnNote isEqualToString:message]) {
		// this will trigger KVO for updating related interface
		self.messageOnNote = message;
	}
	
    // this will trigger KVO for updating related interface
    self.shouldDisplayMessageOnNote = displayMessage;
	
}

- (void)updateSelectionInNote:(NPNote *)note
{
    
    // make sure the wanted note is selected
    if (note != [self selectedNote]) {
        return;
    }
    
    // get stored range, this is set in findStringInNotes
    NSRange matchedRange = self.storedMatchedRange;
    // reset stored range
    self.storedMatchedRange = NSNotFoundRange;
    
    if (self.searchString.length > 0) {
        // we got a string to search for
        
        if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
            // not a valid range, let's look for a proper one
            
            // the string into which the search will be performed - get it from the Note object
            NSString *sourceString = note.noteText;
            NSUInteger textLength = [sourceString length];
            
            matchedRange = [self findString:self.searchString
                                   inString:sourceString
                                 searchMode:self.searchMode
                                      range:NSMakeRange(0, textLength)
                             backwardSearch:NO];

        }
        
    } else {
        // no string to search for, just pick the value stored in the Note object
        matchedRange = note.selectedRange;
        
    }
    
    // this will also take care to select and hilite appropriately the passed range
    [self handleScopeBarWithRange:matchedRange];

}

- (void)selectRange:(NSRange)range hilite:(BOOL)hilite
{

    if (!NSEqualRanges(range, NSNotFoundRange)) {
        // passed range is to be checked
        @try {
            NSInteger textLength = self.noteTextView.string.length;
            if (textLength < range.location + range.length) {
                // invalid range, out of text length boundaries
                return;
            }
            
            // select the range in the Note text
            self.noteTextView.selectedRange = range;
            
            // make it visible to the user
            [self.noteTextView scrollRangeToVisible:range];

            if (hilite) {
                // highlight it
                [self.noteTextView showFindIndicatorForRange:range];
            }
            
        }
        @catch (NSException *e) {
            // something wrong, just put selection on top
            if ([e.name isEqualToString:NSRangeException]) {
                self.noteTextView.selectedRange = NSMakeRange(0, 0);
            }
        }
    }
	
}

- (void)handleScopeBarWithRange:(NSRange)matchedRange
{
    
    if (self.searchString.length > 0) {
        // We are searching for a string
        if ([self.searchScopeBarController scopeBarHidden]) {
            // make sure we're not already toggling
            if (![self.searchScopeBarController scopeBarAnimating]) {
                
                // show the scopebar and hilite the match with some delay after its animation is performed
                [self.searchScopeBarController.view toggleAnimating:YES
                                              withCompletionHandler:^{
                                                  double delayInSeconds = 0.1;
                                                  dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
                                                  dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                                                      
                                                      [self selectRange:matchedRange hilite:YES];
                                                      
                                                  });
                                                  
                                              }];
            }
        } else {
            // Scope bar is already visible, no need to animate still hilite the match with some delay
            double delayInSeconds = 0.1;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                
                [self selectRange:matchedRange hilite:YES];
                
            });
        }
    } else if (![self.searchScopeBarController scopeBarHidden]) {
        // no string to search, need to hide the scope bar
        // make sure we're not already toggling
        if (![self.searchScopeBarController scopeBarAnimating]) {
            
            // hide the scopebar and hilite the match with some delay after its animation is performed
            [self.searchScopeBarController.view toggleAnimating:YES
                                          withCompletionHandler:^{
                                              
                                              [self selectRange:matchedRange hilite:NO];
                                              
                                          }];
        }
    } else {
        // Scope bar is already hidden, no need to animate still hilite the match with some delay
        double delayInSeconds = 0.1;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            
            [self selectRange:matchedRange hilite:NO];
            
        });
    }
    
}

- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem
{
    
    // update the check marks on menu items
    
    // the unselected menu item
    [[menuItem.menu itemWithTag:(self.searchMode == searchModeEasy ? searchModeRegex : searchModeEasy)] setState:NSControlStateValueOff];
    
    // the selected menu item
    [menuItem setState:NSControlStateValueOn];
    
    // set the proper placeholder for the Search field
    [self.searchField.cell setPlaceholderString:[menuItem title]];
    
}

- (void)updateSearchScopeBarForCategories:(NSArray *)categories
{
	
    [self.searchScopeBarController updateSearchScopeBarForCategories:categories];
    
}

- (void)handleRulerUnitsChange:(NSNotification *)aNotification
{
	
	// the prefs window will notify us for ruler units change
	[[[self.noteTextView enclosingScrollView] horizontalRulerView] setMeasurementUnits:[[aNotification userInfo] objectForKey:kRulerUnitsKey]];
	
}

- (void)setLockImage:(BOOL)value
{

	// Update interface
	NSToolbarItem *lockTool = [[self.window toolbar] itemForIdentifier:kLockToolIdentifier];
	if (lockTool) {
        [self setLockImage:value forToolbarItem:lockTool];
	}
    
}

- (void)setLockImage:(BOOL)value forToolbarItem:(NSToolbarItem *)item
{
    NSImage *lockImage = nil;
    if (@available(macOS 11.0, *)) {
        if (value) {
            lockImage = [NSImage imageWithSystemSymbolName:@"lock"
                               accessibilityDescription:nil];
        } else {
            lockImage = [NSImage imageWithSystemSymbolName:@"lock.open"
                               accessibilityDescription:nil];
        }
    } else {
        if (value) {
            lockImage = [NSImage imageNamed:NSImageNameLockLockedTemplate];
        } else {
            lockImage = [NSImage imageNamed:NSImageNameLockUnlockedTemplate];
        }
    }
    [item setImage:lockImage];
}

#pragma mark Interface Validation

#pragma mark Menu Delegate
// we're the delegate of the history menu and share menu

- (NSInteger)numberOfItemsInMenu:(NSMenu *)menu
{

    if (menu == [[self document] historyMenu]) {
        // get the needed info from the page controller
        return [[self pageController] numberOfItemsInHistoryMenu:menu];
        
    } else {
        // must be the share menu
        
#ifdef REG_REQUIRED
        // share only via email for unregistered apps
        if (!self.document.isCool) {
            // make sure service is available
            NSSharingService *sharingService = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
            return (sharingService ? 1 : 0);
        }
#endif
        
        return [[NSSharingService sharingServicesForItems:@[@""]] count];
        
    }

    return 0;
    
}

- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel
{

	if (shouldCancel) {
		// we don't need to show the menu, just remove all items after the one passed
		for (NSInteger i = [menu numberOfItems]; i >= index; i--) {
			[menu removeItemAtIndex:i];
		}
		return NO;
	}

    if (menu == [[self document] historyMenu]) {
        // update the passed menu, get the needed info from the history controller
        [[self pageController] menu:menu
                         updateItem:item
                            atIndex:index
                       shouldCancel:NO];
        
    } else {
        
        // must be the share menu
//        BOOL menuActive = (self.isNoteSelected && [self selectedString] != nil);
        
#ifdef REG_REQUIRED
        // share only via email for unregistered apps
        if (!self.document.isCool) {

            NSSharingService *sharingService = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
            item.title = sharingService.title;
            item.image = sharingService.image;
            item.representedObject = sharingService;
            item.action = @selector(shareFromService:);
            item.target = self;

            return YES;
            
        }
#endif
        
        NSSharingService *sharingService = [[NSSharingService sharingServicesForItems:@[@""]] objectAtIndex:index];
        
        item.title = sharingService.title;
        item.image = sharingService.image;
        item.representedObject = sharingService;
        item.action = @selector(shareFromService:);
        item.target = self;
//        [item setEnabled:menuActive];
    
    }

	return YES;
	
}

#pragma mark - Menu handling

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    
//    NSLog(@"Action: %@", NSStringFromSelector(menuItem.action));
 
    if (menuItem.action == @selector(exportSelectedNotes:)) {
        
        NSInteger count = self.selectedNotes.count;
        NSString *title;
        
        if (count > 1) {
            title = NSLocalizedString(@"Export Notes…", @"Export Notes Menu Action");
        } else {
            title = NSLocalizedString(@"Export Note…", @"Export Note Menu Action");
        }
        
        menuItem.title = title;
        
        return count > 0;
        
    }
    
    if (menuItem.action == @selector(exportFoundNotes:)) {
        // enable export only if some note is found
        return self.hasAvailableNotes;
    }

    // handled via bindings
//    if (menuItem.action == @selector(addNote:)) {
//        // enable note add only if the note controller can add
//        return [self.notesController canAdd];
//    }
    
    if (menuItem.action == @selector(deleteSelectedNotes:)) {
        menuItem.title = [self titleForDeleteMenu];
        // enable selection deletion only if some note is selected
        return [self.notesController canDelete];
    }
    
    if (menuItem.action == @selector(deleteFoundNotes:)) {
        // enable deletion only if the controller allows for it
        return [self.notesController canDelete];
    }
    
    if (menuItem.action == @selector(duplicateSelectedNotes:)) {
        // enable selection duplicate only if some note is selected
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(renameNote:)) {
        // enable note renaming only if some note is selected
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(openSelectedNotesInSeparateWindow:)) {
        // enable open selection in separate window only if some note is selected
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(shareFromService:)) {
        // enable open selection in separate window only if some note is selected
        return self.isNoteSelected;
    }
    
    if ([menuItem action] == @selector(navigate:) ||
        [menuItem action] == @selector(clearHistory:)) {
        // ask the Page controller how to handle the navigation menu
        return [self.pageController validateUserInterfaceItem:menuItem];
    }
    
    if ([menuItem action] == @selector(toggleShowRecentNotesCategory:)) {
        // update the check mark
        menuItem.state = self.showRecentNotesCategory;
    }

    if ([menuItem action] == @selector(toggleShowNoCategory:)) {
        // update the check mark
        menuItem.state = self.showNoCategory;
    }
    
    if ([menuItem action] == @selector(toggleShowNoteCreatedColumn:)) {
        // update the check mark
        menuItem.state = self.showNoteCreatedColumn;
    }
    
    if ([menuItem action] == @selector(toggleShowNoteModifiedColumn:)) {
        // update the check mark
        menuItem.state = self.showNoteModifiedColumn;
    }
    
    // handle lists visibility
	if ([menuItem action] == @selector(toggleLists:)) {
        // update the title
		[menuItem setTitle:[self.splitView isSubviewCollapsed:self.splitView.subviews[0]] ?
		 NSLocalizedString(@"Show Sidebar", @"Show Sidebar Title") :
		 NSLocalizedString(@"Hide Sidebar", @"Hide Sidebar Title")];
		
	}

    // handle tag bar visibility
    if (menuItem.action == @selector(toggleTagsBar:)) {
        
        // update the title
		[menuItem setTitle:self.tagsBarVisible ?
		 NSLocalizedString(@"Hide Tags", @"Hide Tags") :
		 NSLocalizedString(@"Show Tags", @"Show Tags")];
        
        // Tags bar menu item enabled only if lists not collapsed
        return !self.listsCollapsed;
        
    }

    // handle notes sort
	if ([menuItem action] == @selector(setNotesSortDescriptors:)) {
		
        // get the identifier of the sorted column
		NSString *notesSortColumnIdentifier = [[[self.notesController sortDescriptors] objectAtIndex:0] key];
		// set the appropriate tag
        NSInteger tag = 0;
		if ([notesSortColumnIdentifier isEqualToString:@"noteCreated"]) {
			tag = 1;
		} else if ([notesSortColumnIdentifier isEqualToString:@"noteModified"]) {
			tag = 2;
		}
		
        // update the check mark
        [menuItem setState:([menuItem tag] == tag ? NSControlStateValueOn : NSControlStateValueOff)];
		
	}
    
    if ([menuItem action] == @selector(setDefaultStyle:)) {
        // flag the focus status of the Note text
        BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
        // enable style menu if Note text has focus
        return focusOnNoteText;
    }
    
    if ([menuItem action] == @selector(increaseZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable increase zoom menu if not max already
        return zoomFactor < 4.0;
    }

    if ([menuItem action] == @selector(decreaseZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable decrease zoom menu if not min already
        return zoomFactor > 0.25;
    }
    
    if ([menuItem action] == @selector(resetZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable reset zoom menu if not actual size already
        return zoomFactor != 1.0;
    }

    if ([menuItem action] == @selector(setZoom:)) {
        // get current zoom as integer
        NSInteger zoomFactor = (NSInteger)(floor(self.noteTextView.zoomFactor * 100));
        // get the menu title as integer
        NSInteger menuZoomFactor = [[menuItem.title substringToIndex:menuItem.title.length - 1] integerValue];
        // set state on if zooms match
        menuItem.state = (zoomFactor == menuZoomFactor);
    }

    return YES;
    
}

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    
//	if ([[theItem itemIdentifier] isEqualToString:kNewNoteToolIdentifier]) {
//        // enable style tools if Note text has focus
//		return [self.notesController canAdd];
//	}

    if ([[theItem itemIdentifier] isEqualToString:kTagsToolIdentifier]) {
        // Tags toolbar item enabled only if lists not collapsed
		return !self.listsCollapsed;
	}

    // flag the focus status of the Note text
    BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
    
	if ([[theItem itemIdentifier] isEqualToString:kDefaultStyleToolIdentifier]) {
        // enable style tools if Note text has focus
		return focusOnNoteText;
	}
	
	if ([[theItem itemIdentifier] isEqualToString:kTextSizeToolIdentifier]) {
        // enable size tools if Note text has focus
		return focusOnNoteText;
	}
	
	if ([[theItem itemIdentifier] isEqualToString:kShareToolIdentifier]) {
        // enable share tools if Note text has focus
		return [self isNoteSelected];
	}
    
// 	if ([[theItem itemIdentifier] isEqualToString:kRulerToolIdentifier]) {
//        // enable ruler tool if Note text has focus
//		return focusOnNoteText;
//	}
    
//	if ([[theItem itemIdentifier] isEqualToString:kImageToolIdentifier]) {
//        // enable image tool if Note text has focus
//        if (focusOnNoteText) {
//            
//            return ([self.noteTextView indexOfSelectedImage] != nil);
//
//        } else {
//            
//            return NO;
//        
//        }
//        
//	}
    
    // never called here since we're not its target
//	if ([[theItem itemIdentifier] isEqualToString:kSpellCheckToolIdentifier]) {
//		return focusOnNoteText;
//	}
	
	return theItem.isEnabled;
	
}

#pragma mark - data handling

// private

- (NSArray *)selectedURIsInController:(NPManagedObjectsArrayController *)controller
{
    
    return [controller selectedObjectsIDURIRepresentations];
    
}

- (BOOL)selectObjects:(NSArray *)objects inController:(NSArrayController *)controller
{
    
    NSArray *arrangedObjects = controller.arrangedObjects;
    BOOL objectsAvailable = [arrangedObjects containsObjects:objects];
    
    if (objectsAvailable) {
        // controller may abort the selection change
        objectsAvailable = [controller setSelectedObjects:objects];
    }
    
    return objectsAvailable;
    
}

// public

- (NPDocument *)document
{
    
    // override to cast our document object to its proper subclass
    return (NPDocument *)[super document];
    
}

- (NSManagedObjectContext *)prefsContext
{
    
    return [self document].prefsContext;
    
}

- (NSManagedObjectContext *)managedObjectContext
{
    
    return [self document].managedObjectContext;
    
}

#pragma mark - Search handling

// accessors for search scope property
- (searchScope)searchScope
{
    
    return self.categoriesController.searchScope;
    
}

- (void)setSearchScope:(searchScope)value
{
    
    if (self.searchString.length > 0) {
        // some string being searched, we want to remember this value
        self.storedSearchScope = value;
        
    }
    
    [self willChangeValueForKey:@"searchScope"];
    
    self.categoriesController.searchScope = value;
    
    [self didChangeValueForKey:@"searchScope"];
    
//    if (self.preferencesInited) {
//        [self saveSearchPreferences];
//    }

}

- (void)resetSearchIgnoringString:(BOOL)ignoreString{
    
    if (!ignoreString) {
        // clear the search string
        self.searchString = @"";
        // clear the filter in the Notes controller
        [self.notesController resetFilter];
    }
    
    // always clear the notes to be temporarily included in filter
    [self.notesController.notesToIncludeInFilter removeAllObjects];
    
    // this assignment will trigger notes refreshing
    self.searchScope = searchScopeCurrent;
    
    self.storedSearchScope = searchScopeCurrent;
    
//    [self saveSearchPreferences];
    
}

- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection
{
    
    // set a flag signaling search
    self.searchInProgress = YES;
    
    // rather complex mechanism to allow for searchScope persistence within same note searches
    if (findString.length > 0) {
//        self.categoriesController.searchScopeCategories = [self selectedCategories];
        // some string to search, make sure the controller's searchScope is in sync with our property
        if (self.searchScope != self.storedSearchScope) {
            self.searchScope = self.storedSearchScope;
        }
    } else {
//        self.categoriesController.searchScopeCategories = nil;
        // no string to search, make sure here the controller scope is set to default
        if (self.searchScope != searchScopeCurrent) {
            self.searchScope = searchScopeCurrent;
        }
    }
    

    // ask the Notes controller to set up the filter
    NSError *__autoreleasing error;
    if (![self.notesController filterNotes:findString
                                searchMode:self.searchMode
                             keepSelection:keepSelection
                                     error:&error]) {
        // contoller returned NO, some regex error
        
        //        NSBeep(); // beep removed, could become annoying
        
        // get the invalid value from error, if there is one
        NSString *invalidValue = error.userInfo[@"NSInvalidValue"];
        if (invalidValue) {
            // remove punctuations from the invalid value
//            invalidValue = [invalidValue stringByTrimmingCharactersInSet:[NSCharacterSet punctuationCharacterSet]];
            invalidValue = [NPGlobalConstants guessRegex:invalidValue];
        } else {
            // no invalid value, use a default one
            invalidValue = NSLocalizedString(@"String I'm looking for", @"Search Value Example");
        }
        
        // format a message with error description and an easy regex pattern example
        NSString *messageString = [NSString stringWithFormat:NSLocalizedString(@"Regex search error: %@\nExample: “%@”", @"Regex Search Error"), error.localizedDescription, invalidValue];
        
        // ask our globals to show the message in a popover
        [NPGlobalConstants showMessagePopover:messageString
                                     fromView:self.searchField
                                      inFrame:self.searchField.bounds];
        
    } else {
        
        [NPGlobalConstants closeMessagePopover];
        
    }
    
    if ([self.notesController.arrangedObjects count] > 0) {
        // something found, do nothing and leave to the selectionDidChange observing mechanism all the heavy lifting
        
    } else {
        // nothing found, take care here of case when filter doesn't yield any result since this will fail to trigger tableview selectionDidChange
        [self updateNoteMessage];

    }
    
    // reset search flag
    self.searchInProgress = NO;
        
}

- (NSRange)findString:(NSString *)findString
             inString:(NSString *)sourceString
           searchMode:(searchMode)searchMode
                range:(NSRange)rangeToMatch
       backwardSearch:(BOOL)backwardSearch;
{
    
	// this method searches for next occurrence of a string into another string range, moving backward if desired
	
	// let's start with an invalid range
	NSRange matchedRange = NSNotFoundRange;
    
    if (sourceString && findString) {
        // valid strings
        
        if (searchMode == searchModeEasy) {
            // simple search, will look for the first occurrence of any of the words contained in the find string
            
            // split the search in a words array
            NSArray *wordsArray = [findString componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            
            if ([wordsArray count] > 0) {
                
                // temporary result range
                NSRange testRange = NSNotFoundRange;
                
                @try {
                    for (NSString *word in wordsArray) {
                        
                        // search for each of the words in the array
                        testRange = [sourceString rangeOfString:word
                                                        options:(NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch | (backwardSearch ? NSBackwardsSearch : 0))
                                                          range:rangeToMatch];
                        
                        if (!NSEqualRanges(testRange, NSNotFoundRange)) {
                            // something found
                            if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
                                // we have no valid value in the final result range, store it there
                                matchedRange = testRange;
                            } else {
                                // we have a valid value the final result range, check if the new one is more appropriate for the given the search direction
                                if (backwardSearch ?
                                    (testRange.location > matchedRange.location) :
                                    (testRange.location < matchedRange.location)) {
                                    // the test range is more appropriate, store it in the final result range
                                    matchedRange = testRange;
                                }
                            }
                        }
                        
                    }
                    
                }
                @catch (NSException *exception) {
                    
                    NSLog(@"Range Error in Find String %@", exception);
                    
                }
                
            }
            
        } else {
            // regular expression search, will treat the find string as a regex pattern
            
            NSError * __autoreleasing error = nil;
            NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:findString
                                                                                   options:NSRegularExpressionCaseInsensitive
                                                                                     error:&error];
            
            if (error) {
                // something wrong with the regex pattern
                NSLog(@"Regex error: %@", error.localizedDescription);
                
            } else {
                
                NSTextCheckingResult *result = nil;
                
                if (backwardSearch) {
                    // somewhat complicated trick to perform backward regex
                    // get all matches
                    NSArray *matchedResults = [regex matchesInString:sourceString
                                                             options:NSMatchingWithoutAnchoringBounds
                                                               range:rangeToMatch];
                    
                    NSUInteger matchedCount = [matchedResults count];
                    if (matchedCount > 0) {
                        // pick the last result
                        result = matchedResults.lastObject;
                        
                    }
                    
                } else {
                    
                    // simply pick the first result
                    result = [regex firstMatchInString:sourceString
                                               options:NSMatchingWithoutAnchoringBounds
                                                 range:rangeToMatch];
                    
                }
                
                if (result) {
                    
                    // get the range of the regex result
                    matchedRange = result.range;
                    
                }
                
            }
            
        }
        
    }
	
	return matchedRange;
	
}

- (void)findStringInNotes:(NSString *)findString 	// This method will search for a string inside the found notes
				  upStart:(BOOL)upStart				// if YES, it will start from the beginning of current note
		   backwardSearch:(BOOL)backwardSearch		// if YES, it will search backward
		 searchFoundNotes:(BOOL)searchFoundNotes	// if NO, it will search only inside the current note
			   wrapAround:(BOOL)wrapAround			// if YES, it will keep on searching from the beginning when end of search range is reached
					quiet:(BOOL)quiet				// if YES, it will not beep when no match is found
{
	
    // here we will store the result
	NSRange matchedRange = NSNotFoundRange;
    
    // keep track of current index position in the Notes controller
    NSInteger currentNoteIndex = self.notesController.selectionIndex;
    
	if ([self.notesController.arrangedObjects indexValid:currentNoteIndex]) {
        // we're in a valid start index position
        
		// flag to avoid redundant finds when note selection changes
		self.searchInProgress = YES;
		
		// vars to shrink the range
		NSInteger loc, len;
		
		// the string to search - start with current note
		NSString *sourceString = [self noteForRow:currentNoteIndex].noteText;
		NSUInteger textLength = [sourceString length];
		
		if (upStart) {
			//  look up entire text
			loc = 0;
			len = textLength;
		} else {
			//  look only in the remaining portion
			NSRange selectedRange = [self.noteTextView selectedRange];
			loc = (backwardSearch ? 0 : selectedRange.location + selectedRange.length + 1);
			len = (backwardSearch ? selectedRange.location - 1 : textLength - loc);
		}
		
		if ((loc >= textLength) || (len <= 0)) {
			// invalid range
			matchedRange = NSNotFoundRange;
			
		} else {
			// ask for a range that matches
			matchedRange = [self findString:findString
                                   inString:sourceString
                                 searchMode:self.searchMode
                                      range:NSMakeRange(loc, len)
                             backwardSearch:backwardSearch];
			
		}
		
		if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
			// still have to keep searching
			
			if (searchFoundNotes) {
				// keep looking into other notes
				
				NSUInteger count = [self.notesController.arrangedObjects count];
				if (count > 0) {
					// ok, more notes to search
                    
                    // start point
					NSInteger startIndex = currentNoteIndex;
                    // var that will hold the index being searched
					NSInteger index = 0;
					BOOL turnAround = NO;
					for (NSUInteger i = 1; i < count; i++) {
                        // set index: previous if backward searching, next if forward
						index = (backwardSearch ? startIndex - i : startIndex + i);
						// check if we're at the boundary of the list
						if (backwardSearch ? (index < 0) : (index == count)) {
                            // boundary limit encountered
							if (wrapAround) {
								// wrap around required, let's start over
								startIndex = (backwardSearch ? (count - 1) + i : -i);
								index = (backwardSearch ? startIndex - i : startIndex + i);
                                // signal that we've turned around
								turnAround = YES;
							} else {
                                // no wrap around required, give up here
								break;
							}
						} else if (index == currentNoteIndex) {
							//  we're back where we started, stop here
							break;
						}
						
						// the string to search - get it from database
                        NPNote *note = [self noteForRow:index];
						sourceString = note.noteText;
                        // get the length of the note text
						textLength = [sourceString length];
                        // ask for a range that matches
						matchedRange = [self findString:findString
                                               inString:sourceString
                                             searchMode:self.searchMode
                                                  range:NSMakeRange(0, textLength)
                                         backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
                            // well, some match found - let's select this note
                            [self selectNotes:@[note] scrollingToSelection:YES];
							if (turnAround) {
                                // we've turned around, give visual feedback
								[self.turnaroundView setFlipped:(backwardSearch ? YES : NO)];
								[self.turnaroundView flashWithCompletionHandler:nil];
							}
                            // we're done, bail out here
							break;
						}
						
					}
				}
			}
			
			if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
				// still not found after all
				if (wrapAround) {
					if ((backwardSearch ? loc == 0 : loc > 0)) {
						//  let's give it a last look in the current note
						sourceString = [self.noteTextView string];
						textLength = [sourceString length];
						
						matchedRange = [self findString:findString
												   inString:sourceString
                                             searchMode:self.searchMode
														  range:NSMakeRange(0, textLength)
												 backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
							//  well, some match found after all
                            // we've turned around, give visual feedback
                            [self.turnaroundView setFlipped:(backwardSearch ? YES : NO)];
							[self.turnaroundView flashWithContext:nil];
						}
						
					}
				}
			}
			
		}
		
		if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
			//  we made our best but no success
			if (!quiet) {
				// make sure we get heard
				NSBeep();
			}
		} else {
			// put the matched string in the find pasteboard - Apple likes it
            NSPasteboard *findPasteboard = [NSPasteboard pasteboardWithName:NSPasteboardNameFind];
            [findPasteboard declareTypes:[NSArray arrayWithObject:NSPasteboardTypeString] owner:nil];
			NSString *foundString = nil;
			@try {
				foundString = [sourceString substringWithRange:matchedRange];
			}
			@catch (NSException *e) {
				// do nothing, ignore
			}
			@finally {
                if (foundString) {
                    [findPasteboard setString:foundString forType:NSPasteboardTypeString];
                }
			}
		}
		
	}
	
    if (currentNoteIndex == self.notesController.selectionIndex) {
        // note selection not changed, update the scope bar interface ourselves
        [self handleScopeBarWithRange:matchedRange];
    } else {
        // store the matched range for later use and let the selection change observer handle the scope bar and other interface updates
        self.storedMatchedRange = matchedRange;
    }
	
	// free the search flag to allow triggering of further searches
	self.searchInProgress = NO;
	
}

#pragma mark - Sharing Handling

- (NSAttributedString *)selectedString
{
 
//    // flag the focus status of the Note text
//    BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
//
//    if (focusOnNoteText) {
    
    NSAttributedString *selectedString;

    // count the selected notes
    NSUInteger notesCount = self.notesController.selectedObjects.count;
    
    if (notesCount > 1) {
        
        selectedString = [self concatenateNotes];
        
    } else {
        
        selectedString = [self.noteTextView attributedSubstringForProposedRange:self.noteTextView.selectedRange
                                                                    actualRange:nil];
        
        if (!selectedString) {
            selectedString = [self.noteTextView attributedString];
        }
        
    }
    
    return selectedString;
    
//    }
//
//    return nil;
    
}

- (NSAttributedString *)concatenateNotes
{

    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] init];
    
    for (NPNote *note in self.notesController.selectedObjects) {
        
        // create a paragraph
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        // align center
        [paragraphStyle setAlignment:NSTextAlignmentCenter];
        // derive a title and format it as underlined
        NSAttributedString *titleString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n\n", note.noteTitle]
                                                                          attributes:@{NSParagraphStyleAttributeName : paragraphStyle,
                                                                                       NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)}];
        // add it to the output string
        [attributedString appendAttributedString:titleString];
        // add the note contents to the output string
        [attributedString appendAttributedString:note.attributedString];
        // add a trailing line
        [attributedString appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n"]];
    }
    
    return attributedString;

}

#pragma mark - Edit Handling

- (void)objectDidBeginEditing:(id)editor
{
    // we're editing something, likely the Note text
    
    // tell it to the document, so that it will take care of it when closing or quitting
    [self.document objectDidBeginEditing:editor];
    
    // keep track of the editor so we can commit it when appropriate
    [self.registeredEditors addObject:editor];
    
    if ([editor isKindOfClass:[NPTextView class]]) {
        // we're editing the current note text, this could affect the Note controller's filter
        // let's make sure the note we're editing will remain visible while we're on it
        [self.notesController.notesToIncludeInFilter addObject:[self selectedNote]];
    }
    
}

- (void)objectDidEndEditing:(id)editor
{
    
    // tell it to the document
    [self.document objectDidEndEditing:editor];
    
    // remove it from our editors array
    [self.registeredEditors removeObject:editor];
    
}

- (void)renameItemInController:(NPTableManagedObjectsArrayController *)controller
{
    
    // make sure we can end any editing in progress
    if ([self endEditing]) {
        
        // make sure window is frontmost
        [self.window makeKeyAndOrderFront:self];
        
        // make sure sidebar is visible
        if (self.listsCollapsed) {
            [self toggleLists];
        }
        
        // get the last clicked category row
        NSInteger editRow = [controller clickedRow];
        if (editRow < 0) {
            // no row clicked, try to use the selection
            editRow = controller.selectionIndex;
        }
        
        // edit the category name
        [controller editRow:editRow];
	}

}

- (BOOL)endEditing
{
    
    BOOL result = YES;
    
    // copy registered editors in an immutable array since the loop may want to discard editors from array
    NSArray *registeredEditors = [NSArray arrayWithArray:self.registeredEditors];
    if (registeredEditors.count > 0) {
        for (id editor in registeredEditors) {
            // try to commit all our editors, likely the Note text
            if (!result) {
                // if one editor can't be committed, we're done
                break;
            }
            if (editor == self.noteTextView) {
                result = [self.noteTextView endEditing];
            } else {
                result = [editor commitEditing];
            }
        }
    } else if (self.noteTextView.isFirstResponder) {
        // just save the selection range
        [self saveSelectionRange];
    }
    
    if (result) {
        // make sure we can commit our Notes list
        result = [self.notesController endEditing];
    }
    
    if (result) {
        // make sure we can commit our Categories list
        result = [self.categoriesController endEditing];
    }
    
    return result;
    
}

- (void)updateSyncEditing:(BOOL)sync
{
    
    if (sync) {
        [self objectDidBeginEditing:self.noteTextView];
    } else {
        [self objectDidEndEditing:self.noteTextView];
    }
    
}

#pragma mark - Categories handling

// private
- (void)addCategory
{
	
    // make sure we're done with any editing currently in progress
	if (![self endEditing]) {
		return;
	}
	
    // ask the categories controller to do the job
    [self.categoriesController newCategoryEditingName:YES];
	
}

// public

- (NSArray *)plainCategories;
{
    
    // we ask the controller the plain categories
    return [self.categoriesController plainCategories];
    
}

- (NSArray *)selectedCategories
{
    
    // we ask the controller the selected categories
    return [self.categoriesController selectedObjects];
    
}

- (NSArray *)selectedPlainCategories
{
    
    // ask the controller only for the selected categories that are not calculated ones
    return [self.categoriesController selectedPlainCategories];
    
}

- (NSArray *)selectedCategoryIDs
{
    
    // ask the controller for the currently selected category identifiers as URI objects
    return [self selectedURIsInController:self.categoriesController];
    
}

- (BOOL)selectCategories:(NSArray *)categories scrollingToSelection:(BOOL)scrollToSelection
{

    // ask the controller to select the wanted Category objects
    return [self.categoriesController selectObjects:categories scrollingToSelection:scrollToSelection];
    
}

#pragma mark - Notes handling

// private

- (NPNote *)noteForRow:(NSInteger)row
{
    
    // will return nil if no note matches the passed row index
    NPNote *note = nil;
    
    if ([self.notesController.arrangedObjects indexValid:row]) {
        
        note = self.notesController.arrangedObjects[row];
        
    }
    
    return note;
    
}

- (void)addEmptyNoteEditingName:(BOOL)editName
{
    
	// make sure we can end any editing in progress
    if (![self endEditing]) {
		return;
	}
     
    // start it in another loop to make sure it gets its own undo grouping
    double delayInSeconds = 0.1;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        // ask the Notes controller to do the job
        [self.notesController newNoteEditingName:editName];
    });
    
}

- (void)duplicateNotesAtIndexes:(NSIndexSet *)notesIndexes
{
	
	if (!notesIndexes) {
        // safety check
		return;
	}
	
	// get an array of selected items
	NSArray *selectedNotes = [[self.notesController arrangedObjects] objectsAtIndexes:notesIndexes];
    
    // begin our undo grouping since the adding could be performed in a thread
    [self.managedObjectContext.undoManager beginUndoGrouping];
    
	// call the document method
	[self.document addNotes:selectedNotes
             intoCategories:nil
          completionHandler:^(NSArray *addedNotes) {
              
              // ask the controller to select the added notes
              [self.notesController setSelectedObjects:addedNotes];
              
              // set a name for the undo action
              NSString *actionName;
              if (notesIndexes.count == 1) {
                  actionName = NSLocalizedString(@"Duplicate Note", @"Duplicate Note Undo");
              } else {
                  actionName = NSLocalizedString(@"Duplicate Notes", @"Duplicate Notes Undo");
              }
              [self.managedObjectContext.undoManager setActionName:actionName];
              
              // we're done, so end here our undo grouping
              [self.managedObjectContext.undoManager endUndoGrouping];

          }];
	
}

- (BOOL)selectedNoteChanged
{
    
    // get the selected Note object
    NPNote *selectedNote = [self selectedNote];
    
    if ([self.lastSelectedNote isEqualTo:selectedNote]) {
        // the selected Note object didn't change but is not nil
        return NO;
    }
    
    // update our var
    self.lastSelectedNote = selectedNote;
    
    // the selected Note object did change
    return YES;
    
}

// public

- (NSArray *)selectedNotes  // also required by Note Data Provider protocol

{
    
    // ask the controller
    return self.notesController.selectedObjects;
    
}

- (NSArray *)selectedNoteIDs
{
    
    // ask the controller
    return [self selectedURIsInController:self.notesController];
    
}

- (NPNote *)selectedNote
{
    
    // init a Note var
    NPNote *note = nil;
    
    NSArray *notes = self.notesController.selectedObjects;
    if (notes.count == 1) {
        // we're interested only in single selections
        note = notes[0];
    }
    
    return note;
    
}

- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection
{

    if (![self endEditing]) {
        return NO;
    }
    
    // ask the controller
    BOOL success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
    
    if (!success && self.searchString.length > 0) {
        // controller couldn't perform the selection and we have a search filter in place
        // try to locate the wanted notes removing the search filter
        [self resetSearchIgnoringString:NO];
        // try again
        success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
    }
    
    if (!success && self.categoriesController.selectionIndex != 0) {
        // controller couldn't perform the selection and we have some category selected
        // try to locate the wanted notes in All Notes fetched category
        if ([self.categoriesController setSelectionIndex:0]) {
            // category controller did allow selection change, try again
            success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
        }
    }

    return success;
    
}

#pragma mark - Note Data provider

- (NSView *)printView
{
    	
    // create a text view that will be printed
    
    // get the print info
    NSPrintInfo *printInfo = [[self document] printInfo];
    
    // get the frame from the printer setup
	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
    // init the print view
    NPTextView *printView = [[NPTextView alloc] initWithFrame:frameRect];
    printView.delegate = self;
    
    [printView setVerticallyResizable:YES];
    [printView setHorizontallyResizable:NO];
	
    // add the text

    // count the selected notes
    NSUInteger notesCount = self.notesController.selectedObjects.count;
    
    if (notesCount > 1) {
        // more than one note selected, build a string combining the contents of all selected notes

        // set the print view text
        [[printView textStorage] setAttributedString:[self concatenateNotes]];

//        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] init];
//        
//        for (NPNote *note in self.notesController.selectedObjects) {
//            
//            // create a paragraph
//            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//            // align center
//            [paragraphStyle setAlignment:NSCenterTextAlignment];
//            // derive a title and format it as underlined
//            NSAttributedString *titleString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n\n", note.noteTitle]
//                                                                              attributes:@{NSParagraphStyleAttributeName : paragraphStyle,
//                                                          NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)}];
//            // add it to the output string
//            [attributedString appendAttributedString:titleString];
//            // add the note contents to the output string
//            [attributedString appendAttributedString:note.attributedString];
//            // add a trailing line
//            [attributedString appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n"]];
//        }
//    
//        // set the print view text
//        [[printView textStorage] setAttributedString:attributedString];
        
    } else {
        
        // load the text storage into the print view
        [[printView textStorage] setAttributedString:self.noteTextView.textStorage];
        
    }

    // Resize the print view to fit the added text
    // (Is this done automatically?)
    //    [printView sizeToFit];
    
    return printView;

}

- (BOOL)noteDirty
{
    
    // ask the document
    return self.document.hasUnautosavedChanges;
    
}

- (NPNote *)noteItem
{
    
    return [self selectedNote];
    
}

- (NPNote *)noteAtIndex:(NSInteger)index {
    if ([self.notesController indexValid:index]) {
        return self.notesController.arrangedObjects[index];
    }
    return nil;
}

#pragma mark - Windows handling

- (void)openNoteWindowsForNotes:(NSArray *)notes
{
    
#ifdef REG_REQUIRED
    // disable separate windows for unregistered apps
    if (!self.document.isCool) {
        return;
    }
#endif
    
    // ask the document to do the job
    [self.document openNoteWindowsForNotes:notes];
    
}

#pragma mark - Window delegate

- (void)windowDidBecomeMain:(NSNotification *)notification
{
    
    // tell it to the document
    [self.document noteDataProviderDidBecomeMain:self];
    
}

- (void)windowDidResignMain:(NSNotification *)notification
{
    
    // stop our update info timer, if any
    [self.updateTimer invalidate];
    self.updateTimer = nil;
    
    // tell the Categories controller that it can stop checking
    self.categoriesController.notesToCheckIfContained = nil;
    
    // tell it to the document
    [self.document noteDataProviderDidResignMain:self];
    
}

- (void)windowWillClose:(NSNotification *)notification
{
    
    // we're about to close the window
    
    // remove here observation of document since dealloc may be too late
    [self removeObservations];
    
    //    // if focus is in Note text we may need to save the selection range
    //    BOOL shouldSaveSelectionRange = (self.window.firstResponder == self.noteTextView);
    //    
    //    if (shouldSaveSelectionRange && [self.registeredEditors containsObject:self.noteTextView]) {
    //        // Note text is being edited so the selection range will be saved when committing
    //        shouldSaveSelectionRange = NO;
    //    }
    //    
    //    if (shouldSaveSelectionRange) {
    //        // still need to save the selection range, let's do it now
    //        [self saveSelectionRange];
    //    }
    //    
    //    // save the document status here
    //    [self savePreferences];
    
}

// NPMainWindowDelegate
- (void)optionKeyChanged:(BOOL)pressed
{
    
    // enable or disable the hilight categories feature
    if (pressed) {
        // tell the Categories controller that it must check whether the selected notes are contained in the displayed categories and hilight them accordingly
        self.categoriesController.notesToCheckIfContained = self.notesController.selectedObjects;
    } else {
        // tell the Categories controller that it can stop checking
        self.categoriesController.notesToCheckIfContained = nil;
    }
    
}

- (NSUndoManager *)windowWillReturnUndoManager:(NSWindow *)window
{
    
    if (self.noteTextView.editingViewController.popoverVisible) {
        // we're editing some image, use the undo manager of the Image view controller
        return self.noteTextView.editingViewController.undoManager;
    }
    
    // use our managed object context undo
    return self.managedObjectContext.undoManager;
    
}

#pragma mark - Toolbar delegate

- (void)toolbarWillAddItem:(NSNotification *)notification
{
    
    // get the item being added
    NSToolbarItem *item = [[notification userInfo] objectForKey:@"item"];
    
    if ([[item itemIdentifier] isEqualToString:kHistoryToolIdentifier]) {
        // it's the History navigator, ask our Page controller to add a menu to it
        [self.pageController setUpMenuForItem:item];
//        if (@available(macOS 11.0, *)) {
//            item.navigational = YES;
//        }
        // we're done
        return;
    }
    
    if ([[item itemIdentifier] isEqualToString:kLockToolIdentifier]) {
        // it's the Lock tool, update its image appropriately
        [self setLockImage:self.document.requirePassword forToolbarItem:item];
        // we're done
        return;
    }
    
    if ([[item itemIdentifier] isEqualToString:kZoomToolIdentifier]) {
        // it's the Zoom tool, update its text appropriately
        // get the popup
        NSPopUpButton *zoomPopup = (NSPopUpButton *)item.view;
        if (zoomPopup) {
            [self updateZoomPopup:zoomPopup withFactor:self.noteTextView.zoomFactor];
        }
        // we're done
        return;
    }
    
    if (@available(macOS 11.0, *)) {
        if ([[item itemIdentifier] isEqualToString:kSidebarToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"sidebar.left"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kHistoryToolIdentifier]) {
            if ([item.view isKindOfClass:NSSegmentedControl.class]) {
                NSSegmentedControl *segmentedControl = (NSSegmentedControl *)item.view;
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"chevron.backward"
                                                     accessibilityDescription:nil]
                                forSegment:0];
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"chevron.forward"
                                                     accessibilityDescription:nil]
                                forSegment:1];
            }
        } else if ([[item itemIdentifier] isEqualToString:kTagsToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"tag"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kRulerToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"ruler"
                                   accessibilityDescription:nil];
//        } else if ([[item itemIdentifier] isEqualToString:kFontsToolIdentifier]) {
//            item.image = [NSImage imageWithSystemSymbolName:@"textformat.alt"
//                                   accessibilityDescription:nil];
//        } else if ([[item itemIdentifier] isEqualToString:kColorsToolIdentifier]) {
//            item.image = [NSImage imageWithSystemSymbolName:@"paintpalette"
//                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kTextSizeToolIdentifier]) {
            if ([item.view isKindOfClass:NSSegmentedControl.class]) {
                NSSegmentedControl *segmentedControl = (NSSegmentedControl *)item.view;
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"textformat.size.smaller"
                                                     accessibilityDescription:nil]
                                forSegment:0];
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"textformat.size.larger"
                                                     accessibilityDescription:nil]
                                forSegment:1];
            }
        } else if ([[item itemIdentifier] isEqualToString:kDefaultStyleToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"textformat"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kSpellCheckToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"textformat.abc.dottedunderline"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kImageToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"photo"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kPrintToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"printer"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kNewNoteToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"square.and.pencil"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kInfoToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"info.circle"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kDeleteToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"trash"
                                   accessibilityDescription:nil];
        }
    }

    
}

- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar
     itemForItemIdentifier:(NSString *)itemIdentifier
 willBeInsertedIntoToolbar:(BOOL)flag
{
    
#ifdef REG_REQUIRED
    
    if (self.document.isCool) {
        
#endif
        
        if ([itemIdentifier isEqualToString:kLockToolIdentifier]) {
            
            NSDictionary *itemDescription = @{kIdentifier: itemIdentifier,
                                              klabel: NSLocalizedString(@"Password", @"Password"),
                                              kPaletteLabel: NSLocalizedString(@"Password", @"Password"),
                                              kAction: @"toggleLock:",
                                              kView: self.lockToolbarButton};
            
            NPControlToolBarItem *item = [[NPControlToolBarItem alloc] initWithDescription:itemDescription];
            
            return item;
            
        } else if ([itemIdentifier isEqualToString:kImageToolIdentifier]) {
            
            NSDictionary *itemDescription = @{kIdentifier: itemIdentifier,
                                              klabel: NSLocalizedString(@"Edit Image", @"Edit Image"),
                                              kPaletteLabel: NSLocalizedString(@"Edit Image", @"Edit Image"),
                                              kAction: @"editImage:",
                                              kView: self.editImageToolbarButton};
            
            NPControlToolBarItem *item = [[NPControlToolBarItem alloc] initWithDescription:itemDescription];
            
            return item;
            
        } else if ([itemIdentifier isEqualToString:kTagsToolIdentifier]) {
            
            NSDictionary *itemDescription = @{kIdentifier: itemIdentifier,
                                              klabel: NSLocalizedString(@"Tags", @"Tags"),
                                              kPaletteLabel: NSLocalizedString(@"Tags", @"Tags"),
                                              kAction: @"toggleTagsBar:",
                                              kView: self.tagsToolbarButton};
            
            NPControlToolBarItem *item = [[NPControlToolBarItem alloc] initWithDescription:itemDescription];
            
            return item;
            
        }
        
#ifdef REG_REQUIRED
        
    }
    
#endif
    
    if (@available(macOS 11.0, *)) {
        if ([itemIdentifier isEqualToString:kNotesSeparatorIdentifier]) {
            if ([self.window.contentViewController isKindOfClass:NPMainSplitViewController.class]) {
                NPMainSplitViewController *splitViewController = (NPMainSplitViewController *)self.window.contentViewController;
                return [splitViewController toolbar:toolbar
                              itemForItemIdentifier:itemIdentifier
                          willBeInsertedIntoToolbar:flag];
            } else {
                // just pass a placeholder
                return [[NSToolbarItem alloc] initWithItemIdentifier:itemIdentifier];
            }
        }
    }

    return nil;
    
}

- (NSArray *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar
{
    
    NSArray *separators = nil;
    if (@available(macOS 11.0, *)) {
        NPMainSplitViewController *splitViewController = (NPMainSplitViewController *)self.window.contentViewController;
        separators = [splitViewController toolbarAllowedItemIdentifiers:toolbar];
    }
    
#ifdef REG_REQUIRED
    
    return (self.document.isCool ? [self.coolItems arrayByAddingObjectsFromArray:separators] : separators);
//    return (self.document.isCool ? @[kTagsToolIdentifier, kLockToolIdentifier, kImageToolIdentifier] : nil);
    
#endif
    
    return [self.coolItems arrayByAddingObjectsFromArray:separators];
    //@[kTagsToolIdentifier, kLockToolIdentifier, kImageToolIdentifier];
    
}

- (NSArray *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar
{
    
    // get the default toolbar configuration from user defaults
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSDictionary *toolbarConfiguration = [defaults objectForKey:[NSString stringWithFormat:@"%@ %@", kToolbarConfigurationKey, toolbar.identifier]];
    NSArray *defaultIdentifiers = toolbarConfiguration[kToolbarDefaultItemIdentifiersKey];
    
#ifdef REG_REQUIRED
    
    if (self.document.isCool) {
        
#endif
        
        // flag to prevent deep recursive calling
        static BOOL flag = NO;
        
        if (flag) {
            // we're already into this, bail out
            return nil;
        }
        
        // get the default toolbar configuration from user defaults
        NSMutableArray *defaultItems = [NSMutableArray arrayWithArray:defaultIdentifiers];
        
        if (defaultItems.count == 0) {
            // no configuration in user defaults yet, get the toolbar ones (likely set from IB)
            
            // set the flag to prevent recursive calling
            flag = YES;
            
            toolbarConfiguration = toolbar.configurationDictionary;
            defaultItems = [NSMutableArray arrayWithArray:toolbarConfiguration[kToolbarDefaultItemIdentifiersKey]];
            
            // reset the flag to prevent recursive calling
            flag = NO;
            
        }
        
        
        // create an array with the tags tool identifier we're going to insert
        NSArray *objects = @[kTagsToolIdentifier];
        NSUInteger index = [self guessedInsertionIndexForToolbarItemIdentifiers:objects
                                                                      intoItems:defaultItems
                                                             allowedIdentifiers:NULL
                                                                insertionOption:@{kToolbarInsertionPreferredLocationKey: @(5),
                                                                                  kToolbarInsertionPreferredAdjacentIdentifierKey: kDeleteToolIdentifier}];
        
        if (index != NSNotFound) {
            // check for a flexible space
            if (defaultItems.count > index) {
                // we're not at the end of the array, look forward for a flexible space
                if ([defaultItems[index] isEqualToString:NSToolbarFlexibleSpaceItemIdentifier]) {
                    // there it is, increment the insertion index
                    index++;
                } else {
                    // no space, we'll insert one
                    objects = @[NSToolbarFlexibleSpaceItemIdentifier, kTagsToolIdentifier];
                }
            }
            
            // insert at index
            NSRange range = NSMakeRange(index, objects.count);
            NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
            [defaultItems insertObjects:objects
                              atIndexes:indexes];
        }
        
        return [NSArray arrayWithArray:defaultItems];
        
#ifdef REG_REQUIRED
        
    }
    
#endif
    
    return defaultIdentifiers;
    
}

- (NSUInteger)guessedInsertionIndexForToolbarItemIdentifiers:(NSArray *)identifiers
                                                   intoItems:(NSArray *)items
                                          allowedIdentifiers:(NSMutableArray * _Nullable * _Nullable)allowedIdentifiers
                                             insertionOption:(NSDictionary *)options
{
    
    // pessimistic init of the return value
    NSUInteger index = NSNotFound;
    
    if (allowedIdentifiers != NULL) {
        *allowedIdentifiers = [NSMutableArray array];
    }
    
    // count how many items are already present in the toolbar
    NSUInteger itemsAlreadyPresent = 0;
    for (NSString *identifier in identifiers) {
        if ([items containsObject:identifier]) {
            itemsAlreadyPresent++;
        } else if (allowedIdentifiers != NULL) {
            [*allowedIdentifiers addObject:identifier];
        }
    }
    
    if (itemsAlreadyPresent < identifiers.count) {
        // not all items to insert are already present in the toolbar
        
        // inspect the insertion options
        NSUInteger preferredLocation = [options[kToolbarInsertionPreferredLocationKey] unsignedIntegerValue];
        
        // look for the preferred adjacent tool
        index = [items indexOfObject:options[kToolbarInsertionPreferredAdjacentIdentifierKey]];
        
        if (index == NSNotFound) {
            // guess some index in a valid range
            index = (items.count == 0 ? 0 : MIN(preferredLocation, items.count - 1));
        } else {
            // look if we prefer to position the tools before the adjacent
            BOOL preferBefore = [options[kToolbarInsertionPreferBeforeKey] boolValue];
            
            if (!preferBefore) {
                // increment index by 1 to put them after
                index++;
            }
        }
        
    }
    
    return index;
    
}

#pragma mark - Split View delegate

//- (NSRect)splitView:(NSSplitView *)splitView additionalEffectiveRectOfDividerAtIndex:(NSInteger)dividerIndex
//{
//
//    // will return the splitter handle at the bottom of the list
//
//    // check if the lists pane is collapsed
//    if ([[[splitView subviews] objectAtIndex:0] isHidden]) {
//        // lists collapsed, no rect needed
//        return NSZeroRect;
//    }
//
//    NSRect splitRect, subViewRect;
//    CGFloat x, y;
//
//    // get the frame of the affected view
//    subViewRect = [[[splitView subviews] objectAtIndex:dividerIndex] frame];
//
//    // get coordinates of additional divider rect origin at the bottom right of the affected view
//    x = subViewRect.size.width - 15.00;
//    y = subViewRect.size.height - 23;
//
//    // create the additional divider rect
//    splitRect = NSMakeRect(x, y, 15.00, 23.00);
//
//    return splitRect;
//
//}

- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview
{
    
    // allow the collapsing of the Lists pane
    
    if (splitView == self.splitView) {
        // make sure we're dealing with the main split view
        
        if (subview == splitView.subviews[1]) {
            // can't collapse the Note text
            return NO;
        }
        
        // yes, we can
        return YES;
        
    }
    
    return NO;
    
}

- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex
{
    
    // NEVER CALLED IN BIG SUR - APPEARS TO BE BROKEN
    
    // easy appkit method but forgets last divider position
    //    return !self.listsCollapsed;
    
    if (!self.listsCollapsed) {
        // pass the job to our toggle method, so the last divider position will be preserved when expanding the pane
        double delayInSeconds = 0;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self toggleLists];
        });
        
    }
    
    // let the split view do the job, it will restore the pane to the size it had when collapsed
    return NO;
    
}

- (void)splitViewDidResizeSubviews:(NSNotification *)aNotification
{
    
    // get the collapsed state of the Lists pane
    BOOL listsCollapsed = [self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
    
    if (self.listsCollapsed != listsCollapsed) {
        // our flag needs update
        self.listsCollapsed = listsCollapsed;
        // show or hide the bottom bar as appropriate, don't use toggle because user may move handlers fast so make sure bar is always in sync
        if (listsCollapsed) {
            [self.bottomBarController showBarAnimating:YES];
            [self.bottomBarController showNavigationBarAnimating:YES];
        } else {
            if (self.tagsBarVisible) {
                [self.bottomBarController hideNavigationBarAnimating:YES];
            } else {
                [self.bottomBarController hideBarAnimating:YES];
            }
        }
        //        [self.bottomBarController.view toggle:self];
        // this simple call will enable dragging by bottom bar - seems broken
        //        [self.window setMovableByWindowBackground:self.listsCollapsed];
    }
    
    //    if (self.preferencesInited && [NSEvent pressedMouseButtons] == 0) {
    //        [self saveSplitterFramesPreferences];
    //    }
    
}

- (void)toggleLists
{
    
    if ([self.bottomBarController.view isAnimating]) {
        // disable action while animating
        return;
    }
    // we want to collapse the lists pane if it's not
    BOOL collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
    
    if (collapsePane) {
        // collapsing
        // save the current lists pane dividerposition, we'll need it when expanding
        self.dividerPosition = NSMaxX(self.listsSplitView.frame);
        // set the divider at 0
        [self.splitView setPosition:0 ofDividerAtIndex:0];
    } else {
        // expanding, restore the saved divider position
        [self.splitView setPosition:self.dividerPosition ofDividerAtIndex:0];
    }
    
}

- (NSString *)titleForDeleteMenu
{
    
    return [self.notesController titleForDeleteMenu];
    
}

#pragma mark - NPTableManagedObjectsArrayController delegate

- (BOOL)tableArrayController:(NPTableManagedObjectsArrayController *)controller
            canDeleteObjects:(NSArray *)objects
{
    
    if ([controller isEqualTo:self.categoriesController]) {
        // allow delete of categories only for registered apps
        return self.document.isCool;
    }
    
    return YES;
    
}

- (BOOL)tableArrayController:(NPTableManagedObjectsArrayController *)controller
          canHandleDropOnRow:(NSInteger)row
                 contextInfo:(NSDictionary *)info
{
    
#ifdef REG_REQUIRED
    if ([controller isEqualTo:self.categoriesController]) {
        
        // allow drop of new categories only for registered apps
        NSTableViewDropOperation operation = [info[kDropOperation] unsignedIntegerValue];
        BOOL external = [info[kDropExternal] boolValue];
        if (row == -1 ||
            (external &&
             operation == NSTableViewDropAbove)) {
            return self.document.isCool;
        }
        
    }
#endif
    
    return YES;
    
}

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
           importNotesAtURLs:(NSArray *)URLs
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *))completionHandler
{
    
    // ask the document to do the job
    [self.document importNotesAtURLs:URLs
                      intoCategories:categories
                   completionHandler:completionHandler];
    
}

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 importNotes:(NSArray *)notes
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *importedNotes))completionHandler
{
    
    // call the document method
    [self.document addNotes:notes
             intoCategories:categories
          completionHandler:completionHandler];
    
}

- (void)deleteNotes:(NSArray *)notes
{
    
    // ask the document to do the job
    [self.document deleteNotes:notes];
    
}

//- (void)willRemoveNotes:(NSArray *)notes
//{
//    
//    if ([notes containsObject:self.selectedNote]) {
//        [self.selectedNote.textStorage removeLayoutManager:self.noteTextView.layoutManager];
//    }
//    
//}

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 exportNotes:(NSArray *)notesToExport
                       toURL:(NSURL *)noteURL
          exportedFilesNames:(NSMutableArray *)exportedFilesNames;
{
    
    // ask the document to do the job
    [self.document exportNotes:notesToExport
                         toURL:noteURL
            exportedFilesNames:exportedFilesNames];
    
}

#pragma mark - Sharing Service Picker delegate

- (NSArray<NSSharingService *> *)sharingServicePicker:(NSSharingServicePicker *)sharingServicePicker
                              sharingServicesForItems:(NSArray *)items
                              proposedSharingServices:(NSArray<NSSharingService *> *)proposedServices
{
    
#ifdef REG_REQUIRED
    if (!self.document.isCool) {
        // share only via email for unregistered apps
        
        NSSharingService *sharingService = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
        if (sharingService) {
            return @[sharingService];
        }
        
        return @[]; // return empty array
        
    }
#endif
    
    return proposedServices;
    
}

#pragma mark - Text View delegate


- (NSUndoManager *)undoManagerForTextView:(NSTextView *)view
{
    
    return self.noteItem.undoManager;
    
}

- (NSSharingServicePicker *)textView:(NSTextView *)textView
        willShowSharingServicePicker:(NSSharingServicePicker *)servicePicker
                            forItems:(NSArray *)items
{
    
    //    NSLog(@"Items: %@", items);
    
#ifdef REG_REQUIRED
    if (!self.document.isCool) {
        // share only via email for unregistered apps
        servicePicker.delegate = self;
    }
#endif
    
    return servicePicker;
    
}

- (NSMenu *)textView:(NSTextView *)view
                menu:(NSMenu *)menu
            forEvent:(NSEvent *)event
             atIndex:(NSUInteger)charIndex
{
    
    if ([(NPTextView *)view hasImageAtIndex:charIndex]) {
        // the cell has an image
        
        NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Image", @"Edit Image")
                                                          action:@selector(editImage:)
                                                   keyEquivalent:@""];
        menuItem.target = view;
        menuItem.representedObject = @(charIndex);
        
        [menu insertItem:[NSMenuItem separatorItem] atIndex:0];
        [menu insertItem:menuItem atIndex:0];
        
    }
    
    return menu;
    
}

- (void)textView:(NSTextView *)aTextView doubleClickedOnCell:(id < NSTextAttachmentCell >)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
#if REG_REQUIRED
    if (!self.document.isCool) {
        return;
    }
#endif
    
    if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
        NSImage *image = [(NSTextAttachmentCell *)cell image];
        if (image) {
            // the cell has an image
            
            //            [self.document.undoManager removeAllActionsWithTarget:aTextView.textStorage];
            
            [self.noteTextView editImage:image
                                 forCell:(NSTextAttachmentCell *)cell
                                  inRect:cellFrame
                                 atIndex:charIndex];
            
        }
    }
    
}

- (void)fireInfoUpdate
{
    [self.document updateSelectionForProvider:self];
    
    self.updateTimer = nil;
}

- (void)textDidChange:(NSNotification *)notification
{
    
#ifdef REG_REQUIRED
    if (!self.document.isCool) {
        return;
    }
#endif
    
    static NSTimeInterval lastKeyStroke = 0;
    
    if (lastKeyStroke == 0) {
        lastKeyStroke = [[NPClock sharedClock] absoluteTime];
    }
    
    // update info, maybe depleting performance
    if (self.noteTextView.coalescingUndo) {
        NSTimeInterval currentTime = [[NPClock sharedClock] absoluteTime];
        if (currentTime - lastKeyStroke < 1.2) {
            [self.updateTimer invalidate];
        }
        
        self.updateTimer = [NSTimer scheduledTimerWithTimeInterval:1.2
                                                            target:self
                                                          selector:@selector(fireInfoUpdate)
                                                          userInfo:nil
                                                           repeats:NO];
        
        lastKeyStroke = currentTime;
        
    } else {
        
        [self fireInfoUpdate];
        
    }
    
}

- (void)textDidBeginEditing:(NSNotification *)aNotification
{
    
    // tell it to ourselves
    [self objectDidBeginEditing:self.noteTextView];
    
}

- (void)textDidEndEditing:(NSNotification *)aNotification
{
    
    if (!self.preferencesInited) {
        return;
    }
    
    if ([self.registeredEditors containsObject:self.noteTextView]) {
        // Note text was registered editing, time to commit
        [self.noteTextView commitEditing];
        
    } else {
        // just save the selection range
        [self saveSelectionRange];
        
    }
    
}

// NPTextViewDelegate protocol

- (NSString *)currentNoteName
{
    
    // count how many Note objects are selected
    NSUInteger notesCount = self.notesController.selectedObjects.count;
    
    if (notesCount > 1) {
        // we got more than one and want to calculate a custom title for that
        NSString *documentName = [self.document.fileURL.lastPathComponent stringByDeletingPathExtension];
        return [NSString stringWithFormat:NSLocalizedString(@"%ld selected notes in ‘%@’ notepad", @"Selected Notes Print Header"), notesCount, documentName];
    }
    
    // only one note selected, just return its title
    return [[self selectedNote] noteTitle];
    
}

- (BOOL)commitTextViewEditing:(NSTextView *)textView
{
    
    // remove text view undos or they will overlap with the managed object context ones
    [self.document.undoManager removeAllActionsWithTarget:textView.textStorage];
    
    // get the current note object
    NPNote *note = self.selectedNote;
    
    // save both text selection range and text data
    [self setSelectionRange:textView.selectedRange
                    forNote:note
                     saving:NO];
    [self setAttributedString:textView.attributedString
                      forNote:note];
    
    //    note.selectedRange = textView.selectedRange;
    //    note.attributedString = textView.attributedString;
    
    return YES;
    
}

- (void)discardTextViewEditing:(NSTextView *)textView
{
    
    // get the current note object
    NPNote *note = self.selectedNote;
    
    // just reload the stored values into the Note text view
    [textView.textStorage setAttributedString:note.attributedString];
    [textView setSelectedRange:note.selectedRange];
    
}

#pragma mark - Font Manager protocol

- (NSDictionary *)convertAttributes:(NSDictionary *)attributes
{
    
    NSDictionary *defaultAttributes = self.document.defaultStringAttributes;
    NSMutableDictionary *newAttributes = [attributes mutableCopy];
    
    NSEnumerator *keyEnumerator = attributes.keyEnumerator;
    id key;
    while (key = [keyEnumerator nextObject]) {
        if (key != NSAttachmentAttributeName) {
            id defaultAttribute = defaultAttributes[key];
            if (defaultAttribute) {
                newAttributes[key] = defaultAttribute;
            } else {
                [newAttributes removeObjectForKey:key];
            }
        }
    }
    
    //    newAttributes[NSFontAttributeName] = defaultAttributes[NSFontAttributeName];
    //    newAttributes[NSForegroundColorAttributeName] = defaultAttributes[NSForegroundColorAttributeName];
    //    newAttributes[NSUnderlineStyleAttributeName] = defaultAttributes[NSUnderlineStyleAttributeName];
    //    newAttributes[NSBaselineOffsetAttributeName] = defaultAttributes[NSBaselineOffsetAttributeName];
    
    
    // used by the changeAttributes method of NSTextView
    return newAttributes;
    
}

#pragma mark - Page Controller delegate

- (BOOL)itemAvailable:(id)item
{
    
    if (![item isKindOfClass:[NPNote class]]) {
        return NO;
    }
    
    // cast the item to a Note object
    NPNote *note = item;
    if (![note objectAvailable]) {
        // ask the object if it's available and bail out if it isn't
        return NO;
    }
    
    // check if the Note object is flagged as temporary
    if ([note.trashFlag isEqualToNumber:[NSNumber numberWithBool:YES]]) {
        // Note object is flagged as temporary, allow access to it only if currently included in listed notes
        return [self.notesController containsObjects:@[note]];
    }
    
    return YES;
    
}

- (NSString *)itemTitle:(id)item
{
    
    if (![item isKindOfClass:[NPNote class]]) {
        return NSLocalizedString(@"<No Selection>", @"<No Selection>");
    }
    
    // cast the item to a Note object
    NPNote *note = item;
    
    // get the title of the note
    NSString *itemTitle = note.noteTitle;
    
    if (!itemTitle) {
        // no title,
        if ([note.trashFlag isEqualToNumber:[NSNumber numberWithBool:YES]]) {
            // it's a new note so assign it the new note localized placeholder
            itemTitle = NSLocalizedString(@"New Note", @"New Note Title");
        } else {
            // it's an empty note so assign it the empty note placeholder constant
            itemTitle = kEmptyNoteName;
        }
    }
    
    //    if (![note objectAvailable]) {
    //        // note not available, mark it as deleted
    //        itemTitle = [itemTitle stringByAppendingString:NSLocalizedString(@" (deleted)", @"Deleted Note Token")];
    //    }
    
    return itemTitle;
    
}

- (void)pageControllerWillStartLiveTransition:(NSPageController *)pageController
{
    
    // set first responder status flag
    self.noteTextWasFirstResponderWhileNavigating = [self.noteTextView isFirstResponder];
    // set swiping flag
    self.swipeNavigating = YES;
    
}

- (void)pageController:(NSPageController *)pageController didTransitionToObject:(id)object
{
    
    if (!(object && [self itemAvailable:object])) {
        return;
    }
    
    // set this flag to tell the pageControllerDidEndLiveTransition event that there's some UI job to do
    self.swipeTransitionConfirmed = YES;
    
    if (self.swipeNavigating) {
        
        //        [self.noteTextView setHidden:YES];
        
        self.navigationObject = object;
        
        //        if ([object isEqualTo:[NSNull null]]) {
        //            self.notesController.selectionIndex = NSNotFound;
        //            return;
        //        }
        //        
        //        // select here the wanted note, but defer scrolling the table to avoid blocking the animation
        //        if (![self selectNotes:@[object] scrollingToSelection:NO]) {
        //            // something wrong, can't find the wanted note
        //            NSLog(@"something wrong, can't navigate to note %@", object);
        //            NSBeep();
        //            self.notesController.selectionIndex = NSNotFound;
        //        }
        
    }
    
}

- (void)pageControllerDidEndLiveTransition:(NSPageController *)pageController
{
    
    // let's complete the animation
    [pageController completeTransition];
    
    if (self.swipeTransitionConfirmed) {
        // there's some UI job to do, first reset the flag
        self.swipeTransitionConfirmed = NO;
        // want the selection to be visible in table, but only after transition is complete avoiding to block the animation
        [self.notesController.tableView scrollRowToVisible:self.notesController.tableView.selectedRow];
        
        if (self.swipeNavigating) {
            
            if (!self.navigationObject || [self.navigationObject isEqualTo:[NSNull null]]) {
                
                //                self.notesController.selectionIndex = NSNotFound;
                
            } else
                // select here the wanted note, but defer scrolling the table to avoid blocking the animation
                if (![self selectNotes:@[self.navigationObject] scrollingToSelection:NO]) {
                    // something wrong, can't find the wanted note
                    NSLog(@"something wrong, can't navigate to note %@", self.navigationObject);
                    NSBeep();
                    self.notesController.selectionIndex = NSNotFound;
                }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                [self.notesController scrollToSelection];
                //                [self.noteTextView.animator setHidden:NO];
                
            });
            
        }
        
        //            [self updateNoteText:[self selectedNote]];
        // reset swiping flag
        self.swipeNavigating = NO;
        self.navigationObject = nil;
        
        //        // perform text selection and hilite when needed
        //        double delayInSeconds = 0.0;
        //        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        //        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        //            if (self.swipeNavigating) {
        //                
        //                if ([self.navigationObject isEqualTo:[NSNull null]]) {
        //                    
        //                    self.notesController.selectionIndex = NSNotFound;
        //                    
        //                } else
        //                    // select here the wanted note, but defer scrolling the table to avoid blocking the animation
        //                    if (![self selectNotes:@[self.navigationObject] scrollingToSelection:NO]) {
        //                    // something wrong, can't find the wanted note
        //                    NSLog(@"something wrong, can't navigate to note %@", self.navigationObject);
        //                    NSBeep();
        //                    self.notesController.selectionIndex = NSNotFound;
        //                }
        //               
        //            }
        //            
        ////            [self updateNoteText:[self selectedNote]];
        //            // reset swiping flag
        //            self.swipeNavigating = NO;
        //            self.navigationObject = nil;
        //            
        //        });
        
    } else {
        // no UI job required, just reset the swiping flag
        self.swipeNavigating = NO;
    }
    
    if (self.noteTextWasFirstResponderWhileNavigating) {
        // restore the first responder status of the Note text view
        [self.window makeFirstResponder:self.noteTextView];
    }
    
}

#pragma mark - Actions

// category actions
- (IBAction)addCategory:(id)sender {
    
    if ([[self document] checkAddCategoryRegistrationLimit:1 showWarning:YES]) {
        
        [self addCategory];
        
    }
    
}

- (IBAction)deleteSelectedCategories:(id)sender
{
    
    [self.categoriesController deleteSelection:self];
    
}

- (IBAction)deleteClickedCategory:(id)sender
{
    
    [self.categoriesController deleteClicked:self];
    
}

- (IBAction)renameCategory:(id)sender
{
    
    id senderObject = [sender representedObject];
    
    if ([senderObject isKindOfClass:[NPCategory class]]) {
        [self selectCategories:@[senderObject] scrollingToSelection:YES];
    }
    
    [self renameItemInController:self.categoriesController];
    
}

- (IBAction)reorderTags:(id)sender {
    
    if ([sender tag] == 0) {
        // reorder all list
        [self.categoriesController resetCategoriesOrder];
    } else {
        // reorder selection
        [self.categoriesController resetSelectedCategoriesOrder];
    }
    
}

// note actions
- (IBAction)addNote:(id)sender {
    
    // remove notes limit for unregistered apps
    //    if ([[self document] checkAddNoteRegistrationLimit:1 showWarning:YES]) {
    
    [self addEmptyNoteEditingName:YES];
    
    //    }
    
}

- (IBAction)duplicateSelectedNotes:(id)sender
{
    
    [self duplicateNotesAtIndexes:[self.notesController selectionIndexes]];
    
}

- (IBAction)duplicateClickedNote:(id)sender
{
    
    NSInteger clickedRow = [self.notesController clickedRow];
    
    // make sure we select only the wanted row
    if ([self.notesController.arrangedObjects indexValid:clickedRow]) {
        [self duplicateNotesAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]];
    }
    
}

- (IBAction)deleteSelectedNotes:(id)sender {
    
    [self.notesController deleteSelection:sender];
    
}

- (IBAction)deleteClickedNote:(id)sender {
    
    [self.notesController deleteClicked:sender];
    
}

- (IBAction)deleteFoundNotes:(id)sender
{
    
    [self.notesController deleteArrangedObjects];
    
}

- (IBAction)unlinkSelectedNotes:(id)sender
{
    
    [self.notesController unlinkSelectedNotes:sender];
    
}

- (IBAction)unlinkClickedNote:(id)sender
{
    
    [self.notesController unlinkClickedNote:sender];
    
}

- (IBAction)unlinkFoundNotes:(id)sender
{
    
    [self.notesController unlinkAllNotes:sender];
    
}

- (IBAction)renameNote:(id)sender
{
    
    [self renameItemInController:self.notesController];
    
}

- (IBAction)openSelectedNotesInSeparateWindow:(id)sender
{
    
    [self openNoteWindowsForNotes:self.notesController.selectedObjects];
    
}

- (IBAction)openClickedNoteInSeparateWindow:(id)sender
{
    
    NSInteger clickedRow = [self.notesController clickedRow];
    
    NSArray *notes = self.notesController.arrangedObjects;
    if ([notes indexValid:clickedRow]) {
        [self openNoteWindowsForNotes:[notes objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]];
    }
    
}

- (IBAction)setNotesSortDescriptors:(id)sender
{
    
    NSString *columnIdentifier = nil;
    
    if ([sender tag] == 0) {
        columnIdentifier = kNoteTitleColumnIdentifier;
    } else if ([sender tag] == 1) {
        columnIdentifier = kNoteCreatedColumnIdentifier;
    } else {
        columnIdentifier = kNoteModifiedColumnIdentifier;
    }
    
    [self.notesController setSortColumn:columnIdentifier toKey:columnIdentifier];
    
}

- (IBAction)search:(id)sender
{
    
    // the search field is in the toolbar
    NSToolbar *toolbar = self.window.toolbar;
    if (![toolbar isVisible]) {
        // display the toolbar if it's hidden
        [toolbar setVisible:YES];
    }
    
    // move the focus to the search field
    [self.window makeFirstResponder:self.searchField];
    
}

- (IBAction)searchNotes:(id)sender {
    
    if (self.searchInProgress) {
        // we're already searching
        return;
    }
    
    // save now the search preferences to remember the new search string
    //    [self saveSearchPreferences];
    
    // filter the notes and try to mantain the current note selection if it satisfies the search criteria
    [self filterNotes:self.searchString keepSelection:YES];
    
}

- (IBAction)continueSearch:(id)sender
{
    
    // set tag to default, 1 = forward search
    NSInteger tag = 1;
    
    if ([sender isKindOfClass:[NSSegmentedControl class]]) {
        // the sender is a segmented control, get its underlying NSSegmentedCell
        NSSegmentedCell *segmentedCell = [sender cell];
        // get the tag of the selected segment
        tag = [segmentedCell tagForSegment:[segmentedCell selectedSegment]];
    } else {
        // get the tag of the sender
        tag = [sender tag];
        // defer the action to our searchScopeBarController to give visual feedback
        [self.searchScopeBarController.continueSearchSegmentedControl selectSegmentWithTag:tag];
        [self.searchScopeBarController.continueSearchSegmentedControl performClick:self];
        
        // return here since the actual action will be performed by our searchScopeBarController
        return;
    }
    
    // set the backward search bool according to the tag value
    BOOL backwardSearch = (tag == 0 ? YES : NO);
    
    // init bools from searchstyle options
    BOOL searchFoundNotes = (self.searchStyle & searchStyleFoundNotes);
    BOOL wrapAround = (self.searchStyle & searchStyleWrapAround);
    [self findStringInNotes:self.searchString
                    upStart:NO
             backwardSearch:backwardSearch
           searchFoundNotes:searchFoundNotes
                 wrapAround:wrapAround
                      quiet:NO];
    
}

- (IBAction)changeSearchMode:(id)sender {
    
    // sender is required to have an appropriate tag;
    // 1 = easy search
    // 2 = regex search
    NSInteger mode = [sender tag];
    
    if (mode != self.searchMode) {
        
        // need to update the appropriate menu item in search field menu
        NSMenuItem *menuItem;
        if ([sender isKindOfClass:[NSMenuItem class]]) {
            // sender is a menu and we assume this menu is the search field's one
            menuItem = sender;
        } else {
            // sender is some other control, retrieve our search field menu
            menuItem = [[self.searchField.cell searchMenuTemplate] itemWithTag:mode];
        }
        
        // set new mode
        self.searchMode = mode;
        
        // update the check marks on menu and placeholder on field
        [self updateSearchField:self.searchField withMenuItem:menuItem];
        
        //        [self saveSearchPreferences];
        
        // update filter
        [self searchNotes:self.searchField];
        
    }
    
}

- (IBAction)navigate:(id)sender
{
    
    [self.pageController navigate:sender];
    
}

- (IBAction)clearHistory:(id)sender
{
    
    [self.pageController clearHistory:sender];
    
}

- (IBAction)exportSelectedNotes:(id)sender
{
    
    [self.document exportNotes:self.selectedNotes];
    
}

- (IBAction)exportClickedNote:(id)sender
{
    
    NSInteger clickedRow = [self.notesController clickedRow];
    
    // make sure we select only the wanted row
    if ([self.notesController.arrangedObjects indexValid:clickedRow]) {
        [self.document exportNotes:[[self.notesController arrangedObjects] objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]];
    }
    
}

- (IBAction)exportFoundNotes:(id)sender
{
    
    [self.document exportNotes:[self.notesController arrangedObjects]];
    
}

// Sidebar actions

- (IBAction)toggleLists:(id)sender
{
    
    if (@available(macOS 11.0, *)) {
        // forward the call to first responder
        [NSApp sendAction:@selector(toggleSidebar:)
                       to:nil
                     from:sender];
        return;
    }

    [self toggleLists];
    
}

- (IBAction)toggleShowRecentNotesCategory:(id)sender
{
    
    self.showRecentNotesCategory = !self.showRecentNotesCategory;
    
}

- (IBAction)toggleShowNoCategory:(id)sender
{
    
    self.showNoCategory = !self.showNoCategory;
    
}

- (IBAction)toggleShowNoteCreatedColumn:(id)sender
{
    
    self.showNoteCreatedColumn = !self.showNoteCreatedColumn;
    
}

- (IBAction)toggleShowNoteModifiedColumn:(id)sender
{
    
    self.showNoteModifiedColumn = !self.showNoteModifiedColumn;
    
}

// text actions

- (IBAction)setDefaultStyle:(id)sender {
    
    //    // use this custom method to work around changeAttributes losing image info where present
    //    [self.noteTextView setSelectedTextAttributes:self.document.defaultStringAttributes];
    
    // invoke the changeAttributes method of NSTextView which in turn will invoke our convertAttributes method
    [self.noteTextView changeAttributes:self];
    
}

- (IBAction)resizeText:(id)sender {
    
    // use the standard tag for resizing text, we get the proper tag from a NSSegmentedControl category returning the tag of the clicked segment
    [[NSFontManager sharedFontManager] modifyFont:sender];
    
}

- (IBAction)toggleRuler:(id)sender {
    
    // connect this action to the toolbar ruler button to get the toolbar validtion call
    [self.noteTextView toggleRuler:sender];
    
}

- (IBAction)showSharingServicePicker:(id)sender
{
    
    // assume sender is a control
    NSControl *control = (NSControl *)sender;
    // get the control bounds
    NSRect bounds = control.bounds;
    // constant offset
    CGFloat yOffset = 3.0;
    // display the control's menu which is a sharing menu populated in our menu delegate handler
    [control.menu popUpMenuPositioningItem:nil
                                atLocation:NSMakePoint(NSMinX(bounds), NSMaxY(bounds) + yOffset)
                                    inView:control];
    
}

- (IBAction)shareFromService:(id)sender
{
    
    // get the string selected in the Note text view, if any
    NSAttributedString *selectedString = [self selectedString];
    
    if (selectedString) {
        
        // assume the sender's represented object is a NSSharingService item
        [[sender representedObject] performWithItems:@[selectedString]];
        
    }
    
}

//- (IBAction)editImage:(id)sender {
//    
//    // set up an object representing the image selected in the Note text view, if any
//    NPObjectMessenger *messenger = [[NPObjectMessenger alloc] initWithObject:[self.noteTextView indexOfSelectedImage]];
//    
//    // defer the handling to our text view subclass
//    [self.noteTextView editImage:messenger];
//    
//}


- (IBAction)toggleTagsBar:(id)sender {
    
    if (self.listsCollapsed) {
        return;
    }
    
    self.tagsBarVisible = !self.tagsBarVisible;
    
    if (self.tagsBarVisible) {
        [self.bottomBarController hideNavigationBarAnimating:NO];
    }
    
    [self.bottomBarController.view toggleAnimating:YES
                             withCompletionHandler:^{
        
        if ([self.window firstResponder] == self.window) {
            
            [self.window makeFirstResponder:self.noteTextView];
            
        }
        
    }];
    
}

#pragma mark - Zoom handling

- (IBAction)decreaseZoom:(id)sender
{
    if (self.noteTextView.zoomFactor > 0.25) {
        [self zoomToFactor:fmax([NPGlobalConstants normalizedFactor:self.noteTextView.zoomFactor quantum:0.25] - 0.25, 0.25)];
    }
}

- (IBAction)increaseZoom:(id)sender
{
    if (self.noteTextView.zoomFactor < 4.0) {
        [self zoomToFactor:fmin([NPGlobalConstants normalizedFactor:self.noteTextView.zoomFactor quantum:0.25] + 0.25, 4.0)];
    }
}

- (IBAction)resetZoom:(id)sender
{
    [self zoomToFactor:1.0];
}

- (IBAction)setZoom:(id)sender
{
    // get the popup
    NSPopUpButton *zoomPopup = (NSPopUpButton *)sender;
    // get the title
    NSString *zoomString = zoomPopup.selectedItem.title;
    // compute the zoom factor
    CGFloat zoomFactor = [[zoomString substringToIndex:zoomString.length - 1] floatValue] / 100;
    // set it in the note
    [self.noteTextView zoomToFactor:zoomFactor];
}

- (void)zoomToFactor:(CGFloat)factor
{
    [self.noteTextView zoomToFactor:factor];
}

- (void)handleMagnifyTextView:(NSNotification *)aNotification
{
    NSDictionary *zoomDictionary = (NSDictionary*)aNotification.object;
    if ([zoomDictionary[kTextViewKey] isEqualTo:self.noteTextView]) {
        [self updateZoomFactor:[zoomDictionary[kZoomFactorKey] floatValue]];
    }
}

- (void)updateZoomFactor:(CGFloat)zoomFactor
{
    NSToolbarItem *zoomTool = [[self.window toolbar] itemForIdentifier:kZoomToolIdentifier];
    NSPopUpButton *zoomPopup = (NSPopUpButton *)zoomTool.view;
    [self updateZoomPopup:zoomPopup withFactor:zoomFactor];
}

- (void)updateZoomPopup:(NSPopUpButton *)popup withFactor:(CGFloat)zoomFactor
{
    // compute the title string
    NSString *zoomString = [NSString stringWithFormat:@"%ld%@", (long)(floor(zoomFactor * 100)), @"%"];
    // display the current zoom factor as title
    [popup setTitle:zoomString];
}

//- (IBAction)removeTag:(id)sender
//{
//    
//    [self.document.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Remove Tag", @"Remove Tag")];
//    
//    id representedObject = [sender representedObject];
//    
//    NSArray *objectValue = [self.categoriesTokenField objectValue];
//    
//    objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", representedObject]];
//    
//    // trigger observing
//    [self.categoriesTokenField setObjectValue:objectValue];
//    
//    
//    // disabled alternative method using the text editor
//    //    NSText *tokenFieldEditor = [self.categoriesTokenField currentEditor];
//    //
//    //    [tokenFieldEditor replaceCharactersInRange:tokenFieldEditor.selectedRange withString:@""];
//    
//}

@end

API_AVAILABLE(macos(11.0))
@interface NPMainSplitViewController ()
@property (readwrite, nonatomic) NSMutableDictionary<NSToolbarItemIdentifier, NSTrackingSeparatorToolbarItem *> *separators;
@end

@implementation NPMainSplitViewController
- (void)installSeparatorWithIdentifier:(NSToolbarItemIdentifier)identifier
                               atIndex:(NSInteger)index
{
    NSTrackingSeparatorToolbarItem *item = [NSTrackingSeparatorToolbarItem trackingSeparatorToolbarItemWithIdentifier:identifier
                                                                                                            splitView:self.splitView
                                                                                                         dividerIndex:index];

    if (!self.separators) {
        self.separators = [NSMutableDictionary dictionaryWithDictionary:@{identifier: item}];
    } else {
        self.separators[identifier] = item;
    }
}

// MARK: - Split View delegate

// LEAVE IT TO DEFAULT BEHAVIOUR OF SPLIT VIEW CONTROLLER

// MARK: - Toolbar delegate

- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier willBeInsertedIntoToolbar:(BOOL)flag {
    return self.separators[itemIdentifier];
}

- (NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar
{
    return self.separators.allKeys;
}

- (NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar
{
    return @[];
}

@end
