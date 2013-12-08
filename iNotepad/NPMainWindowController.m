//
//  NPMainWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindowController.h"
#import "NSWindow+Additions.h"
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

//#import "NPImagePanelController.h"
#import "NPImageViewController.h"

//@interface NSCoder (PlistExplorer)
//
//- (id)_blobForCurrentObject; // returns the current blob object
//                             //- (void)setClass:(Class)arg1 forClassName:(NSString*)name;
//                             //- (void)reset;
//
//@end

@interface NPMainWindowController ()

// Persistence handling
- (void)savePreferences;
- (void)saveWindowFramePreferences;
- (void)saveSplitterFramesPreferences;
- (void)saveSidebarPreferences;
- (void)saveSortPreferences;
- (void)saveSearchPreferences;
- (void)saveSelectionPreferences;
- (void)saveTextPreferences;
- (void)loadPreferences;
- (void)loadSplitterFramesPreferences;
- (void)loadListsPreferences;

// events handling
- (void)noteSelectionChanged;
- (void)categorySelectionChanged;
//- (void)aboutToUndo:(NSNotification *)notification;

// Text handling
//- (void)setupNoteText;

// Interface handling
//- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width;
- (void)toggleLists;
- (void)selectRange:(NSRange)range hilite:(BOOL)hilite;
//- (void)scrollToRangeAndHilite:(NSValue *)rangeValue;
//- (void)hiliteRange:(NSValue *)rangeValue;
- (void)updateNoteText:(NSManagedObject *)note;
- (void)updateSelectionInNote:(NPNote *)note;
- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem;
- (void)updateSearchScopeBarForCategories:(NSArray *)categories;
- (void)handleScopeBarWithRange:(NSRange)matchedRange;
- (void)handleRulerUnitsChange:(NSNotification *)aNotification;
- (void)showNoteCreatedColumnChanged;
- (void)showNoteModifiedColumnChanged;
- (void)showRecentNotesCategoryChanged;
- (void)showNoCategoryChanged;

// Data handling
- (NSArray *)selectedURIsInController:(NPManagedObjectsArrayController *)controller;
- (BOOL)selectObjects:(NSArray *)objects inController:(NSArrayController *)controller;
//- (void)removeNotes:(NSArray *)notesToRemove delete:(BOOL)delete;

// Categories Handling
- (void)addCategory;

// Notes handling
- (NPNote *)noteForRow:(NSInteger)row;
- (void)addEmptyNote:(BOOL)selectRow editNoteName:(BOOL)editName;
- (void)duplicateNotesAtIndexes:(NSIndexSet *)notesIndexes;
- (BOOL)selectedNoteChanged;

// Search Handling
- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection;
- (void)findStringInNotes:(NSString *)findString 	// This method will search for a string inside the found notes
				  upStart:(BOOL)upStart				// if YES, it will start from the beginning of current note
		   backwardSearch:(BOOL)backwardSearch		// if YES, it will search backward
		 searchFoundNotes:(BOOL)searchFoundNotes	// if NO, it will search only inside the current note
			   wrapAround:(BOOL)wrapAround			// if YES, it will keep on searching from the beginning when end of search range is reached
					quiet:(BOOL)quiet;				// if YES, it will not beep when no match is found
- (NSRange)findString:(NSString *)findString inString:(NSString *)sourceString range:(NSRange)rangeToMatch backwardSearch:(BOOL)backwardSearch;
- (void)searchScopeChanged;
- (void)resetSearch;

// Edit Handling
- (BOOL)endEditing;

// Text properties
//@property (strong, nonatomic) NSTextStorage *noteTextStorage;
//@property (strong, nonatomic) NSLayoutManager *noteLayoutManager;

// Message properties
@property (strong, nonatomic) NSString *messageOnNote;
@property (readwrite, nonatomic) BOOL shouldDisplayMessageOnNote;

// panel properties
//@property (strong, nonatomic) NPImagePanelController *imagePanelController;
@property (strong, nonatomic) NPImageViewController *imageViewController;

// search properties
@property (readwrite, nonatomic) NSRange storedMatchedRange;

// Status properties
@property (readwrite, nonatomic) BOOL preferencesInited;
@property (readwrite, nonatomic) BOOL swipeNavigating;
@property (readwrite, nonatomic) BOOL swipeTransitionConfirmed;
@property (readwrite, nonatomic) BOOL listsCollapsed;
@property (readwrite, nonatomic) float dividerPosition;
@property (readwrite, nonatomic) BOOL searchInProgress;
@property (readwrite, nonatomic) BOOL loadingText;
@property (readwrite, nonatomic) BOOL noteTextWasFirstResponderWhileNavigating;
@property (readwrite, nonatomic) BOOL animating;

// Token properties
//@property (strong, nonatomic) NSMutableArray *notesToIncludeInFilter;
//@property (strong, nonatomic) NSManagedObject *editedObject;
//@property (strong, nonatomic) Note *noteBeingEdited;
//@property (strong, nonatomic) NSView *editedView;

@end

const CGFloat LARGE_NUMBER_FOR_TEXT = 1.0e7; // Any larger dimensions and the text could become blurry.
static void* const KVO_CONTEXT_NOTES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_SEARCH_SCOPE_CHANGED = (void *)@"KVO_CONTEXT_SEARCH_SCOPE_CHANGED";
static void* const KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED";
static void* const KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED";
static void* const KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED = (void *)@"KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED";
static void* const KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED = (void *)@"KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED";
static void* const KVO_CONTEXT_SORT_CHANGED = (void *)@"KVO_CONTEXT_SORT_CHANGED";

@implementation NPMainWindowController

- (id)init
{
    
    self = [super initWithWindowNibName:@"NPDocument"];
    
    if (self) {
        // Closing the main window will close also the document
		[self setShouldCloseDocument:YES];
        self.shouldCascadeWindows = NO;
        
        // init to a not found range
        self.storedMatchedRange = NSNotFoundRange;
        
//        // init notes columns vars
//        _showNoteCreatedColumn = YES;
//        _showNoteModifiedColumn = YES;
        
//        // catch the quit notification
//        [[NSNotificationCenter defaultCenter] addObserver:self
//                                                 selector:@selector(documentClosing)
//                                                     name:NSApplicationWillTerminateNotification
//                                                   object:nil];

    }
    
    return self;
    
}

//- (id)initWithWindow:(NSWindow *)window
//{
//	
//	NSLog(@"initWithWindow is not appropriate init method for Main Window Controller");
//
//	return nil;
//	
//}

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

- (void)dealloc
{
    
    // we're about to die, make sure no table refers to us as delegate - crash when restoring versions
//    self.notesTable.delegate = nil;
//    self.categoriesTable.delegate = nil;
    
    // remove as observer
    [self.notesController removeObserver:self
                              forKeyPath:@"selectionIndexes"
                                 context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
    
    [self.notesController removeObserver:self
                              forKeyPath:@"sortDescriptors"
                                 context:KVO_CONTEXT_SORT_CHANGED];
    
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selectionIndexes"
                                      context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];
    
    [self removeObserver:self
              forKeyPath:@"searchScope"
                 context:KVO_CONTEXT_SEARCH_SCOPE_CHANGED];
    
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

    [[NSNotificationCenter defaultCenter] removeObserver:self];

    // nil the textView (unsafe_unretained)
    self.noteText = nil;
    
}

- (void)windowDidLoad
{
    
    [super windowDidLoad];
  
    [self.window setMovableByWindowBackground:YES];
    
    //create our text system
	// give a margin of 5 pixels to the note text field
	[self.noteText setTextContainerInset:NSMakeSize(5, 8)];
    
    // Toolbar stuff
	// the menu for text size segmented tool in text only view
	NSMenu *textSizeMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Text Size", @"Text Size Title")];
    
	NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Bigger", @"Bigger Size Title")
												   action:@selector(modifyFont:)
											keyEquivalent:@""];
	[item setTag:3];
	[item setTarget:[NSFontManager sharedFontManager]];
	
	[textSizeMenu addItem:item];
	
	item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Smaller", @"Smaller Size Title")
                                       action:@selector(modifyFont:)
                                keyEquivalent:@""];
	[item setTag:4];
	[item setTarget:[NSFontManager sharedFontManager]];
	
	[textSizeMenu addItem:item];
	
	item = [[NSMenuItem alloc] initWithTitle:[textSizeMenu title]
									   action:NULL
								keyEquivalent:@""];
	
	[item setSubmenu:textSizeMenu];
    
	[self.textSizeTool setMenuFormRepresentation:item];

//    self.noteTextStorage = self.noteText.textStorage;
    
//    [self setupNoteText];
    
//    self.noteText.layoutManager.delegate = self;
    
//    // set up tab behaviour
//    self.categoriesTable.disableTabEditing = YES;
//    self.notesTable.disableTabEditing = YES;
//    self.notesTable.disableDoubleClickEditing = YES;
//    self.noteText.nextKeyView = self.categoriesTable;
    
//    NSScrollView *scrollView = (NSScrollView *)self.noteText.superview.superview;
//    scrollView.backgroundColor = [NSColor underPageBackgroundColor];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    [self loadPreferences];
    
    // observe the notes controller's selection
    [self.notesController addObserver:self
                           forKeyPath:@"selectionIndexes"  //@"selectedObjects"  //
                              options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                              context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];

     // observe the notes controller's sort
    [self.notesController addObserver:self
                           forKeyPath:@"sortDescriptors"  //@"selectedObjects"  //
                              options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                              context:KVO_CONTEXT_SORT_CHANGED];

   // observe the category controller's selection
    [self.categoriesController addObserver:self
                                forKeyPath:@"selectionIndexes"  //@"selectedObjects"  //
                                   options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                                   context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];

    // observe the searchScope property
    [self addObserver:self
           forKeyPath:@"searchScope"
              options:0
              context:KVO_CONTEXT_SEARCH_SCOPE_CHANGED];

    // observe the displayed notes columns property
    [self addObserver:self
           forKeyPath:@"showNoteCreatedColumn"
              options:0
              context:KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED];

    [self addObserver:self
           forKeyPath:@"showNoteModifiedColumn"
              options:0
              context:KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED];

    // observe the displayed calculated categories property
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

    // observe the undo manager
//    [[NSNotificationCenter defaultCenter] addObserver:self
//                                             selector:@selector(aboutToUndo:)
//                                                 name:NSUndoManagerWillUndoChangeNotification
//                                               object:nil];
//
//    [[NSNotificationCenter defaultCenter] addObserver:self
//                                             selector:@selector(aboutToUndo:)
//                                                 name:NSUndoManagerWillRedoChangeNotification
//                                               object:self.managedObjectContext.undoManager];

}

//- (void)objectDidBeginEditing:(id)editor
//{
//    
////    [super objectDidBeginEditing:editor];
//    [self.document objectDidBeginEditing:self];
//    NSLog(@"editing with editor %@", editor);
//    
//}
//
//- (void)objectDidEndEditing:(id)editor
//{
//    
////    [super objectDidEndEditing:editor];
//    [self.document objectDidEndEditing:self];
//    NSLog(@"end editing with editor %@", editor);
//    
//}

//- (void)controllerRearrangedObjects:(NSNotification *)notification
//{
//    
//    if (self.editedView) {
//        
//        double delayInSeconds = 1.0;
//        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//            [self.window makeFirstResponder:self.editedView];
//        });
//        
////        [self.window performSelector:@selector(makeFirstResponder:) withObject:self.editedView afterDelay:.1];
//        
//        self.editedView = nil;
//        
//    }
//    
//}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTES_SELECTION_CHANGED) {
        
        [self noteSelectionChanged];
        
    } else if (context == KVO_CONTEXT_SORT_CHANGED) {
        
        [self saveSortPreferences];
        
    } else if (context == KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED) {
        
        [self categorySelectionChanged];
        
    } else if (context == KVO_CONTEXT_SEARCH_SCOPE_CHANGED) {
        
        [self searchScopeChanged];
    
    } else if (context == KVO_CONTEXT_SHOW_NOTE_CREATED_COLUMN_CHANGED) {
        
        [self showNoteCreatedColumnChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_NOTE_MODIFIED_COLUMN_CHANGED) {
        
        [self showNoteModifiedColumnChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_RECENT_CATEGORY_CHANGED) {
        
        [self showRecentNotesCategoryChanged];
        
    } else if (context == KVO_CONTEXT_SHOW_NO_CATEGORY_CHANGED) {
        
        [self showNoCategoryChanged];
        
    } else {
        
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }
    
//    if ([keyPath isEqualToString:@"selectionIndexes"]) {
//        
//        if (object == self.notesController) {
//                        
//            //        BOOL noteMessageVisible =self.shouldDisplayMessageOnNote;
//            
//            //        [self updateNoteMessage];
//            
//            //        Note *oldNote = change[NSKeyValueChangeOldKey];
//            //        Note *newNote = change[NSKeyValueChangeNewKey];
//            
////            Note *newNote = (Note *)[self selectedNote];
////            
////            if ([newNote isEqual:self.lastSelectedNote]) {
////                return;
////            }
////            
////            [self.managedObjectContext processPendingChanges];
////            [self.managedObjectContext.undoManager disableUndoRegistration];
////            self.lastSelectedNote.selectedRange = self.noteText.selectedRange;
////            [self.managedObjectContext processPendingChanges];
////            [self.managedObjectContext.undoManager enableUndoRegistration];
////            
////            self.lastSelectedNote = newNote;
//            
//            if (!self.swipeNavigating) {
//                
//                double delayInSeconds = .0;
//                dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//                dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                    [self updateNoteText:[self selectedNote]];
//                });
//                
//                //                    [self performSelector:@selector(updateNoteText:) withObject:lastSelectedNote afterDelay:0.25];
//            }
//            
//            //        if (self.shouldDisplayMessageOnNote) {
//            //            // bizarre case when text field is not visible layout manager delegate don't get called
//            //            [self updateNoteText:lastSelectedNote];
//            //        }
//            
//        } else if (object == self.categoriesController) {
//                        
//            if (self.searchString.length > 0) {
//                if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
//                    // if not Option key pressed reset the search string
//                    //            [self.searchField setStringValue:@""];
//                    self.searchString = @"";
//                    // this call will clean database
//                    [self filterNotes:self.searchString keepSelection:YES];
//                }
//            }
//            
//            [self updateSearchScopeBarForCategories:self.categoriesController.selectedObjects];
//            
//        }
//
//    }
    
//    } else if ([keyPath isEqualToString:@"objectsRearranged"]) {
//        
//        if (self.editedView) {
//            
//            [self.window makeFirstResponder:self.editedView];
//            
//            self.editedView = nil;
//            
//        }
//        
//    }
    
    
}

//- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
//{
//
////    NSSplitView *splitView = [[[self.window contentView] subviews] objectAtIndex:0];
////    
////    NSAssert([splitView isKindOfClass:[NSSplitView class]], @"Not the expected NSSplitview object");
////   
////    NSArray *splitViewPanes = splitView.subviews;
////    NSInteger count = splitViewPanes.count;
////    
////    NSMutableArray *splitPaneWidths = [NSMutableArray arrayWithCapacity:count];
////    for (NSView *pane in splitViewPanes) {
////        [splitPaneWidths addObject:@(pane.bounds.size.width)];
////    }
////    
////    NSLog(@"Window panes: %@", splitPaneWidths);
////    
////    [coder encodeObject:splitPaneWidths forKey:@"splitPaneWidths"];
//    
//}

//- (void)restoreStateWithCoder:(NSCoder *)coder
//{
//  
//    NSArray *splitPaneWidths = [coder decodeObjectForKey:@"splitPaneWidths"];
//    NSInteger count = splitPaneWidths.count - 1;
//
//    NSSplitView *splitView = [[[self.window contentView] subviews] objectAtIndex:0];
//    
//    NSAssert([splitView isKindOfClass:[NSSplitView class]], @"Not the expected NSSplitview object");
//    
//    float width = 0.0;
//    for (NSInteger i = 0; i < count; i++) {
//        
//        NSNumber *widthNumber = splitPaneWidths[i];
//        width = width + widthNumber.floatValue;
//        [splitView setPosition:width ofDividerAtIndex:i];
//        
//    }
//
//}


#pragma mark - Persistence handling

- (void)savePreferences
{
	
//	NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    	
//	[userDefaults setBool:[self.noteText smartInsertDeleteEnabled] forKey:@"smartCopyPaste"];
//	[userDefaults setBool:[self.noteText isAutomaticQuoteSubstitutionEnabled] forKey:@"smartQuotes"];
//	[userDefaults setBool:[self.noteText isAutomaticLinkDetectionEnabled] forKey:@"smartLinks"];
//	[userDefaults setBool:[self.noteText isContinuousSpellCheckingEnabled] forKey:@"checkSpelling"];
//	[userDefaults setBool:[self.noteText isGrammarCheckingEnabled] forKey:@"checkGrammar"];
//    [userDefaults setBool:[self.noteText isAutomaticTextReplacementEnabled] forKey:@"textReplacement"];
//    [userDefaults setBool:[self.noteText isAutomaticDashSubstitutionEnabled] forKey:@"smartDashes"];
//    [userDefaults setBool:[self.noteText isAutomaticSpellingCorrectionEnabled] forKey:@"autoCorrectSpelling"];
    
    // store preferences on a DB basis
	
	// the subwindows
    
    //	NSArray *orderedWindows = [NSApp orderedWindows];
    //
    //	NSArray *windowControllers = [self windowControllers];
    //	NSMutableArray *windowsArray = [NSMutableArray arrayWithCapacity:[windowControllers count] - 1];
    //	NSUInteger i, count = [windowControllers count];
    //	for (i = 1; i < count; i++) {
    //		NoteWindowController *windowController = [windowControllers objectAtIndex:i];
    //		[windowsArray addObject:[NSDictionary dictionaryWithObjectsAndKeys:
    //								 [NSNumber numberWithInteger:[windowController noteID]], @"noteID",
    //								 [[windowController window] stringWithSavedFrame], @"windowFrame",
    //								 [NSNumber numberWithInteger:[orderedWindows indexOfObject:[windowController window]]], @"windowOrder",
    //								 [NSNumber numberWithBool:[[windowController window] isMiniaturized]], @"windowMinimized", nil]];
    //	}
    //
    //	NSData *windowsArrayData = [NSKeyedArchiver archivedDataWithRootObject:windowsArray];
    //	[prefs setPrefBlobValue:windowsArrayData
    //					forType:@"Window"
    //				   withName:@"SubWindows"];
    
	// the window frame
    [self saveWindowFramePreferences];
//    [DocumentPreference setPrefString:[self.window stringWithSavedFrame]
//                              forType:@"Window"
//                             withName:@"Frame"
//               inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefStringValue:[[self mainWindow] stringWithSavedFrame] forType:@"Window" withName:@"Frame"];
	
	// the Lists Frames
    [self saveSplitterFramesPreferences];
    
////    NSArray *splitViewPanes = self.splitView.subviews;
////    
////    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:0] frame])
////                              forType:@"Splitter"
////                             withName:@"CategoriesFrame"
////               inManagedObjectContext:self.managedObjectContext];
////    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
////	
////    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:1] frame])
////                              forType:@"Splitter"
////                             withName:@"NotesFrame"
////               inManagedObjectContext:self.managedObjectContext];
//
//    [DocumentPreference setPrefString:NSStringFromRect([[self.listsSplitView.subviews objectAtIndex:0] frame])
//                              forType:@"Splitter"
//                             withName:@"CategoriesFrame"
//               inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
//	
//    [DocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:0] frame])
//                              forType:@"Splitter"
//                             withName:@"NotesFrame"
//               inManagedObjectContext:self.managedObjectContext];
//
//	// the collapsed status
//    [DocumentPreference setPrefBoolean:self.listsCollapsed
//                               forType:@"Sidebar"
//                              withName:@"ListsCollapsed"
//                inManagedObjectContext:self.managedObjectContext];
//    
//	// the Main frames
//    //	rectString = NSStringFromRect([[listsView superview] frame]);
//    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"ListsFrame"];
//	
////    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:2] frame])
////                              forType:@"Splitter"
////                             withName:@"NoteTextFrame"
////               inManagedObjectContext:self.managedObjectContext];
//    [DocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:1] frame])
//                              forType:@"Splitter"
//                             withName:@"NoteTextFrame"
//               inManagedObjectContext:self.managedObjectContext];
//    //	rectString = NSStringFromRect([noteView frame]);
//    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"NoteTextFrame"];
	
	// categories sidebar prefs
    [self saveSidebarPreferences];
    
//    [DocumentPreference setPrefBoolean:self.showNoCategory
//                               forType:@"Sidebar"
//                              withName:@"ShowNoCategory"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBoolValue:showNoCategory forType:@"Sidebar" withName:@"ShowNoCategory"];
//    [DocumentPreference setPrefBoolean:self.showLastImport
//                               forType:@"Sidebar"
//                              withName:@"ShowLastImport"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBoolValue:showLastImport forType:@"Sidebar" withName:@"ShowLastImport"];
//    
//	// notes list prefs
//    [DocumentPreference setPrefString:[self.notesController.tableView saveColumnsString]
//                              forType:@"Sidebar"
//                             withName:@"NotesColumns"
//               inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefStringValue:[tableNotesController saveColumnsString]
//    //					  forType:@"Sidebar" withName:@"NotesColumns"];
//    [DocumentPreference setPrefBoolean:self.showNoteCreatedColumn
//                               forType:@"Sidebar"
//                              withName:@"ShowNoteCreatedColumn"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBoolValue:showNoteCreatedColumn
//    //					forType:@"Sidebar" withName:@"NotesCreatedColumnVisible"];
//    [DocumentPreference setPrefBoolean:self.showNoteModifiedColumn
//                               forType:@"Sidebar"
//                              withName:@"ShowNoteModifiedColumn"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBoolValue:showNoteModifiedColumn
//    //					forType:@"Sidebar" withName:@"NotesModifiedColumnVisible"];
	
//	// sort prefs
//	NSData *sortDescriptorsData;
//	
//	// categories sort
////	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[self.categoriesController sortDescriptors]];
////	//NSLog(@"sort data: %@", sortDescriptorsData);
////    [DocumentPreference setPrefBlob:sortDescriptorsData
////                            forType:@"Sidebar"
////                           withName:@"CategoriesSortDescriptors"
////             inManagedObjectContext:self.managedObjectContext];
////    //	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"CategoriesSortDescriptors"];
    
	// notes sort
    [self saveSortPreferences];
    
//	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[self.notesController sortDescriptors]];
//	//NSLog(@"sort data: %@", sortDescriptorsData);
//    [DocumentPreference setPrefBlob:sortDescriptorsData
//                            forType:@"Sidebar"
//                           withName:@"NotesSortDescriptors"
//             inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"NotesSortDescriptors"];
    
    // search
    [self saveSearchPreferences];
    
//	// search mode (1 simple, 2 regex)
//    [DocumentPreference setPrefInteger:self.searchMode
//                               forType:@"Find"
//                              withName:@"SearchMode"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefIntegerValue:searchMode forType:@"Find" withName:@"SearchMode"];
//	// search style (1 found notes, 2 wrap around)
//    [DocumentPreference setPrefInteger:self.searchStyle
//                               forType:@"Find"
//                              withName:@"SearchStyle"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefIntegerValue:searchStyle forType:@"Find" withName:@"SearchStyle"];
//	// search string
//    [DocumentPreference setPrefString:self.searchString
//                              forType:@"Find"
//                             withName:@"SearchString"
//               inManagedObjectContext:self.managedObjectContext];
//	// search scope
//    [DocumentPreference setPrefInteger:self.searchScope
//                               forType:@"Find"
//                              withName:@"SearchScope"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefIntegerValue:[[scopeMatrix selectedCell] tag] forType:@"Find" withName:@"SearchScope"];
	
	// cursor persistence
    [self saveSelectionPreferences];
    
//    //	BOOL setSelection = NO;
//    //	if ([notesArray count] != [[mDB notes] recordCount]) {
//    //		setSelection = YES;
//    //		[self setSelectionFlag:YES];
//    //	}
//    //	[prefs setPrefBoolValue:setSelection forType:@"Notes" withName:@"SqlQuery"];
//    
//	// Current categories ids
//    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]]
//                            forType:@"Notes"
//                           withName:@"Categories"
//             inManagedObjectContext:self.managedObjectContext];
//    
//	// Current notes ids
//    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]]
//                            forType:@"Notes"
//                           withName:@"List"
//             inManagedObjectContext:self.managedObjectContext];
    
//    NSLog(@"saving notes selection: %@", [self selectedNoteIDs]);
	
	// ruler status
    [self saveTextPreferences];
    
//    [DocumentPreference setPrefBoolean:[self.noteText isRulerVisible]
//                               forType:@"Notes"
//                              withName:@"RulerVisible"
//                inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefBoolValue:[noteText isRulerVisible] forType:@"Notes" withName:@"RulerVisible"];

//    // make sure prefs get saved in context
//    [self.managedObjectContext save:nil];
	
}

- (void)saveWindowFramePreferences
{
    
    [NPDocumentPreference setPrefString:[self.window stringWithSavedFrame]
                              forType:@"Window"
                             withName:@"Frame"
               inManagedObjectContext:self.prefsContext];
	
    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveSplitterFramesPreferences
{
    
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.listsSplitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"CategoriesFrame"
               inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
	
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"NotesFrame"
               inManagedObjectContext:self.prefsContext];
    
	// the collapsed status
    [NPDocumentPreference setPrefBoolean:self.listsCollapsed
                               forType:@"Sidebar"
                              withName:@"ListsCollapsed"
                inManagedObjectContext:self.prefsContext];
    
	// the Main frames
    [NPDocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:1] frame])
                              forType:@"Splitter"
                             withName:@"NoteTextFrame"
               inManagedObjectContext:self.prefsContext];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveSidebarPreferences
{
    
    // categories sidebar prefs
    [NPDocumentPreference setPrefBoolean:self.showNoCategory
                                 forType:@"Sidebar"
                                withName:@"ShowNoCategory"
                  inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBoolValue:showNoCategory forType:@"Sidebar" withName:@"ShowNoCategory"];
    [NPDocumentPreference setPrefBoolean:self.showRecentNotesCategory
                                 forType:@"Sidebar"
                                withName:@"ShowLastImport"
                  inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBoolValue:showLastImport forType:@"Sidebar" withName:@"ShowLastImport"];
    
	// notes list prefs
    [NPDocumentPreference setPrefString:[self.notesController.tableView saveColumnsString]
                                forType:@"Sidebar"
                               withName:@"NotesColumns"
                 inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefStringValue:[tableNotesController saveColumnsString]
    //					  forType:@"Sidebar" withName:@"NotesColumns"];
    [NPDocumentPreference setPrefBoolean:self.showNoteCreatedColumn
                                 forType:@"Sidebar"
                                withName:@"ShowNoteCreatedColumn"
                  inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBoolValue:showNoteCreatedColumn
    //					forType:@"Sidebar" withName:@"NotesCreatedColumnVisible"];
    [NPDocumentPreference setPrefBoolean:self.showNoteModifiedColumn
                                 forType:@"Sidebar"
                                withName:@"ShowNoteModifiedColumn"
                  inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBoolValue:showNoteModifiedColumn
    //					forType:@"Sidebar" withName:@"NotesModifiedColumnVisible"];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveSortPreferences
{

	// sort prefs
	NSData *sortDescriptorsData;
	
	// categories sort
    //	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[self.categoriesController sortDescriptors]];
    //	//NSLog(@"sort data: %@", sortDescriptorsData);
    //    [DocumentPreference setPrefBlob:sortDescriptorsData
    //                            forType:@"Sidebar"
    //                           withName:@"CategoriesSortDescriptors"
    //             inManagedObjectContext:self.managedObjectContext];
    //    //	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"CategoriesSortDescriptors"];
 
    // notes sort
	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[self.notesController sortDescriptors]];
	//NSLog(@"sort data: %@", sortDescriptorsData);
    [NPDocumentPreference setPrefBlob:sortDescriptorsData
                            forType:@"Sidebar"
                           withName:@"NotesSortDescriptors"
             inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"NotesSortDescriptors"];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveSearchPreferences
{

    // search mode (1 simple, 2 regex)
    [NPDocumentPreference setPrefInteger:self.searchMode
                               forType:@"Find"
                              withName:@"SearchMode"
                inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefIntegerValue:searchMode forType:@"Find" withName:@"SearchMode"];
	// search style (1 found notes, 2 wrap around)
    [NPDocumentPreference setPrefInteger:self.searchStyle
                               forType:@"Find"
                              withName:@"SearchStyle"
                inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefIntegerValue:searchStyle forType:@"Find" withName:@"SearchStyle"];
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
    //	[prefs setPrefIntegerValue:[[scopeMatrix selectedCell] tag] forType:@"Find" withName:@"SearchScope"];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveSelectionPreferences
{
    
    // selection persistence
    
	// Current categories ids
    [NPDocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]]
                            forType:@"Notes"
                           withName:@"Categories"
             inManagedObjectContext:self.prefsContext];
    
	// Current notes ids
    [NPDocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]]
                            forType:@"Notes"
                           withName:@"List"
             inManagedObjectContext:self.prefsContext];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)saveTextPreferences
{

    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
	[userDefaults setBool:[self.noteText smartInsertDeleteEnabled] forKey:@"smartCopyPaste"];
	[userDefaults setBool:[self.noteText isAutomaticQuoteSubstitutionEnabled] forKey:@"smartQuotes"];
	[userDefaults setBool:[self.noteText isAutomaticLinkDetectionEnabled] forKey:@"smartLinks"];
	[userDefaults setBool:[self.noteText isContinuousSpellCheckingEnabled] forKey:@"checkSpelling"];
	[userDefaults setBool:[self.noteText isGrammarCheckingEnabled] forKey:@"checkGrammar"];
    [userDefaults setBool:[self.noteText isAutomaticTextReplacementEnabled] forKey:@"textReplacement"];
    [userDefaults setBool:[self.noteText isAutomaticDashSubstitutionEnabled] forKey:@"smartDashes"];
    [userDefaults setBool:[self.noteText isAutomaticSpellingCorrectionEnabled] forKey:@"autoCorrectSpelling"];

    // ruler status
    [NPDocumentPreference setPrefBoolean:[self.noteText isRulerVisible]
                               forType:@"Notes"
                              withName:@"RulerVisible"
                inManagedObjectContext:self.prefsContext];
    //	[prefs setPrefBoolValue:[noteText isRulerVisible] forType:@"Notes" withName:@"RulerVisible"];

    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }
   
}

- (void)loadPreferences
{
  
    // the toolbar
    [self setLock:self.document.requirePassword];
    
    // the window settings
    NSString *savedWindowFrame = [NPDocumentPreference prefStringForType:@"Window"
                                                              withName:@"Frame"
                                                          defaultValue:nil
                                                inManagedObjectContext:self.prefsContext];

    if (savedWindowFrame) {
		[self.window setFrameFromString:savedWindowFrame];
		// ensure window visibility
		[self.window validateWindowPosition];
	}
//
//    // the notes list columns settings
//    [self.notesController.tableView setColumns:[NPDocumentPreference prefStringForType:@"Sidebar"
//                                                                              withName:@"NotesColumns"
//                                                                          defaultValue:nil
//                                                                inManagedObjectContext:self.prefsContext]];
    
    // the splitters settings
	[self loadSplitterFramesPreferences];

    // pref data
	NSData *data = nil;
	NSArray *array = nil;
    
    // sort prefs
	
    // categories sort
	
	// try to retrieve them from prefs
//    data = [DocumentPreference prefBlobForType:@"Sidebar"
//                                      withName:@"CategoriesSortDescriptors"
//                                  defaultValue:nil
//                        inManagedObjectContext:self.managedObjectContext];
//
//	if (data) {
//		//NSLog(@"sort data: %@", sortDescriptorsData);
//        @try {
//            array = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//        }
//        @catch (NSException *exception) {
//            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
//                array = nil;
//            }
//        }
//    }
//	
//	if (!array) {
//		// create a default descriptor
//		NPCategoriesArraySortDescriptor *defaultSort = [[NPCategoriesArraySortDescriptor alloc] initWithKey:@"categoryName"
//                                                                                                  ascending:YES
//                                                                                                   selector:@selector(localizedCaseInsensitiveCompare:)];
//		array = [NSArray arrayWithObject:defaultSort];
//	}
//    
//	// this will trigger a change so lock change trigger
//	[self.categoriesController setSortDescriptors:array];
//
//    // reset props
//	data = nil;
//	array = nil;
    
	// notes sort
    data = [NPDocumentPreference prefBlobForType:@"Sidebar"
                                      withName:@"NotesSortDescriptors"
                                  defaultValue:nil
                        inManagedObjectContext:self.prefsContext];

	if (data) {
		//NSLog(@"sort data: %@", sortDescriptorsData);
        @try {
            array = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                array = nil;
            }
        }
	}
	
	if (!array || [array count] == 0) {
		// create a default descriptor
		NPNotesArraySortDescriptor *defaultSort = [[NPNotesArraySortDescriptor alloc] initWithKey:@"noteTitle"
                                                                                        ascending:YES
                                                                                         selector:@selector(localizedCaseInsensitiveCompare:)];
		array = [NSArray arrayWithObject:defaultSort];
	}
	
    self.notesController.sortDescriptors = array;

//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    
//    // default font
//	data = [userDefaults objectForKey:kDefaultFontKey];
//	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//    data = [userDefaults objectForKey:kDefaultFontColorKey];
//    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//	self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
//                                     NSForegroundColorAttributeName : defaultFontColor};

    // text options
//	[self.noteText setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
//	[self.noteText setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
//	[self.noteText setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
//	[self.noteText setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
//	[self.noteText setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
//	[self.noteText setAutomaticTextReplacementEnabled:[userDefaults boolForKey:@"textReplacement"]];
//	[self.noteText setAutomaticDashSubstitutionEnabled:[userDefaults boolForKey:@"smartDashes"]];
//	[self.noteText setAutomaticSpellingCorrectionEnabled:[userDefaults boolForKey:@"autoCorrectSpelling"]];

    // must give some time to let the window appear and correctly update the notes list, (.25 seems to be enough, why? quien sabe...)
    double delayInSeconds = 0.25;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [self loadListsPreferences];
    });
    
//    [self performSelector:@selector(loadListsPreferences) withObject:nil afterDelay:0.25];
    
}

- (void)loadSplitterFramesPreferences
{
    
    BOOL listsCollapsed = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                        withName:@"ListsCollapsed"
                                                    defaultValue:NO
                                          inManagedObjectContext:self.prefsContext];
    
    NSString *rectString = [NPDocumentPreference prefStringForType:@"Splitter"
                                                        withName:@"CategoriesFrame"
                                                    defaultValue:nil
                                          inManagedObjectContext:self.prefsContext];
    
    if (!rectString) {
        // likely first open, just bail out
        return;
    }
    
    NSRect rect = NSRectFromString(rectString);
    float categoriesWidth = rect.size.width;
    
    if (categoriesWidth > 112) {
        // retrieve the panes splt view
        //        [self.splitView setPosition:categoriesWidth ofDividerAtIndex:0];
        [self.listsSplitView setPosition:categoriesWidth ofDividerAtIndex:0];
    }
    
    rectString = [NPDocumentPreference prefStringForType:@"Splitter"
                                              withName:@"NotesFrame"
                                          defaultValue:nil
                                inManagedObjectContext:self.prefsContext];
    
    rect = NSRectFromString(rectString);
    float listsWidth = rect.size.width;
    if (listsWidth > 112 + 150) {
        [self.splitView setPosition:listsWidth ofDividerAtIndex:0];
    }
    
    if (listsCollapsed) {
        [self toggleLists];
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
//    BOOL showColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
//                                                      withName:@"ShowNoteCreatedColumn"
//                                                  defaultValue:YES
//                                        inManagedObjectContext:self.prefsContext];
	self.showNoteCreatedColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                                 withName:@"ShowNoteCreatedColumn"
                                                             defaultValue:YES
                                                   inManagedObjectContext:self.prefsContext];
    
//    showColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
//                                                 withName:@"ShowNoteModifiedColumn"
//                                             defaultValue:YES
//                                   inManagedObjectContext:self.prefsContext];
    self.showNoteModifiedColumn = [NPDocumentPreference prefBooleanForType:@"Sidebar"
                                                                  withName:@"ShowNoteModifiedColumn"
                                                              defaultValue:YES
                                                    inManagedObjectContext:self.prefsContext];
    
    // we're still initing so call trigger observation methods ourselves
    [self showRecentNotesCategoryChanged];
    [self showNoCategoryChanged];
    [self showNoteCreatedColumnChanged];
    [self showNoteModifiedColumnChanged];
    
//    [self.notesController setCol]
//
//	[tableNotesController setColumns:[prefs prefStringValue:@"Sidebar" withName:@"NotesColumns" defaultValue:nil]];

    [NPDocumentPreference setPrefString:[self.notesController.tableView saveColumnsString]
                                forType:@"Sidebar"
                               withName:@"NotesColumns"
                 inManagedObjectContext:self.prefsContext];

    //    float notesWidth = rect.size.width;
    //
    //    if (notesWidth > 150) {
    //        [self.splitView setPosition:categoriesWidth + notesWidth + self.splitView.dividerThickness ofDividerAtIndex:1];
    ////        [self.splitView setPosition:categoriesWidth + notesWidth + self.splitView.dividerThickness ofDividerAtIndex:0];
    //    }
    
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
        //NSLog(@"category ID data: %@", data);
        @try {
            array = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                array = nil;
            }
        }
        
    }
    
    selectedObjects = [self.document managedObjectsFromIDURIArray:array];
    if (!selectedObjects) {
        selectedObjects = @[self.categoriesController.allNotesCategory];
    }
    
    [self selectObjects:selectedObjects inController:self.categoriesController];
    
//    if (selectedObjects) {
//        [self.categoriesController setSelectedObjects:selectedObjects];
//    } else {
//        [self.categoriesController setSelectedObjects:@[self.categoriesController.allNotesCategory]];
//    }

    // reset pref data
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
    
    // search style (1 found notes, 2 wrap around) -- disable this pref setting
    self.searchStyle = (1|2);
    //    [DocumentPreference prefIntegerForType:@"Find"
    //                                  withName:@"SearchStyle"
    //                              defaultValue:1
    //                    inManagedObjectContext:self.managedObjectContext];
    
    // search string
    self.searchString = [NPDocumentPreference prefStringForType:@"Find"
                                                     withName:@"SearchString"
                                                 defaultValue:@""
                                       inManagedObjectContext:self.prefsContext];
//    if ([self.searchString isEqualToString:@""]) {
//        self.searchString = nil;
//    }
    
    // search scope
    self.searchScope = [NPDocumentPreference prefIntegerForType:@"Find"
                                                     withName:@"SearchScope"
                                                 defaultValue:0
                                       inManagedObjectContext:self.prefsContext];
    
    // update our search field interface
    NSMenuItem *menuItem = [[self.searchField.cell searchMenuTemplate] itemWithTag:self.searchMode];
    [self updateSearchField:self.searchField withMenuItem:menuItem];
    if (self.searchString.length > 0) {
//        [self.searchScopeBarController.view hideAnimating:NO];
//    } else {
        [self filterNotes:self.searchString keepSelection:NO];
    }
    
    // Current notes ids
    data = [NPDocumentPreference prefBlobForType:@"Notes"
                                              withName:@"List"
                                          defaultValue:nil
                                inManagedObjectContext:self.prefsContext];
    
    if (data) {
        //NSLog(@"category ID data: %@", data);
        @try {
            array = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
                array = nil;
            }
        }
        
    }
    //    self.loadingText = YES;
    
    // flag needed to start recording history items
    self.preferencesInited = YES;
    
    // make sure to start with no selection
    self.notesController.selectedObjects = nil;
    
    BOOL result = NO;
    
    selectedObjects = [self.document managedObjectsFromIDURIArray:array];
    if (selectedObjects) {
        // try to reload saved selection
        result = [self selectNotes:selectedObjects scrollingToSelection:YES];
    }
    
    if (!result) {
        NSManagedObject *note = self.selectedNote;
        if (note) {
            // check if we have some note selected on load and tell History Page controller about it
            [self.pageController navigateForwardToObject:note];
        }
    }

}

#pragma mark -  events handling
- (void)noteSelectionChanged
{
    
    if (!self.preferencesInited) {
        return;
    }
    
    if (![self selectedNoteChanged]) {
        return;
    }
    
    [self.document willChangeValueForKey:@"selectedNote"];
    
    if (self.imageViewController) {
        [self.imageViewController cancelEdit];
    }
    
    if (!self.swipeNavigating) {
        
//        double delayInSeconds = .0;
//        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self updateNoteText:[self selectedNote]];
//        });
        
        //                    [self performSelector:@selector(updateNoteText:) withObject:lastSelectedNote afterDelay:0.25];
    }
    
    [self saveSelectionPreferences];

    [self.document didChangeValueForKey:@"selectedNote"];

}

- (void)categorySelectionChanged
{
    
    if (self.searchString.length > 0) {
        if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
            
            // if not Option key pressed reset the search string
            [self resetSearch];
            
            // this call will clean database
            [self filterNotes:self.searchString keepSelection:YES];
            
        }
    }
    
    if (self.preferencesInited) {
        [self saveSelectionPreferences];
    }
    
    [self updateSearchScopeBarForCategories:self.categoriesController.selectedObjects];

}

- (void)searchScopeChanged
{
    
    // trigger controller selection update only if needed
    if (self.categoriesController.searchScope != self.searchScope) {
        self.categoriesController.searchScope = self.searchScope;
    }
    
}

- (void)showNoteCreatedColumnChanged
{
    
    [self.notesController setNoteCreatedColumnVisible:self.showNoteCreatedColumn];
    
    [self saveSidebarPreferences];
    
}

- (void)showNoteModifiedColumnChanged
{
    
    [self.notesController setNoteModifiedColumnVisible:self.showNoteModifiedColumn];

    [self saveSidebarPreferences];

}

- (void)showRecentNotesCategoryChanged
{

    self.categoriesController.showRecentNotesCategory = self.showRecentNotesCategory;
    
    [self saveSidebarPreferences];

}

- (void)showNoCategoryChanged
{
    
    self.categoriesController.showNoCategory = self.showNoCategory;
    
    [self saveSidebarPreferences];

}

//- (void)aboutToUndo:(NSNotification *)notification
//{
//    
//    if (self.imageViewController) {
//        [self.imageViewController cancelEdit];
//    }
//    
//}

#pragma mark - Text handling

//- (void)setupNoteText
//{
//
//	// build a custom text system to handle the same text storage in different windows
//	// the text storage is the owner of the system
//	self.noteTextStorage = [[NSTextStorage alloc] initWithString:@""];
//	// init the layout manager
//	self.noteLayoutManager = [[NSLayoutManager alloc] init];
//	// we're the delegate of the layout manager, will be useful to get status messages
////	[self.noteLayoutManager setDelegate:self];
//	// add our layout to the text storage
//	[self.noteTextStorage addLayoutManager:self.noteLayoutManager];
//	// init and set up the text container
//	NSTextContainer *textContainer = [[NSTextContainer alloc] initWithContainerSize:NSMakeSize(LARGE_NUMBER_FOR_TEXT, LARGE_NUMBER_FOR_TEXT)];
//	[textContainer setWidthTracksTextView:YES];
//	[textContainer setHeightTracksTextView:NO];
//	// add container to layout
//	[self.noteLayoutManager addTextContainer:textContainer];
//    // get elements from IB text view
//    NSView *view = self.noteText.superview;
//    while (![view isKindOfClass:[NSScrollView class]]) {
//        view = view.superview;
//    }
//    NSScrollView *noteScrollView = (NSScrollView *)view;
//    
//	// init and set up the text view with the text container
//	NPTextView *noteText = [[NPTextView alloc] initWithFrame:[noteScrollView frame] textContainer:textContainer];
//    
//    // use the bindings set in IB
//    for (NSString *binding in self.noteText.exposedBindings) {
//        NSDictionary *infoForBinding = [self.noteText infoForBinding:binding];
//        if (infoForBinding) {
//            [noteText bind:binding
//                  toObject:infoForBinding[NSObservedObjectKey]
//               withKeyPath:infoForBinding[NSObservedKeyPathKey]
//                   options:infoForBinding[NSOptionsKey]];
//        }
//    }
//    
//	[noteText setMaxSize:NSMakeSize(LARGE_NUMBER_FOR_TEXT, LARGE_NUMBER_FOR_TEXT)];
//    [noteText setSelectable:self.noteText.isSelectable];
//    [noteText setEditable:self.noteText.isEditable];
//    [noteText setRichText:self.noteText.isRichText];
//    [noteText setImportsGraphics:self.noteText.importsGraphics];
//    [noteText setUsesFontPanel:self.noteText.usesFontPanel];
//    [noteText setUsesRuler:self.noteText.usesRuler];
//    [noteText setAllowsUndo:self.noteText.allowsUndo];
//	[noteText setUsesFindPanel:self.noteText.usesFindPanel];
//	[noteText setUsesFindBar:self.noteText.usesFindBar];
//	[noteText setHorizontallyResizable:self.noteText.isHorizontallyResizable];
//	[noteText setVerticallyResizable:self.noteText.isVerticallyResizable];
//	[noteText setAutoresizingMask:self.noteText.autoresizingMask];
//	[noteText setDelegate:self];
//	
//	// give a margin of 5 pixels to the note text field
//	[noteText setTextContainerInset:NSMakeSize(5, 8)];
//    
////	// bind the visibility of the view to a property
////	[noteText bind:NSHiddenBinding
////		  toObject:self
////	   withKeyPath:@"noteTextHidden"
////		   options:[NSDictionary dictionaryWithObject:[NSNumber numberWithBool:YES]
////											   forKey:NSRaisesForNotApplicableKeysBindingOption]];
//	
//	// got this scrollview from the nib, let's replace its content with our newly created text system
//	[noteScrollView setDocumentView:noteText];
//    self.noteText = noteText;
//    
//    // try enable Zoom
//    noteScrollView.allowsMagnification = YES;
//		
//}

#pragma mark - Interface handling

//- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width
//{
//    
//    if (width < 125.0) {
//        dateFormatter.dateStyle = NSDateFormatterShortStyle;
//    } else if (width < 140.0) {
//        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
//    } else if (width < 195.0) {
//        dateFormatter.dateStyle = NSDateFormatterLongStyle;
//    } else {
//        dateFormatter.dateStyle = NSDateFormatterFullStyle;
//    }
//    
//}

- (void)updateNoteText:(NSManagedObject *)note
{
    
    [self updateNoteMessage];
    
    if (note) {
        if (!self.swipeNavigating) {
            BOOL navigate = NO;
            if (self.pageController.arrangedObjects.count == 0) {
                navigate = YES;
            } else if (self.pageController.arrangedObjects[self.pageController.selectedIndex] != note) {
                navigate = YES;
            } else {
                NSLog(@"Note '%@' already in History", [(NPNote *)note noteTitle]);
            }
            
            if (navigate) {
                [self.pageController navigateForwardToObject:note];
            }
            
//            if (self.pageController.arrangedObjects.count == 0 || self.pageController.arrangedObjects[self.pageController.selectedIndex] != note) {
//                [self.pageController navigateForwardToObject:note];
//            } else {
//                NSLog(@"Note %@ already in History", note);
//            }
        }
        
        // try to get a subwindows that holds the note we're about to edit
//        id<NPNoteDataProvider> provider = [self.document noteDataProviderMatchingProvider:self];
        
//        NSLayoutManager *layoutManager = self.noteText.layoutManager;
//        NSTextStorage *textStorage = self.noteText.textStorage;
//        NSTextContainer *textContainer = self.noteText.textContainer;
//        
//        if (provider) {
//            [textStorage removeLayoutManager:layoutManager];
//            [layoutManager replaceTextStorage:provider.noteText.textStorage];
//            [layoutManager addTextContainer:textContainer];
////            [[self.noteText layoutManager] replaceTextStorage:provider.noteText.textStorage];
//        } else {
//            // put selection cursor at top, this also prevents a range error when trying to assign attributes to newly created note
//            [textStorage removeLayoutManager:layoutManager];
//            NSTextStorage *newTextStorage = [[NSTextStorage alloc] initWithString:@""];
//            [layoutManager replaceTextStorage:newTextStorage];
////            [layoutManager addTextContainer:textContainer];
////            self.noteTextStorage = [[NSTextStorage alloc] initWithString:@""];
//            [self.noteText setSelectedRange:NSMakeRange(0, 0)];
////            [[self.noteText layoutManager] replaceTextStorage:[NSTextStorage new]];
//        }

//        NoteWindowController *noteWindowController = [self noteWindowControllerForNoteID:currentNoteID
        
    }
    
    double delayInSeconds = 0.1;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        
//        [self.document willChangeValueForKey:@"selectedNote"];
        [self.document updateNoteInfoForNotes:self.selectedNotes
                                 withProvider:self];
        [self updateSelectionInNote:(NPNote *)note];
//        [self.document didChangeValueForKey:@"selectedNote"];
        
    });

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
        
        if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
            // not a valid range, let's look for a proper one
            
            // the string to search - get it from database
            NSString *sourceString = note.noteText;
            NSUInteger textLength = [sourceString length];
            matchedRange = [self findString:self.searchString
                                   inString:sourceString
                                      range:NSMakeRange(0, textLength)
                             backwardSearch:NO];

        }
        
    } else {
        
//        // hide scope bar if visible
//        [self handleScopeBarWithRange:NSNotFoundRange];
        
        matchedRange = note.selectedRange;
        
//        if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
//            NSInteger textLength = self.noteText.string.length;
//            if (textLength >= matchedRange.location + matchedRange.length) {
//                // valid range
//                // double check
//                if (note == [self selectedNote]) {
//                    [self selectRange:note.selectedRange hilite:NO];
//                }
//            }
//        }
        
    }
    
    // this will also take care to select and hilite appropriately the passed range
    [self handleScopeBarWithRange:matchedRange];

}

- (void)updateNoteMessage
{
    
	// the message to display and if it's required
	
	BOOL displayMessage = NO;
	NSString *message = nil;
    NSInteger noteSelectionCount = self.notesController.selectedObjects.count;
    
	if (noteSelectionCount > 1) {
		
		// more than 1 note selected requires message display
		displayMessage = YES;
		[self.messageView setFont:[NSFont boldSystemFontOfSize:18]];
        [self.messageView.cell setBackgroundStyle:NSBackgroundStyleRaised];
		message = [NSString stringWithFormat:NSLocalizedString(@"%d notes selected", @"Notes Selected Message"), noteSelectionCount];
		
	} else if (noteSelectionCount == 0) {
		
		// no note selected requires message display
		displayMessage = YES;
		[self.messageView setFont:[NSFont boldSystemFontOfSize:18]];
        [self.messageView.cell setBackgroundStyle:NSBackgroundStyleRaised];
		message = [NSString stringWithFormat:NSLocalizedString(@"no note selected", @"No Note Selected Message"), noteSelectionCount];
		
	}
    
//	if (!displayMessage) {
//		if ([[mDB notes] recordCount] == 0 && ![self isNoteFirstResponder] && [[noteText string] isEqualToString:@""]) {
//			
//			// empty note on empty DB requires message display
//			displayMessage = YES;
//			[messageView setFont:[NSFont systemFontOfSize:18]];
//            [messageView.cell setBackgroundStyle:NSBackgroundStyleLight];
//			message = NSLocalizedString(@"Type or paste a new note here", @"Type Your Note Message");
//			
//		}
//	}
	
	if (message && ![self.messageOnNote isEqualToString:message]) {
		// this will trigger KVO for updating related interface
		self.messageOnNote = message;
	}
	
    //	if (shouldDisplayMessageOnNote != displayMessage) {
    // this will trigger KVO for updating related interface
    self.shouldDisplayMessageOnNote = displayMessage;
    //	}
	
}

- (void)selectRange:(NSRange)range hilite:(BOOL)hilite
{

    // Show a match in the note text view
//    if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
//        @try {
//            NSInteger textLength = self.noteText.string.length;
//            if (textLength < matchedRange.location | textLength < matchedRange.location + matchedRange.length) {
//                // invaild range
//                return;
//            }
//            [self.noteText setSelectedRange:matchedRange];
//            [self.noteText scrollRangeToVisible:matchedRange];
//            [self.noteText showFindIndicatorForRange:matchedRange];
//        }
//        @catch (NSException *e) {
//            // do nothing, ignore
//        }
//    }

//	if (self.loadingText) {
//		// there's text being loaded
//		// defer selection to the layout manager delegate
//		self.rangeToSelect = matchedRange;
//	} else {
		// Show a match in the note text view
		if (!NSEqualRanges(range, NSNotFoundRange)) {
			@try {
                NSInteger textLength = self.noteText.string.length;
				if (textLength < range.location + range.length) {
					// invaild range
					return;
				}
//                NSString *rangeString = NSStringFromRange(matchedRange);
				self.noteText.selectedRange = range;
//                [self scrollToRangeAndHilite:rangeString];
//                [self performSelector:@selector(scrollToRangeAndHilite:) withObject:rangeString afterDelay:0.1];
				[self.noteText scrollRangeToVisible:range];
//                [self performSelector:@selector(hiliteRange:) withObject:rangeString afterDelay:0.1];
                if (hilite) {
                    [self.noteText showFindIndicatorForRange:range];
                }
				
			}
			@catch (NSException *e) {
				// do nothing, ignore
			}
		}
//	}
	
}

//- (void)scrollToRangeAndHilite:(NSValue *)rangeValue
//{
//    
//    NSRange range = [rangeValue rangeValue]; //NSRangeFromString(rangeString);
//    
//    [self.noteText scrollRangeToVisible:range];
//    
//    [self.noteText showFindIndicatorForRange:range];
//    
//}
//
//- (void)hiliteRange:(NSValue *)rangeValue
//{
//    
//    NSRange range = [rangeValue rangeValue];
//    
//    [self.noteText showFindIndicatorForRange:range];
//    
//}

- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem
{
    
    // update the check marks on menu
    [[menuItem.menu itemWithTag:(self.searchMode == searchModeEasy ? searchModeRegex : searchModeEasy)] setState:NSOffState];
    [menuItem setState:NSOnState];
    
    [self.searchField.cell setPlaceholderString:[menuItem title]];
    
}

- (void)updateSearchScopeBarForCategories:(NSArray *)categories
{
	
    [self.searchScopeBarController updateSearchScopeBarForCategories:categories];
    
}

- (void)handleScopeBarWithRange:(NSRange)matchedRange
{
    
    if (self.searchString.length > 0) {
        // We are searching for a string
        if ([self.searchScopeBarController scopeBarHidden] && !self.animating) {
            // set the animating flag
            self.animating = YES;
            
            // pass the range as context to the animation, so we can hilite the match after it is performed
            [self.searchScopeBarController.view toggleWithCompletionHandler:^{
                
                double delayInSeconds = 0.1;
                dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
                dispatch_after(popTime, dispatch_get_main_queue(), ^(void){

                    [self selectRange:matchedRange hilite:YES];
                    self.animating = NO;

                });

//                [self selectRange:matchedRange hilite:YES];
                
                // rather complex mechanism to allow for searchScope persistence within same note searches
                // make sure here the controller is in sync with our property
//                if (self.categoriesController.searchScope != self.searchScope) {
//                    self.categoriesController.searchScope = self.searchScope;
//                }
                
//                self.animating = NO;
                
            }];
        } else {
            [self selectRange:matchedRange hilite:YES];
        }
        
    } else if (![self.searchScopeBarController scopeBarHidden] && !self.animating) {
        // need to hide the scope bar
        
        // rather complex mechanism to allow for searchScope persistence within same note searches
        // make sure here the controller scope is set to default one since we're hiding the search bar
//        if (self.categoriesController.searchScope != 0) {
//            self.categoriesController.searchScope = 0;
//        }
        
        // set the animating flag
        self.animating = YES;
        // pass the range as context to the animation, so we can hilite the match after it is performed
        [self.searchScopeBarController.view toggleWithCompletionHandler:^{
            [self selectRange:matchedRange hilite:NO];
            self.animating = NO;
        }];
        
    } else {
        
        // still need to select the passed range, do it with some delay
        double delayInSeconds = 0.1;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self selectRange:matchedRange hilite:NO];
        });

    }

}

- (void)handleRulerUnitsChange:(NSNotification *)aNotification
{
	
	// the prefs window will notify us for ruler units change
	[[[self.noteText enclosingScrollView] horizontalRulerView] setMeasurementUnits:[[aNotification userInfo] objectForKey:kRulerUnitsKey]];
	
}

- (void)setLock:(BOOL)value
{

	// Update interface
	NSToolbarItem *lockTool = [[self.window toolbar] itemForIdentifier:kLockToolIdentifier];
	if (lockTool) {
		if (value) {
			[lockTool setImage:[NSImage imageNamed:@"Locked"]];
			[lockTool setLabel:NSLocalizedString(@"Notes Protected", @"Notes Protected")];
		} else {
			[lockTool setImage:[NSImage imageNamed:@"Unlocked"]];
			[lockTool setLabel:NSLocalizedString(@"Protect Notes", @"Protect Notes")];
		}
	}
    
}

#pragma mark Interface Validation

#pragma mark Menu Delegate
// we're the delegate of the history menu

//- (void)menuWillOpen:(NSMenu *)menu
//{
//
//    NSLog(@"menu will open: %@", menu);
//
//    // weird delegate mechanism broken, only willOpen and needsUpdate get called
////    [[[self mainWindowController] pageController] buildMenu:menu];
//
//}

//- (void)menuNeedsUpdate:(NSMenu *)menu
//{
//    
//    NSLog(@"menu needs update: %@", menu);
//    
//    if (menu.title) {
//        
//        // weird delegate mechanism broken, only willOpen and needsUpdate get called
//        [[self pageController] buildMenu:menu];
//        
//    }
//    
//}

// the following calls are broken in Xcode 5
- (NSInteger)numberOfItemsInMenu:(NSMenu *)menu
{

    // get the needed info from the page controller
	return [[self pageController] numberOfItemsInHistoryMenu:menu];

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

	// update the passed menu, get the needed info from the history controller
	[[self pageController] menu:menu
                                            updateItem:item
                                               atIndex:index
                                          shouldCancel:NO];

	return YES;
	
}


#pragma mark - Menu handling

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    
    if (menuItem.action == @selector(exportSelectedNotes:)) {
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(exportFoundNotes:)) {
        return self.hasAvailableNotes;
    }
    
    if (menuItem.action == @selector(duplicateSelectedNotes:)) {
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(renameNote:)) {
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(openSelectedNotesInSeparateWindow:)) {
        return self.isNoteSelected;
    }
    
    if (menuItem.action == @selector(deleteSelection:)) {
        return self.isNoteSelected;
    }
    
    
    if ([menuItem action] == @selector(navigate:)) {
        return [self.pageController validateUserInterfaceItem:menuItem];
    }
    
    if ([menuItem action] == @selector(toggleShowRecentNotesCategory:)) {
        menuItem.state = self.showRecentNotesCategory;
    }

    if ([menuItem action] == @selector(toggleShowNoCategory:)) {
        menuItem.state = self.showNoCategory;
    }
    
    if ([menuItem action] == @selector(toggleShowNoteCreatedColumn:)) {
        menuItem.state = self.showNoteCreatedColumn;
    }
    
    if ([menuItem action] == @selector(toggleShowNoteModifiedColumn:)) {
        menuItem.state = self.showNoteModifiedColumn;
    }
    
    // handle lists visibility
	if ([menuItem action] == @selector(toggleLists:)) {
		
		[menuItem setTitle:[self.splitView isSubviewCollapsed:self.splitView.subviews[0]] ?
		 NSLocalizedString(@"Show Sidebar", @"Show Sidebar Title") :
		 NSLocalizedString(@"Hide Sidebar", @"Hide Sidebar Title")];
		
        //		return YES;
		
	}

    // handle notes sort
	if ([menuItem action] == @selector(setNotesSortDescriptors:)) {
		
		NSString *notesSortColumnIdentifier = [[[self.notesController sortDescriptors] objectAtIndex:0] key];
		NSInteger tag = 0;
		if ([notesSortColumnIdentifier isEqualToString:@"noteCreated"]) {
			tag = 1;
		} else if ([notesSortColumnIdentifier isEqualToString:@"noteModified"]) {
			tag = 2;
		}
		
		[menuItem setState:([menuItem tag] == tag ? NSOnState : NSOffState)];
		
        //		return YES;
		
	}

    return YES;
    
}

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
	
    BOOL focusOnNoteText = (self.window.firstResponder == self.noteText);
    
	if ([[theItem itemIdentifier] isEqualToString:kDefaultStyleToolIdentifier]) {
		return focusOnNoteText;
	}
	
	if ([[theItem itemIdentifier] isEqualToString:kTextSizeToolIdentifier]) {
		return focusOnNoteText;
	}
	
    // never called here since we're not his target
//	if ([[theItem itemIdentifier] isEqualToString:kSpellCheckToolIdentifier]) {
//		return focusOnNoteText;
//	}
	
	return YES;
	
}

#pragma mark - document events handling
- (void)documentClosing
{
    
    // take care to reset searchScope appropriately
    if ([self.searchScopeBarController scopeBarHidden]) {
        // set underlying variable to avoid KVO trigger
        _searchScope = 0;
    }
    
    [self savePreferences];
    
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

//- (void)removeNotes:(NSArray *)notesToRemove delete:(BOOL)delete
//{
//
//    [self.notesController deleteSelection:self];
//    
////    [self.notesController removeObjects:notesToRemove];
////    
////    if (delete) {
////        [self.document deleteNotes:notesToRemove];
////    }
//    
//}

// public

- (NPDocument *)document
{
    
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

- (void)resetSearch{
    
    self.searchString = @"";
    self.searchScope = 0;
    
    [self saveSearchPreferences];
    
}

- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection
{
    
    // clear the new notes array
//    [self.notesToIncludeInFilter removeAllObjects];
    
    // remove all empty notes
//    [self.document cleanNotesDatabase];
    
//    // reset the filter
//    NSPredicate *filterPredicate = nil;
//
//    if (findString.length > 0) {
//        if (self.searchMode == searchModeEasy) {
//            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText CONTAINS[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];
////            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText CONTAINS[cd] %@) OR (selFlag = TRUE)", findString];
//        } else {
//            
//            NSError *regexError = nil;
//            if (![NPGlobalConstants regexValid:findString error:&regexError]) {
//                NSLog(@"Regex Error: %@", regexError.localizedDescription);
//                NSBeep();
//                return;
//            }
//            
//            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText MATCHES[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];
////            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText MATCHES[cd] %@) OR (selFlag = TRUE)", findString];
//            
//        }
//    }
//    
//    // needed to remember current selection (one would think NSArrayController takes care of this, but seems it does not when filtering, only when changing contents - which really seems odd)
//    NSArray *selectedNotes = self.notesController.selectedObjects;
//    
//    // set the new filter
//    self.notesController.filterPredicate = filterPredicate;
    
    // rather complex mechanism to allow for searchScope persistence within same note searches
    if (findString.length > 0) {
        // some string to search, make sure the controller's searchScope is in sync with our property
        if (self.categoriesController.searchScope != self.searchScope) {
            self.categoriesController.searchScope = self.searchScope;
        }
    } else {
        // no string to search, make sure here the controller scope is set to default
        if (self.categoriesController.searchScope != 0) {
            self.categoriesController.searchScope = 0;
        }
    }

    [self.notesController filterNotes:findString
                           searchMode:self.searchMode
                        keepSelection:keepSelection];
    
    if ([self.notesController.arrangedObjects count] > 0) {
        // something found, do nothing seems right
        
//        double delayInSeconds = 0.1;
//        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//            // trigger selection change
////            [self noteSelectionChanged];
////            [self findStringInNote:[self selectedNote]];
//        });
        
    } else {

        // take care here of case when filter doesn't yield any result since this will fail to trigger tableview selectionDidChange
        [self updateNoteMessage];

    }
        
}

- (NSRange)findString:(NSString *)findString inString:(NSString *)sourceString range:(NSRange)rangeToMatch backwardSearch:(BOOL)backwardSearch
{
    
	// this method searches for next occurrence of a string into another string range, moving backward if desired
	
	// let's start with an invalid range
	NSRange matchedRange = NSNotFoundRange;
    
    if (!sourceString || !findString) {
        // invalid strings
        return matchedRange;
        
    }
    
	if (self.searchMode == 1) {
		// simple search
		
		// split the search in a words array
		NSArray *wordsArray = [findString componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
		
		if ([wordsArray count] > 0) {
			
			NSRange testRange = NSNotFoundRange;
            
            @try {
                for (NSString *word in wordsArray) {
                    
                    // search for each of the words in the array
                    testRange = [sourceString rangeOfString:word
                                                    options:(NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch | (backwardSearch ? NSBackwardsSearch : 0))
                                                      range:rangeToMatch];
                    
                    if (!NSEqualRanges(testRange, NSNotFoundRange)) {
                        // if we have a valid range
                        if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
                            // if we have no valid range in store
                            matchedRange = testRange;
                        } else if (backwardSearch ? testRange.location > matchedRange.location : testRange.location < matchedRange.location) {
                            // if test range is more appropriate store it
                            matchedRange = testRange;
                        }
                    }
                    
                }

            }
            @catch (NSException *exception) {
                
                NSLog(@"Range Error in Find String %@", exception);
                
            }
            
		}
		
	} else {
		// regex search
		
        NSError * __autoreleasing error = nil;
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:findString
                                                                               options:NSRegularExpressionCaseInsensitive
                                                                                 error:&error];
        
        if (error) {
            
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
                
                result = [result resultByAdjustingRangesWithOffset:rangeToMatch.location];
                matchedRange = result.range;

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
	
	NSRange matchedRange = NSNotFoundRange; // here we will store the result
    NSInteger currentNoteIndex = self.notesController.selectionIndex;
    
	if ([NPGlobalConstants indexValid:currentNoteIndex inArray:self.notesController.arrangedObjects]) {
        
		// flag to avoid redundant finds when note selection changes
		self.searchInProgress = YES;
		
		// vars to shrink the range
		NSInteger loc, len;
		
		// the string to search - start with current note
		NSString *sourceString = [self noteForRow:currentNoteIndex].noteText; // [self.noteText string];
		NSUInteger textLength = [sourceString length];
		
		if (upStart) {
			//  look up entire text
			loc = 0;
			len = textLength;
		} else {
			//  look only in the remaining portion
			NSRange selectedRange = [self.noteText selectedRange];
			loc = (backwardSearch ? 0 : selectedRange.location + selectedRange.length + 1);
			len = (backwardSearch ? selectedRange.location - 1 : textLength - loc);
		}
		
		if ((loc >= textLength) || (len <= 0)) {
			// invalid range
			matchedRange = NSNotFoundRange;
			
		} else {
			
			matchedRange = [self findString:findString
									   inString:sourceString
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
                    
					NSInteger startIndex = currentNoteIndex;
					NSInteger index = 0;
					BOOL turnAround = NO;
					for (NSUInteger i = 1; i < count; i++) {
						// check if we're at the bottom of the list
						index = (backwardSearch ? startIndex - i : startIndex + i);
						if (backwardSearch ? (index < 0) : (index == count)) {
							if (wrapAround) {
								//  let's start over
								startIndex = (backwardSearch ? count - currentNoteIndex : currentNoteIndex - count);
								index = (backwardSearch ? startIndex - i : startIndex + i);
								turnAround = YES;
							} else {
								break;
							}
						} else if (index == currentNoteIndex) {
							//  we're back where we started
							break;
						}
						
						// the string to search - get it from database
						sourceString = [self noteForRow:index].noteText;
						textLength = [sourceString length];
						matchedRange = [self findString:findString
												   inString:sourceString
														  range:NSMakeRange(0, textLength)
												 backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
							//  well, some match found - let's select that row
							self.notesController.selectionIndex = index;
							if (turnAround) {
								[self.turnaroundView setFlipped:(backwardSearch ? YES : NO)];
								[self.turnaroundView flashWithCompletionHandler:nil];
							}
							break;
						}
						
					}
				}
			}
			
			if (NSEqualRanges(matchedRange, NSNotFoundRange)) {
				// still not found after all
				if (wrapAround) {
					if ((backwardSearch ? loc == 0 : loc > 0)) {
						//  let's give it a last round in the current note
						sourceString = [self.noteText string];
						textLength = [sourceString length];
						
						matchedRange = [self findString:findString
												   inString:sourceString
														  range:NSMakeRange(0, textLength)
												 backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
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
				// make we get heard
				NSBeep();
			}
		} else {
			// put the matched string in the find pasteboard - Apple likes it
			NSPasteboard *findPasteboard = [NSPasteboard pasteboardWithName:NSFindPboard];
			[findPasteboard declareTypes:[NSArray arrayWithObject:NSStringPboardType] owner:nil];
			NSString *foundString = @"";
			@try {
				foundString = [sourceString substringWithRange:matchedRange];
			}
			@catch (NSException *e) {
				// do nothing, ignore
			}
			@finally {
				[findPasteboard setString:foundString forType:NSStringPboardType];
			}
		}
		
	}
	
    if (currentNoteIndex == self.notesController.selectionIndex) {
        // note not changed, update the scope bar interface
        [self handleScopeBarWithRange:matchedRange];
    } else {
        self.storedMatchedRange = matchedRange;
    }
//    [self selectRange:matchedRange hilite:YES];
	
	// free the flag to trigger searches
	self.searchInProgress = NO;
	
}

//- (void)setSearchMode:(NSInteger)searchMode
//{
//    
//    NSDictionary *optionsDictionary = @{NSAlwaysPresentsApplicationModalAlertsBindingOption: @(NO),
//                                        NSRaisesForNotApplicableKeysBindingOption : @(YES),
//                                        NSValidatesImmediatelyBindingOption : @(YES),
//                                        NSDisplayNameBindingOption : @"Easy Search",
//                                        NSPredicateFormatBindingOption : @"note contains[cd] $value"};
//    
//    [self.searchField bind:NSPredicateBinding
//                  toObject:self.notesController
//               withKeyPath:NSFilterPredicateBinding
//                   options:optionsDictionary];
//    
//    _searchMode = searchMode;
//    
//}

#pragma mark - Edit Handling
- (BOOL)endEditing
{
    
    return ([self.notesController commitEditing] && [self.categoriesController commitEditing]);
    
}

#pragma mark - Categories handling

- (void)addCategory
{
	
	//[self endEditing];
	if (![self endEditing]) {
		return;
	}
	
    [self.categoriesController newCategoryEditingName:YES];
	
}

- (NSArray *)selectedCategories
{
    
    return self.categoriesController.selectedObjects;
    
}

- (NSArray *)selectedCategoryIDs
{
    
    return [self selectedURIsInController:self.categoriesController];
    
}

- (BOOL)selectCategories:(NSArray *)categories scrollingToSelection:(BOOL)scrollToSelection
{

//    NSArray *arrangedObjects = self.categoriesController.arrangedObjects;
//    BOOL objectsAvailable = [arrangedObjects containsObjects:categories];
//    
//    if (objectsAvailable) {
//        // controller may abort the selection change
//        objectsAvailable = [self.categoriesController setSelectedObjects:categories];
//    }
    
    
    
//    BOOL objectsAvailable = [self selectObjects:categories inController:self.categoriesController];
//    
//    if (objectsAvailable && scrollToSelection) {
//        // caller wants the selection to be visible in table
//        [self.categoriesController.tableView scrollRowToVisible:self.categoriesTable.selectedRow];
//    }
    
    return [self.categoriesController selectObjects:categories scrollingToSelection:scrollToSelection];
    
}

#pragma mark - Notes handling

// private

- (NPNote *)noteForRow:(NSInteger)row
{
    
    NPNote *note = nil;
    
    if ([NPGlobalConstants indexValid:row inArray:self.notesController.arrangedObjects]) {
        
        note = self.notesController.arrangedObjects[row];
        
    }
    
    return note;
    
}

- (void)addEmptyNote:(BOOL)selectRow editNoteName:(BOOL)editName
{
    
	// make sure we can end any editing in progress
    if (![self endEditing]) {
		return;
	}
    
//    NSMutableArray *selectedCategories = [self.categoriesController.selectedObjects mutableCopy];
//    // make sure to remove virtual all notes category from the array passed to the Note creator
//    [selectedCategories removeObject:self.categoriesController.allNotesCategory];
//    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
//    // create the new note
//    Note *newNote = [Note newNoteInManagedObjectContext:self.managedObjectContext
//                                               withName:nil
//                                          forCategories:[NSSet setWithArray:selectedCategories]];
//  
//    if (self.searchString.length > 0) {
//        // flag it as wanted in selections
//        //    newNote.selFlag = @(YES);
//        [self.notesToIncludeInFilter addObject:newNote];
//    }
//
//    // add it to the controller
//    [self.notesController addObject:newNote];
//    
//    // add it also to our virtual all notes category
//    [self.categoriesController.allNotesCategory addNotesObject:newNote];
 
    [self.notesController newNoteEditingName:YES];
    
//    if (self.searchString.length > 0) {
//        // flag it as wanted in selections
//        [self.notesToIncludeInFilter addObject:newNote];
//    }
    
    
    // Set the default text style
//    [self.noteText setSelectedRange:NSMakeRange(0, 0)];
//    [self.noteText setTypingAttributes:self.defaultStringAttributes];
    
}

- (void)duplicateNotesAtIndexes:(NSIndexSet *)notesIndexes
{
	
	if (!notesIndexes) {
		return;
	}
	
	// get an array of selected items
	NSArray *selectedNotes = [[self.notesController arrangedObjects] objectsAtIndexes:notesIndexes];
	
    
//    [self.managedObjectContext.undoManager beginUndoGrouping];
//    [self.managedObjectContext.undoManager setActionName:actionName];
    
	// call the document method
	[self.document addNotes:selectedNotes
             intoCategories:[self.categoriesController selectedObjects]
          completionHandler:^(NSArray *addedNotes) {
              
              [self.notesController setSelectedObjects:addedNotes];
              
              NSString *actionName;
              if (notesIndexes.count == 1) {
                  actionName = NSLocalizedString(@"Duplicate Note", @"Duplicate Note Undo");
              } else {
                  actionName = NSLocalizedString(@"Duplicate Notes", @"Duplicate Notes Undo");
              }
              [self.managedObjectContext.undoManager setActionName:actionName];
//[self.managedObjectContext.undoManager endUndoGrouping];
              
          }];
	
}

// public

- (BOOL)hasAvailableNotes
{
    
	// if at least 1 note is available, useful for fine tuning menus in bindings
    return ([self.notesController.arrangedObjects count] > 0);
    
}

- (BOOL)hasAvailableNotesAndCategorySelected
{
    
    // if we have at least 1 note and selected some category, useful for fine tuning menus in bindings
	return [self hasAvailableNotes] && [self.categoriesController categorySelected];

}

- (BOOL)isNoteClicked
{
	
	// the clicked note, useful for fine tuning menus in bindings
	return [self.notesController clickedRow] != -1;
	
}

- (BOOL)isNoteClickedAndCategorySelected
{
	
	// if we have clicked some note and selected some category, useful for fine tuning menus in bindings
	return [self isNoteClicked] && [self.categoriesController categorySelected];
	
}

- (BOOL)isNoteSelected
{
    
	// the selected note, useful for fine tuning menus in bindings
    return (self.notesController.selectionIndexes.count > 0);
    
}

- (NSArray *)selectedNotes  // also required by Note Data Provider protocol

{
    
    return self.notesController.selectedObjects;
    
}

- (NSArray *)selectedNoteIDs
{
    
    return [self selectedURIsInController:self.notesController];
    
}


- (BOOL)selectedNoteChanged
{
    
    static id lastSelectedNote = nil;
    
    id selectedNote = nil;
    NSArray *notes = self.notesController.selectedObjects;
    if (notes.count == 1) {
        selectedNote = notes[0];
    }
    
    if (lastSelectedNote == selectedNote) {
        return NO;
    }
    
    lastSelectedNote = selectedNote;
    
    return YES;

}

- (NPNote *)selectedNote
{
    
    NPNote *note = nil;
    
    NSArray *notes = self.notesController.selectedObjects;
    if (notes.count == 1) {
        note = notes[0];
    }
    
    return note;
    
}

- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection
{

    BOOL success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
    
    if (!success && self.searchString.length > 0) {
        // try to locate the wanted notes removing the search filter
        self.searchString = @"";
        [self filterNotes:self.searchString keepSelection:NO];
        success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
    }
    
    if (!success && self.categoriesController.selectionIndex != 0) {
        // try to locate the wanted notes in All Notes virtual category
        if ([self.categoriesController setSelectionIndex:0]) {
            // controller did allow selection change, try again
            success = [self.notesController selectObjects:notes scrollingToSelection:scrollToSelection];
        }
    }

    return success;
    
}

#pragma mark - Note Data provider

- (NSView *)printView
{
    	
    // CREATE THE PRINT VIEW
    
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
	
    // ADD THE TEXT

    NSUInteger notesCount = self.notesController.selectedObjects.count;
    
    if (notesCount > 1) {
        
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] init];
        
        for (NPNote *note in self.notesController.selectedObjects) {
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyle setAlignment:NSCenterTextAlignment];
            NSAttributedString *titleString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n\n", note.noteTitle]
                                                                              attributes:@{NSParagraphStyleAttributeName : paragraphStyle,
                                                          NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)}];
            [attributedString appendAttributedString:titleString];
            [attributedString appendAttributedString:note.attributedString];
            [attributedString appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n"]];
        }
    
        [[printView textStorage] setAttributedString:attributedString];
        
    } else {
        
        // load the text storage into the print view
        [[printView textStorage] setAttributedString:self.noteText.textStorage];
        
    }

    // Resize the print view to fit the added text
    // (Is this done automatically?)
    //    [printView sizeToFit];
    
    return printView;

}

- (BOOL)noteDirty
{
    
    return self.document.hasUnautosavedChanges;
    
}

- (NPNote *)noteItem
{
    
    return [self selectedNote];
    
}

#pragma mark - Windows handling

- (void)openNoteWindowsForNotes:(NSArray *)notes
{
	
    [self.document openNoteWindowsForNotes:notes];
    
}

#pragma mark - Window delegate

- (void)windowDidBecomeMain:(NSNotification *)notification
{
    
    [self.document noteDataProviderDidBecomeMain:self];
    
}

- (void)windowDidResignMain:(NSNotification *)notification
{
    
    [self.document noteDataProviderDidResignMain:self];

}

- (void)windowDidResignKey:(NSNotification *)notification
{
		
    self.categoriesController.notesToCheckIfContained = nil;
	
}

- (void)windowDidEndLiveResize:(NSNotification *)notification
{
    
    // the window frame
    [self saveWindowFramePreferences];

}

- (void)windowDidMove:(NSNotification *)notification
{
    
    // the window frame
    [self saveWindowFramePreferences];
    
}

// NPMainWindowDelegate
- (void)optionKeyChanged:(BOOL)pressed
{
	
	// enable or disable the hilight categories feature
    if (pressed) {
        self.categoriesController.notesToCheckIfContained = self.notesController.selectedObjects;
    } else {
        self.categoriesController.notesToCheckIfContained = nil;
    }
    
}

- (NSUndoManager *)windowWillReturnUndoManager:(NSWindow *)window
{
    
    if (self.noteText.imageViewController.popoverVisible) {
        return self.noteText.imageViewController.undoManager;
    }
    
    return self.managedObjectContext.undoManager;
    
}

#pragma mark - Application delegate
//- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender
//{
//    
//    self.document.appTerminating = YES;
//    
//    return NSTerminateNow;
//    
//}

#pragma mark - Toolbar delegate
- (void)toolbarWillAddItem:(NSNotification *)notification
{
    
	NSToolbarItem *item = [[notification userInfo] objectForKey:@"item"];
	if ([[item itemIdentifier] isEqualToString:kHistoryToolIdentifier]) {
		[self.pageController setUpMenuForItem:item];
	}
    
	if ([[item itemIdentifier] isEqualToString:kLockToolIdentifier]) {
		if (self.document.requirePassword) {
			[item setImage:[NSImage imageNamed:@"Locked"]];
			[item setLabel:NSLocalizedString(@"Notes Protected", @"Notes Protected")];
		} else {
			[item setImage:[NSImage imageNamed:@"Unlocked"]];
			[item setLabel:NSLocalizedString(@"Protect Notes", @"Protect Notes")];
		}
	}
	
}

#pragma mark - Split View delegate

- (NSRect)splitView:(NSSplitView *)splitView additionalEffectiveRectOfDividerAtIndex:(NSInteger)dividerIndex
{
	
	// will return the splitter handle at the bottom of the list
	if ([[[splitView subviews] objectAtIndex:0] isHidden]) {
		return NSZeroRect;
	}
	
	NSRect splitRect, subViewRect;
	CGFloat x, y;
	
	subViewRect = [[[splitView subviews] objectAtIndex:dividerIndex] frame];
	
	x = subViewRect.size.width - 15.00;
	y = subViewRect.size.height - 23;
	
	splitRect = NSMakeRect(x, y, 15.00, 23.00);
	
	return splitRect;
	
}

- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview
{
	
//	if (subview == self.splitView.subviews[1]) {
//		// can't collapse the notes list
//		return NO;
//	}

	if (splitView == self.splitView) {
        
        if (subview == splitView.subviews[1]) {
            // can't collapse the notes list
            return NO;
        }
        
    }
    
	return YES;
    
}

- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex
{
    
    double delayInSeconds = 0;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [self toggleLists];
    });
    
//    [self performSelector:@selector(toggleLists) withObject:nil afterDelay:0];
    
    return NO;
    
}

- (void)splitViewDidResizeSubviews:(NSNotification *)aNotification
{
	
    BOOL listsCollapsed = [self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
    
    if (self.listsCollapsed != listsCollapsed) {
        self.listsCollapsed = listsCollapsed;
        [self.bottomBarController.view toggle:self];
    }
    
    if (self.preferencesInited && [NSEvent pressedMouseButtons] == 0) {
        [self saveSplitterFramesPreferences];
    }
    
//    // this simple call will enable dragging by bottom bar
//    [self.window setMovableByWindowBackground:self.listsCollapsed];
    
	
}

- (void)toggleLists
{
    
    BOOL collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
        
    if (collapsePane) {
        self.dividerPosition = NSMaxX(self.listsSplitView.frame);
        [self.splitView setPosition:0 ofDividerAtIndex:0];
        //		[self collapseLists];
	} else {
        [self.splitView setPosition:self.dividerPosition ofDividerAtIndex:0];
        //		[self expandLists];
	}
    
}

//-(void)expandLists
//{
//    
//    
//    
//}
//
//-(void)collapseLists
//{
//    
//}

#pragma mark - NPTableManagedObjectsArrayController delegate

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
           importNotesAtURLs:(NSArray *)URLs
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *))completionHandler
{
    
//    if (completionHandler == NULL) {
//        completionHandler = ^(NSArray *importedNotes) {
//            if ([self.categoriesController.selectedObjects containsObjects:categories] &&
//                importedNotes &&
//                importedNotes.count > 0) {
//                [self.notesController addObjects:importedNotes];
//            }
//        };
//    }
    
    [self.document importNotesAtURLs:URLs
                      intoCategories:categories
                   completionHandler:completionHandler];
    
}

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
      importCategoriesAtURLs:(NSArray *)URLs
           completionHandler:(void (^)(NSArray *))completionHandler
{
    
    
    
}

- (void)deleteNotes:(NSArray *)notes
{
    
    [self.document deleteNotes:notes];
    
}

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 exportNotes:(NSArray *)notesToExport
                       toURL:(NSURL *)noteURL
          exportedFilesNames:(NSMutableArray *)exportedFilesNames;
{
    
    [self.document exportNotes:notesToExport
                         toURL:noteURL
            exportedFilesNames:exportedFilesNames];
    
}

- (void)tableViewColumnDidResize:(NSNotification *)notification
{
   
    if (self.preferencesInited) {
        [self saveSidebarPreferences];
    }

}

- (void)tableViewColumnDidMove:(NSNotification *)notification
{
    
    if (self.preferencesInited) {
        [self saveSidebarPreferences];
    }

}

//- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
//           objectDataChanged:(id)object
//{
//    
//    if ([controller.selectedObjects containsObject:object]) {
//        [self.document updateNoteInfoForNotes:self.selectedNotes
//                                 withProvider:self];
//    }
//    
//}

//- (BOOL)tableArrayControllerCanAbortEditing:(NPTableManagedObjectsArrayController *)controller
//{
//    
//    if ([self.noteText isFirstResponder]) {
//        return NO;
//    }
//    
//    return YES;
//    
//}

//- (void)tableViewSelectionDidChange:(NSNotification *)notification
//{
//    
//    NSTableView *senderTable = [notification object];
//    
//    [senderTable scrollRowToVisible:senderTable.selectedRow];
//    
//    if (senderTable == self.categoriesTable) {
//        NSLog(@"Selected category: %@", [self.categoriesController.selection valueForKey:@"categoryName"]);
//
//        if (self.searchString.length > 0) {
//            if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
//                // if not Option key pressed reset the search string
//                //            [self.searchField setStringValue:@""];
//                self.searchString = @"";
//                [self filterNotes:self.searchString keepSelection:YES];
//            }
//
//        }
//
//    }
//    
//    if (senderTable == self.notesTable) {
//        NSLog(@"Selected note: %@", [self.notesController.selection valueForKey:@"noteTitle"]);
//
////        [self updateNoteMessage];
//
////        self.rangeToSelect = NSNotFoundRange;
////        self.loadingText = YES;
//        
////        if (self.preferencesInited && self.searchString) {
////
////            [self findStringInNotes:self.searchString
////                            upStart:YES
////                     backwardSearch:NO
////                   searchFoundNotes:YES
////                         wrapAround:YES
////                              quiet:YES];
////
////        }
//        
//    }
//    
//}

//- (void)tableViewColumnDidResize:(NSNotification *)aNotification
//{
//    
//    NSTableView *theTable = aNotification.object;
//    NSTableColumn *theColumn = aNotification.userInfo[@"NSTableColumn"];
//    NSNumber *oldWidth = aNotification.userInfo[@"NSOldWidth"];
//    NSNumber *newWidth = @(theColumn.width);
//    
//    NSLog(@"Tableview %@ resized column %@. Old size was %@, new size is %@", theTable, theColumn, oldWidth, newWidth);
//    
//    if ([oldWidth isEqualToNumber:newWidth]) {
//        return;
//    }
//    
//    if (theTable == self.notesTable) {
//        if ([theColumn.identifier isEqual: @"noteCreated"]) {
//            [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
//        }
//        if ([theColumn.identifier isEqual: @"noteModified"]) {
//            [self updateDateFormatter:self.modifiedDateFormatter forWidth:newWidth.doubleValue];
//        }
//        [self.notesTable reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:[self.notesTable rowsInRect:self.notesTable.superview.bounds]] columnIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(1, 2)]];
//    }
//    
//}
//
//- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
//{
//    
//    if (tableView == self.notesTable) {
//        NSInteger index = [tableView columnWithIdentifier:@"noteCreated"];
//        NSTableCellView *createdCell = [rowView viewAtColumn:index];
//        createdCell.textField.formatter = self.createdDateFormatter;
//        index = [tableView columnWithIdentifier:@"noteModified"];
//        createdCell = [rowView viewAtColumn:index];
//        createdCell.textField.formatter = self.modifiedDateFormatter;
//    }
//    
//}

#pragma mark - Image View delegate

//- (void)imageViewControllerDidClose:(NPImageViewController *)controller
//{
//    
//    self.imageViewController = nil;
//    
//}
//
//- (void)imageViewController:(NPImageViewController *)controller
//                editedImage:(NSImage *)image
//                contextInfo:(NSDictionary *)contextInfo
//{
//    
//    [self setImage:image
//           forCell:contextInfo[@"cell"]
//           atIndex:[contextInfo[@"charIndex"] integerValue]
//        inTextView:self.noteText];
//    
//}

#pragma mark - Text View delegate

- (void)textView:(NSTextView *)aTextView doubleClickedOnCell:(id < NSTextAttachmentCell >)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
    NSLog(@"attachment: %@", cell.attachment);
    
    if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
        NSImage *image = [(NSTextAttachmentCell *)cell image];
        if (image) {
            // the cell has an image
            
            [self.document.undoManager removeAllActionsWithTarget:aTextView.textStorage];
            
            [self.noteText editImage:image
                             forCell:(NSTextAttachmentCell *)cell
                              inRect:cellFrame
                             atIndex:charIndex];
            
//            return;
            
//            if (!self.imageViewController) {
//                self.imageViewController = [[NPImageViewController alloc] init];
//            }
//            
//            self.imageViewController.delegate = self;
//            
//            [self.imageViewController editImage:image
//                                       fromView:aTextView
//                                        inFrame:cellFrame
//                                    contextInfo:@{@"cell": cell, @"charIndex" : @(charIndex)}];            
            
        }
    }

}

//- (void)sheetDidEnd:(NSWindow *)sheet
//         returnCode:(NSInteger)returnCode
//        contextInfo:(void *)contextInfo
//{
//
//    if (returnCode == NSRunStoppedResponse) {
//        
//        NSDictionary *contextDictionary = (__bridge NSDictionary *)contextInfo;
//        
//        NSTextAttachmentCell *cell = contextDictionary[@"cell"];
//        NSInteger charIndex = [contextDictionary[@"charIndex"] integerValue];
//        NSTextView *textView = contextDictionary[@"textView"];
//        
//        [self setImage:self.imagePanelController.image
//               forCell:(NSTextAttachmentCell *)cell
//               atIndex:charIndex
//            inTextView:textView];
//        
//    }
//    
//    [sheet orderOut:self];
//    
//    self.imagePanelController = nil;
// 
//}

//- (void)setImage:(NSImage *)image forCell:(NSTextAttachmentCell *)cell atIndex:(NSUInteger)charIndex inTextView:(NSTextView *)textView
//{
//    
//    NSData *data = image.TIFFRepresentation;
//    
//    NSFileWrapper *fileWrapper = [[NSFileWrapper alloc] initRegularFileWithContents:data];
//    fileWrapper.preferredFilename = cell.attachment.fileWrapper.preferredFilename;
//    
//    NSTextAttachment *attachment = [[NSTextAttachment alloc] initWithFileWrapper:fileWrapper];
//    
//    NSAttributedString *imageString = [NSAttributedString attributedStringWithAttachment:attachment];
//    
//    NSRange range = NSMakeRange(charIndex, 1);
//    if ([textView shouldChangeTextInRange:range replacementString:imageString.string]) {
//        [textView.textStorage replaceCharactersInRange:NSMakeRange(charIndex, 1) withAttributedString:imageString];
//        [textView didChangeText];
//    }
//    
//}

//- (NSArray *)textView:(NSTextView *)aTextView writablePasteboardTypesForCell:(id < NSTextAttachmentCell >)cell atIndex:(NSUInteger)charIndex
//{
//
//    NSMutableArray *types = [[NSMutableArray alloc] initWithCapacity:1];
//    
//    if ([cell isKindOfClass:[NSCell class]]) {
//        if ([(NSCell *)cell image]) {
//            // the cell has an image, add image type to pasteboard
//            [types addObject:NSTIFFPboardType];
//        }
//    }
//    
//    if ([cell.attachment fileWrapper]) {
//        // attachment represents a file, add file promise to pasteboard
//        [types addObject:NSFilesPromisePboardType];
//    }
//
//    return types;
//    
//}
//
//- (BOOL)textView:(NSTextView *)aTextView writeCell:(id < NSTextAttachmentCell >)cell atIndex:(NSUInteger)charIndex toPasteboard:(NSPasteboard *)pboard type:(NSString *)type
//{
//
//    if ([type isEqualToString:NSTIFFPboardType]) {
//                
//        if ([cell isKindOfClass:[NSCell class]]) {
//            if ([(NSCell *)cell image]) {
//                // get the attachment image
//                NSImage *image = [(NSCell *)cell image];
//                if (image) {
//                    [pboard setData:[image TIFFRepresentation] forType:NSTIFFPboardType];
//                    return YES;
//                }
//            }
//        }
//    }
//    
//    if ([type isEqualToString:NSFilesPromisePboardType]) {
//        NSFileWrapper *fileWrapper = [cell.attachment fileWrapper];
//        if (fileWrapper) {
//            // get the file wrapper
//            NSString *ext = [[[cell.attachment fileWrapper] preferredFilename] pathExtension];
//            if ([ext length] > 0) {
//                CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, (__bridge CFStringRef)ext, NULL);
//                [pboard setPropertyList:[NSArray arrayWithObject:(__bridge NSString *)promisedTypeRef]
//                                forType:NSFilesPromisePboardType];
//                CFRelease(promisedTypeRef);
//                return YES;
//            }
//        }
//    }
//
//    return NO;
//    
//}

//- (void)textDidChange:(NSNotification *)notification
//{
//    
//    // update info, maybe depleting performance
//    [self.document updateNoteInfoForNotes:self.selectedNotes
//                             withProvider:self];
//    
//}

//- (NSRange)textView:(NSTextView *)aTextView willChangeSelectionFromCharacterRange:(NSRange)oldSelectedCharRange toCharacterRange:(NSRange)newSelectedCharRange
//{
//
//    if (!self.swipeNavigating &&
//        aTextView == self.noteText &&
//        aTextView.isFirstResponder) {
//                
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager disableUndoRegistration];
//        [self selectedNote].selectedRange = newSelectedCharRange;
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager enableUndoRegistration];
//        
//    }
//
//    return newSelectedCharRange;
//    
//}

// NPTextViewDelegate protocol

- (NSString *)currentNoteName
{
    
    NSUInteger notesCount = self.notesController.selectedObjects.count;
    
    if (notesCount > 1) {
        NSString *documentName = [self.document.fileURL.lastPathComponent stringByDeletingPathExtension];
        return [NSString stringWithFormat:NSLocalizedString(@"%ld selected notes in ‘%@’ notepad", @"selected notes in notepad print header"), notesCount, documentName];
    }
    
    return [[self selectedNote] noteTitle];
    
}

- (BOOL)resignFirstResponder:(NSResponder *)responder
{
    
    NSRange newSelectedCharRange = self.noteText.selectedRange;
    
    if (!NSEqualRanges(newSelectedCharRange, [self selectedNote].selectedRange)) {
        
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        [self selectedNote].selectedRange = newSelectedCharRange;
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];

    }
    
    return YES;

}

//- (BOOL)textShouldBeginEditing:(NSText *)textObject
//{
//    
//    self.noteBeingEdited = (Note *)[self selectedNote];
//    [self.notesController.notesToIncludeInFilter addObject:self.noteBeingEdited];
//   
//    return YES;
//}

//- (void)textDidBeginEditing:(NSNotification *)aNotification
//{
//    
//    self.noteBeingEdited = [self selectedNote];
//    [self.notesController.notesToIncludeInFilter addObject:self.noteBeingEdited];
//    
//}
//
//- (void)textDidEndEditing:(NSNotification *)aNotification
//{
//    
//    NSLog(@"ended editing");
//    
//    [self.notesController.notesToIncludeInFilter removeObject:self.noteBeingEdited];
//    self.noteBeingEdited = nil;
//    
////    if (aNotification.object == self.noteText) {
////        
////        [self.managedObjectContext processPendingChanges];
////        [self.managedObjectContext.undoManager disableUndoRegistration];
////        self.lastEditedNote.selectedRange = self.noteText.selectedRange;
////        [self.managedObjectContext processPendingChanges];
////        [self.managedObjectContext.undoManager enableUndoRegistration];
////        
////    }
//    
//}

//- (NSUndoManager *)undoManagerForTextView:(NSTextView *)aTextView
//{
//   
//    if (aTextView == self.noteText) {
//        NSLog(@"Returning undo manager: %@", self.selectedNote.undoManager);
//        return [self selectedNote].undoManager;
//    }
//
//    return self.managedObjectContext.undoManager;
//    
//}


#pragma mark - Font Manager protocol

- (NSDictionary *)convertAttributes:(NSDictionary *)attributes
{
    
	// used by the changeAttributes method of NSTextView
	return self.document.defaultStringAttributes;
	
}

#pragma mark - Text Field delegate

//- (BOOL)control:(NSControl *)control textShouldEndEditing:(NSText *)fieldEditor
//{
//    
//    NSLog(@"control should end %@", control);
//
//    // weird this gets called twice, set a counter flag
//    static BOOL alreadyCalled = NO;
//    
//    if (!alreadyCalled) {
//        alreadyCalled = YES;
//    } else {
//        alreadyCalled = NO;
//
//        // strange bug, exiting editing the tableview via keyboard moves focus away form the tableview
////        fieldEditor.nextKeyView = control.superview.superview;
//        
//        NSView *aView = [control superview];
//        while (aView && ![aView isKindOfClass:[NSTableView class]]) {
//            aView = [aView superview];
//        }
//        // make sure it stays focused
//        fieldEditor.nextKeyView = aView;
////        [self.window performSelector:@selector(makeFirstResponder:) withObject:aView afterDelay:0.1];
//        
//    }
//    
//    
////    if ([aView isEqual:self.notesTable]) {
////        NSLog(@"Editing row: %ld", (long)[self.notesTable rowForView:control]);
////        NSInteger row = [self.notesTable rowForView:control];
////        // sanity check
////        if ([NPGlobalConstants indexValid:row inArray:self.notesController.arrangedObjects]) {
////            // set the edited object var
////            self.editedObject = self.notesController.arrangedObjects[row];
////        }
////    }
////
////    if (self.editedObject) {
////        // we got an object being edited
////        if ([self.editedObject isKindOfClass:[Note class]]) {
////            // cast a note
////            Note *note = (Note *)self.editedObject;
////            // get the new value
////            NSString *newName = fieldEditor.string;
////            // trim it
////            newName = [newName stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
////            if (newName.length == 0) {
////                // nil the note name if value is empty
////                note.noteName = nil;
////                // compute the title to show based on the note contents
////                note.noteTitle = [note titleForEmptyName];
////            } else {
////                // set the name for the note
////                note.noteName = newName;
////            }
////            
////        }
////        // reset the edited object var
////        self.editedObject = nil;
////    }
//
//    return YES;
//    
//}

//// PLAIN BROKEN FOR VIEW BASED TABLEVIEWS
//- (void)controlTextDidBeginEditing:(NSNotification *)aNotification
//{
// 
//    NSLog(@"editor begun %@", aNotification.userInfo);
//
//    id object = aNotification.object;
//    NSView *aView = [object superview];
//    while (aView && ![aView isKindOfClass:[NSTableView class]]) {
//        aView = [aView superview];
//    }
//    
//    self.editedView = aView;
//    
////    if ([aView isEqual:self.notesTable]) {
////        NSLog(@"Editing row: %ld", (long)[self.notesTable rowForView:object]);
////        NSInteger row = [self.notesTable rowForView:object];
////        // sanity check
////        if ([NPGlobalConstants indexValid:row inArray:self.notesController.arrangedObjects]) {
////            // set the edited object var
////            self.editedObject = self.notesController.arrangedObjects[row];
////        }
////    }
//
//}

//- (void)controlTextDidEndEditing:(NSNotification *)aNotification
//{
//    
//    NSLog(@"editor ended %@", aNotification.userInfo);
//    
//    if (self.editedObject) {
//        // we got an object being edited
//        if ([self.editedObject isKindOfClass:[Note class]]) {
//            // cast a note
//            Note *note = (Note *)self.editedObject;
//            // get the new value
//            NSString *newName = [aNotification.userInfo[@"NSFieldEditor"] string];
//            // trim it
//            newName = [newName stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
//            if (newName.length == 0) {
//                // nil the note name if value is empty
//                note.noteName = nil;
//                // compute the title to show based on the note contents
//                note.noteTitle = [note titleForEmptyName];
//            } else {
//                // set the name for the note
//                note.noteName = newName;
//            }
//            
//        }
//        // reset the edited object var
//        self.editedObject = nil;
//    }
//    
////    id object = aNotification.object;
////    NSView *aView = [object superview];
////    while (aView && ![aView isKindOfClass:[NSTableView class]]) {
////        aView = [aView superview];
////    }
////    
////    if ([aView isEqual:self.notesTable]) {
////        NSInteger row = [self.notesTable rowForView:object];
////        Note *note = self.notesController.arrangedObjects[row];
////        NSLog(@"Edited note: %@ at row: %ld", note, (long)[self.notesTable rowForView:object]);
////        NSString *newName = [[aNotification.userInfo[@"NSFieldEditor"] string] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
////        if (newName.length == 0) {
////            note.noteName = nil;
////            note.noteTitle = [note titleForEmptyName];
////        } else {
////            note.noteName = newName;
////        }
////    }
//    
//}

#pragma mark layoutManagerDelegate

//- (void)layoutManagerDidInvalidateLayout:(NSLayoutManager *)sender
//{
//    
//    if (self.preferencesInited) {
//        self.loadingText = YES;
//    }
//    
//}

//- (void)layoutManager:(NSLayoutManager *)aLayoutManager didCompleteLayoutForTextContainer:(NSTextContainer *)aTextContainer atEnd:(BOOL)flag
//{
//    
//    [self.document updateNoteInfo];
//    
//}
//
//    static NSManagedObject *note;
//    
//    return;
//    
//    if (!(self.preferencesInited && flag)) {
//        return;
//    }
//    
////    self.loadingText = NO;
//    
////    if (!NSEqualRanges(self.rangeToSelect, NSNotFoundRange)) {
////        
////        NSInteger textLength = aLayoutManager.textStorage.string.length;
////        
////        if (textLength >= self.rangeToSelect.location + self.rangeToSelect.length) {
////            // valid range
////            
////            // Show a match in the note text view
////            [self selectRange:self.rangeToSelect];
////            
////            // reset the range to hilite
////            self.rangeToSelect = NSNotFoundRange;
////
////        }
////        
////	}
//
//    NSManagedObject *currentNote = [self selectedNote];
//    
//    if (note != currentNote) {
//        note = currentNote;
//        if (!self.swipeNavigating) {
//            [self updateNoteText:note];
//        }
//    }
//    
////      if (note) {
////            if (!self.swipeNavigating) {
//////                if (self.pageController.arrangedObjects.count == 0 || self.pageController.arrangedObjects[self.pageController.selectedIndex] != note) {
//////                    [self.pageController navigateForwardToObject:note];
//////                } else {
//////                    NSLog(@"Note %@ already in History", note);
//////                }
//////                [self performSelector:@selector(findStringInNotes) withObject:nil afterDelay:0.1];
////            }
////        }
////    }
//    
//}

#pragma mark - Page Controller delegate

- (BOOL)itemAvailable:(id)item
{
    
    NPNote *note = item;
    if (![note objectAvailable]) {
        return NO;
    }

    if ([note.trashFlag isEqualToNumber:[NSNumber numberWithBool:YES]]) {
        return [self.notesController containsObjects:@[note]];
    }
    
    return YES;
    
}

- (NSString *)itemTitle:(id)item
{
 
    NPNote *note = item;
    NSString *itemTitle = note.noteTitle;
    if (!itemTitle) {
        itemTitle = kEmptyNoteName;
        if ([note.trashFlag isEqualToNumber:[NSNumber numberWithBool:YES]]) {
            itemTitle = NSLocalizedString(@"New Note", @"New Note Title");
        }
    }
    
    if (![note objectAvailable]) {
        itemTitle = [itemTitle stringByAppendingString:NSLocalizedString(@" (deleted)", @"deleted note token")];
    }
    
    return itemTitle;
    
}

- (void)pageControllerWillStartLiveTransition:(NSPageController *)pageController
{
    
    self.noteTextWasFirstResponderWhileNavigating = [self.noteText isFirstResponder];
    // set swiping flag
    self.swipeNavigating = YES;
    
}

- (void)pageController:(NSPageController *)pageController didTransitionToObject:(id)object
{
    
    // set this flag to tell the pageControllerDidEndLiveTransition event that there's some UI job to do
    self.swipeTransitionConfirmed = YES;
    
    if (self.swipeNavigating) {
        
        // select here the wanted note, but defer scrolling the table to avoid blocking the animation
        if (![self selectNotes:@[object] scrollingToSelection:NO]) {
            // something wrong, can't find the wanted note
            NSLog(@"something wrong, can't navigate to note %@", object);
            NSBeep();
            self.notesController.selectionIndex = NSNotFound;
        }
        
    }

}

- (void)pageControllerDidEndLiveTransition:(NSPageController *)pageController
{
    
    // lets complete the animation
    [pageController completeTransition];
    
    if (self.swipeTransitionConfirmed) {
        // there's some UI job to do, reset the flag
        self.swipeTransitionConfirmed = NO;
        // want the selection to be visible in table, but only after transition is complete avoiding to block the animation
        [self.notesController.tableView scrollRowToVisible:self.notesController.tableView.selectedRow];
//        if ([self selectedNoteChanged]) {
        // perform text selection and hilite when needed
        double delayInSeconds = 0.0;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self updateNoteText:[self selectedNote]];
            // reset swiping flag
            self.swipeNavigating = NO;
        });
//        }
    } else {
        // reset swiping flag
        self.swipeNavigating = NO;
    }
    
    if (self.noteTextWasFirstResponderWhileNavigating) {
        [self.window makeFirstResponder:self.noteText];
    }
    
}

#pragma mark - Actions

- (IBAction)toggleLists:(id)sender
{
    
    [self toggleLists];
    
}

- (IBAction)searchNotes:(id)sender {
    
	if (self.searchInProgress) {
		// we're already searching
		return;
	}
	
//	if ([self.document isDocumentEdited]) {
//		// save changes if any
//		[self.document saveDocument:self];
//	}
	
//	id categoryToSearch;
//	
//	NSString *theString = [sender stringValue];
//	if ([theString isEqualToString:@""]) {
////        [sender setStringValue:@"\\*"];
//		// Clear search
//		self.searchString = nil;
//		theString = nil;
//		// if no string we want only notes inside selected category
//		categoryToSearch = [self selectedCategoryIDs] ;
//	} else {
//		self.searchString = theString;
////		if ([[scopeMatrix selectedCell] tag] != 0) {
////			// if scope is not all we want only notes inside selected category
////			categoryToSearch = [tableCategoriesController selectedCategoryID ];
////		}
//	}
	
    [self saveSearchPreferences];

	[self filterNotes:self.searchString keepSelection:YES];
    
//    if (self.searchString.length == 0) {
//        // hide scope bar if visible
//        [self handleScopeBarWithRange:NSNotFoundRange];
//    }

}

- (IBAction)continueSearch:(id)sender
{
    
    // init bools from searchstyle options
	BOOL searchFoundNotes = (self.searchStyle & searchStyleFoundNotes);
	BOOL wrapAround = (self.searchStyle & searchStyleWrapAround);
	[self findStringInNotes:self.searchString
					upStart:NO
			 backwardSearch:([(NSSegmentedControl *)sender selectedSegment] == 0 ? YES : NO)
		   searchFoundNotes:searchFoundNotes
				 wrapAround:wrapAround
					  quiet:NO];

}

//- (IBAction)setSearchScope:(id)sender {
//}

- (IBAction)changeSearchMode:(id)sender {

    // sender is required to have an appropriate tag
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
        
        [self saveSearchPreferences];
        
        // update filter
		[self searchNotes:self.searchField];
		
	}

}

- (IBAction)navigate:(id)sender
{
    
    [self.pageController navigate:sender];
    
}

- (IBAction)addCategory:(id)sender {
    
    [self addCategory];
    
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
    
    if (![self endEditing]) {
		return;
	}
    
	NSInteger editRow = [self.categoriesController clickedRow];
	if (editRow >= 0) {
        if (self.categoriesController.selectionIndex != editRow) {
            // if contextual menu called a row not yet selected, select it here
            [self.categoriesController selectRow:editRow];
        }
	} else {
        editRow = self.categoriesController.selectionIndex;
    }
    
	// edit the category name
	[self.categoriesController editRow:editRow];
    
}

- (IBAction)addNote:(id)sender {
    
    [self addEmptyNote:YES editNoteName:YES];
    
}

- (IBAction)duplicateSelectedNotes:(id)sender
{
	
	[self duplicateNotesAtIndexes:[self.notesController selectionIndexes]];
	
}

- (IBAction)duplicateClickedNote:(id)sender
{
	
    NSInteger clickedRow = [self.notesController clickedRow];
 	
	// make sure we select only the wanted row
	if ([NPGlobalConstants indexValid:clickedRow inArray:self.notesController.arrangedObjects]) {
        [self duplicateNotesAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]];
    }
	
}

- (IBAction)renameNote:(id)sender
{
    
    [self endEditing];
    [self.notesController renameNote:self];
    
}

- (IBAction)openSelectedNotesInSeparateWindow:(id)sender
{
    
    [self openNoteWindowsForNotes:self.notesController.selectedObjects];
    
}

- (IBAction)openClickedNoteInSeparateWindow:(id)sender
{
    
    NSInteger clickedRow = [self.notesController clickedRow];
    
    NSArray *notes = self.notesController.arrangedObjects;
    if ([NPGlobalConstants indexValid:clickedRow inArray:notes]) {
        [self openNoteWindowsForNotes:[notes objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]];
    }
    
}

- (IBAction)setDefaultStyle:(id)sender {
    
	// invoke the changeAttributes method of NSTextView which in turn will invoke our convertAttributes method
	[self.noteText changeAttributes:self];
    
}

- (IBAction)resizeText:(id)sender {
    
	// use the standard tag for resizing text
	// to simulate this create a dummy control, set its tag appropriately and pass it as sender to the shared font manager
	NPTagMessenger *resizeMessenger = [[NPTagMessenger alloc] init];
	NSInteger clickedSegment = [sender selectedSegment];
	resizeMessenger.tag = [[sender cell] tagForSegment:clickedSegment];
	[[NSFontManager sharedFontManager] modifyFont:resizeMessenger];
	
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
    
    [self.notesController UnlinkSelectedNotes:sender];
    
}

- (IBAction)unlinkClickedNote:(id)sender
{
    
    [self.notesController UnlinkSelectedNotes:sender];
    
}

- (IBAction)unlinkFoundNotes:(id)sender
{
    
    [self.notesController unlinkAllNotes:sender];
    
}

- (IBAction)exportSelectedNotes:(id)sender
{
	
    [self.document exportNotes:self.selectedNotes];
	
}

- (IBAction)exportClickedNote:(id)sender
{
	
    NSInteger clickedRow = [self.notesController clickedRow];
 	
	// make sure we select only the wanted row
	if ([NPGlobalConstants indexValid:clickedRow inArray:self.notesController.arrangedObjects]) {
        [self.document exportNotes:[[self.notesController arrangedObjects] objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]];
    }
	
}

- (IBAction)exportFoundNotes:(id)sender
{
	
	[self.document exportNotes:[self.notesController arrangedObjects]];
	
}

- (IBAction)setNotesSortDescriptors:(id)sender
{
    
	NSString *columnIdentifier = nil;
	
	if ([sender tag] == 0) {
		columnIdentifier = @"noteName";
	} else if ([sender tag] == 1) {
		columnIdentifier = @"noteCreated";
	} else {
		columnIdentifier = @"noteModified";
	}
	
	[self.notesController setSortColumn:columnIdentifier toKey:columnIdentifier];
	
}

// Sidebar actions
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


//- (IBAction)toggleLock:(id)sender {
//	
//	if (self.document.requirePassword) {
//		[self setRequirePassword:NO withPassword:nil];
//	} else {
//		if (!passController) {
//			passController = [[PasswordController alloc] init];
//		}
//		
//		[passController setPasswordForWindow:[self mainWindow]
//									delegate:self
//									selector:@selector(activatePassword:)];
//	}
//    
//}


@end
