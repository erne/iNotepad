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
#import "NPManagedObjectsArrayController.h"
#import "NPCategoriesArrayController.h"
#import "NPNotesArrayController.h"
#import "DocumentPreference+Additions.h"
#import "NPTableView.h"
#import "NPCategoriesArraySortDescriptor.h"
#import "NPNotesArraySortDescriptor.h"
#import "NPPageController.h"
#import "NPFadingText.h"
#import "Note+Additions.h"
#import "Category+Additions.h"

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
- (void)loadPreferences;
- (void)loadSplitterFramesPreferences;
- (void)loadListsPreferences;

// Interface handling
//- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width;
- (void)toggleLists;
- (void)selectRange:(NSRange)matchedRange hilite:(BOOL)hilite;
//- (void)scrollToRangeAndHilite:(NSValue *)rangeValue;
//- (void)hiliteRange:(NSValue *)rangeValue;
- (void)updateNoteText:(NSManagedObject *)note;

// Data handling
- (NSArray *)selectedURIsInController:(NPManagedObjectsArrayController *)controller;
- (BOOL)selectObjects:(NSArray *)objects inController:(NSArrayController *)controller;
- (void)removeNotes:(NSArray *)notesToRemove delete:(BOOL)delete;

// Notes handling
- (Note *)noteForRow:(NSInteger)row;
- (void)addEmptyNote:(BOOL)selectRow editNoteName:(BOOL)editName;

// Search Handling
- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection;
- (void)findStringInNotes:(NSString *)findString 	// This method will search for a string inside the found notes
				  upStart:(BOOL)upStart				// if YES, it will start from the beginning of current note
		   backwardSearch:(BOOL)backwardSearch		// if YES, it will search backward
		 searchFoundNotes:(BOOL)searchFoundNotes	// if NO, it will search only inside the current note
			   wrapAround:(BOOL)wrapAround			// if YES, it will keep on searching from the beginning when end of search range is reached
					quiet:(BOOL)quiet;				// if YES, it will not beep when no match is found
- (NSRange)findStringInString:(NSString *)findString sourceString:(NSString *)sourceString range:(NSRange)rangeToMatch backwardSearch:(BOOL)backwardSearch;
- (void)findStringInNotes;
- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem;

// Edit Handling
- (BOOL)endEditing;

// Message properties
@property (strong, nonatomic) NSString *messageOnNote;
@property (readwrite, nonatomic) BOOL shouldDisplayMessageOnNote;

// Status properties
@property (readwrite, nonatomic) BOOL preferencesInited;
@property (readwrite, nonatomic) BOOL swipeNavigating;
@property (readwrite, nonatomic) BOOL swipeTransitionConfirmed;
@property (readwrite, nonatomic) BOOL collapsePane;
@property (readwrite, nonatomic) BOOL searchInProgress;
@property (readwrite, nonatomic) BOOL loadingText;

// Token properties
//@property (strong, nonatomic) NSMutableArray *notesToIncludeInFilter;
@property (strong, nonatomic) NSManagedObject *editedObject;
//@property (strong, nonatomic) NSView *editedView;

@end

@implementation NPMainWindowController

- (id)init
{
    
    self = [super initWithWindowNibName:@"NPDocument"];
    
    if (self) {
        // Closing the main window will close also the document
		[self setShouldCloseDocument:YES];
        self.shouldCascadeWindows = NO;
//        self.notesToIncludeInFilter = [[NSMutableArray alloc] initWithCapacity:0];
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
    [self.notesController removeObserver:self forKeyPath:@"selectedObjects"];
    [self.categoriesController removeObserver:self forKeyPath:@"selectedObjects"];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
//    [self.notesController removeObserver:self forKeyPath:@"objectsRearranged"];
//    [self.categoriesController removeObserver:self forKeyPath:@"objectsRearranged"];
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    self.noteText.layoutManager.delegate = self;
    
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
                           forKeyPath:@"selectedObjects"  // @"selectionIndexes"
                              options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                              context:NULL];

    // observe the category controller's selection
    [self.categoriesController addObserver:self
                                forKeyPath:@"selectedObjects"  // @"selectionIndexes"
                                   options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
                                   context:NULL];

    // observe the controllers' arranged objects
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(controllerRearrangedObjects:) name:@"objectsRearranged" object:nil];

    //    [self.notesController addObserver:self
//                           forKeyPath:@"objectsRearranged"  // @"selectionIndexes"
//                              options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
//                              context:NULL];
//    
//    // observe the category controller's arranged objects
//    [self.categoriesController addObserver:self
//                                forKeyPath:@"objectsRearranged"  // @"selectionIndexes"
//                                   options:0  // NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew broken for array controller
//                                   context:NULL];
    

}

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
    
    if ([keyPath isEqualToString:@"selectedObjects"]) {
        
        if (object == self.notesController) {
            
            static Note *lastSelectedNote = nil;
            
            //        BOOL noteMessageVisible =self.shouldDisplayMessageOnNote;
            
            //        [self updateNoteMessage];
            
            //        Note *oldNote = change[NSKeyValueChangeOldKey];
            //        Note *newNote = change[NSKeyValueChangeNewKey];
            
            Note *newNote = (Note *)[self selectedNote];
            
            if ([newNote isEqual:lastSelectedNote]) {
                return;
            }
            
            lastSelectedNote.selectedRange = self.noteText.selectedRange;
            
            lastSelectedNote = newNote;
            
            if (!self.swipeNavigating) {
                
                double delayInSeconds = 0.25;
                dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
                dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                    [self updateNoteText:lastSelectedNote];
                });
                
                //                    [self performSelector:@selector(updateNoteText:) withObject:lastSelectedNote afterDelay:0.25];
            }
            
            //        if (self.shouldDisplayMessageOnNote) {
            //            // bizarre case when text field is not visible layout manager delegate don't get called
            //            [self updateNoteText:lastSelectedNote];
            //        }
            
        } else if (object == self.categoriesController) {
            
            if (self.searchString.length > 0) {
                if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
                    // if not Option key pressed reset the search string
                    //            [self.searchField setStringValue:@""];
                    self.searchString = @"";
                    [self filterNotes:self.searchString keepSelection:YES];
                }
                
            }
        }

    }
    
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
	
	NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    	
	[userDefaults setBool:[self.noteText smartInsertDeleteEnabled] forKey:@"smartCopyPaste"];
	[userDefaults setBool:[self.noteText isAutomaticQuoteSubstitutionEnabled] forKey:@"smartQuotes"];
	[userDefaults setBool:[self.noteText isAutomaticLinkDetectionEnabled] forKey:@"smartLinks"];
	[userDefaults setBool:[self.noteText isContinuousSpellCheckingEnabled] forKey:@"checkSpelling"];
	[userDefaults setBool:[self.noteText isGrammarCheckingEnabled] forKey:@"checkGrammar"];
    [userDefaults setBool:[self.noteText isAutomaticTextReplacementEnabled] forKey:@"textReplacement"];
    [userDefaults setBool:[self.noteText isAutomaticDashSubstitutionEnabled] forKey:@"smartDashes"];
    [userDefaults setBool:[self.noteText isAutomaticSpellingCorrectionEnabled] forKey:@"autoCorrectSpelling"];
    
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
    [DocumentPreference setPrefString:[self.window stringWithSavedFrame]
                              forType:@"Window"
                             withName:@"Frame"
               inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefStringValue:[[self mainWindow] stringWithSavedFrame] forType:@"Window" withName:@"Frame"];
	
	// the Lists Frames
//    NSArray *splitViewPanes = self.splitView.subviews;
//    
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:0] frame])
//                              forType:@"Splitter"
//                             withName:@"CategoriesFrame"
//               inManagedObjectContext:self.managedObjectContext];
//    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
//	
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:1] frame])
//                              forType:@"Splitter"
//                             withName:@"NotesFrame"
//               inManagedObjectContext:self.managedObjectContext];

    [DocumentPreference setPrefString:NSStringFromRect([[self.listsSplitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"CategoriesFrame"
               inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
	
    [DocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:0] frame])
                              forType:@"Splitter"
                             withName:@"NotesFrame"
               inManagedObjectContext:self.managedObjectContext];

	// the collapsed status
    //	[prefs setPrefBoolValue:[noteSplitter listsHidden] forType:@"Sidebar" withName:@"ListHidden"];
	
	// the Main frames
    //	rectString = NSStringFromRect([[listsView superview] frame]);
    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"ListsFrame"];
	
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:2] frame])
//                              forType:@"Splitter"
//                             withName:@"NoteTextFrame"
//               inManagedObjectContext:self.managedObjectContext];
    [DocumentPreference setPrefString:NSStringFromRect([[self.splitView.subviews objectAtIndex:1] frame])
                              forType:@"Splitter"
                             withName:@"NoteTextFrame"
               inManagedObjectContext:self.managedObjectContext];
    //	rectString = NSStringFromRect([noteView frame]);
    //	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"NoteTextFrame"];
	
	// categories sidebar prefs
    [DocumentPreference setPrefBoolean:self.showNoCategory
                               forType:@"Sidebar"
                              withName:@"ShowNoCategory"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBoolValue:showNoCategory forType:@"Sidebar" withName:@"ShowNoCategory"];
    [DocumentPreference setPrefBoolean:self.showLastImport
                               forType:@"Sidebar"
                              withName:@"ShowLastImport"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBoolValue:showLastImport forType:@"Sidebar" withName:@"ShowLastImport"];
    
	// notes list prefs
    [DocumentPreference setPrefString:[self.notesController.tableView saveColumnsString]
                              forType:@"Sidebar"
                             withName:@"NotesColumns"
               inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefStringValue:[tableNotesController saveColumnsString]
    //					  forType:@"Sidebar" withName:@"NotesColumns"];
    [DocumentPreference setPrefBoolean:self.showNoteCreatedColumn
                               forType:@"Sidebar"
                              withName:@"ShowNoteCreatedColumn"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBoolValue:showNoteCreatedColumn
    //					forType:@"Sidebar" withName:@"NotesCreatedColumnVisible"];
    [DocumentPreference setPrefBoolean:self.showNoteModifiedColumn
                               forType:@"Sidebar"
                              withName:@"ShowNoteModifiedColumn"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBoolValue:showNoteModifiedColumn
    //					forType:@"Sidebar" withName:@"NotesModifiedColumnVisible"];
	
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
    [DocumentPreference setPrefBlob:sortDescriptorsData
                            forType:@"Sidebar"
                           withName:@"NotesSortDescriptors"
             inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"NotesSortDescriptors"];
    
	// search mode (1 simple, 2 regex)
    [DocumentPreference setPrefInteger:self.searchMode
                               forType:@"Find"
                              withName:@"SearchMode"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefIntegerValue:searchMode forType:@"Find" withName:@"SearchMode"];
	// search style (1 found notes, 2 wrap around)
    [DocumentPreference setPrefInteger:self.searchStyle
                               forType:@"Find"
                              withName:@"SearchStyle"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefIntegerValue:searchStyle forType:@"Find" withName:@"SearchStyle"];
	// search string
    [DocumentPreference setPrefString:self.searchString
                              forType:@"Find"
                             withName:@"SearchString"
               inManagedObjectContext:self.managedObjectContext];
	// search scope
    [DocumentPreference setPrefInteger:self.searchScope
                               forType:@"Find"
                              withName:@"SearchScope"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefIntegerValue:[[scopeMatrix selectedCell] tag] forType:@"Find" withName:@"SearchScope"];
	
	// cursor persistence
    //	BOOL setSelection = NO;
    //	if ([notesArray count] != [[mDB notes] recordCount]) {
    //		setSelection = YES;
    //		[self setSelectionFlag:YES];
    //	}
    //	[prefs setPrefBoolValue:setSelection forType:@"Notes" withName:@"SqlQuery"];
    
	// Current categories ids
    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]]
                            forType:@"Notes"
                           withName:@"Categories"
             inManagedObjectContext:self.managedObjectContext];
    
	// Current notes ids
    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]]
                            forType:@"Notes"
                           withName:@"List"
             inManagedObjectContext:self.managedObjectContext];
    
//    NSLog(@"saving notes selection: %@", [self selectedNoteIDs]);
	
	// ruler status
    [DocumentPreference setPrefBoolean:[self.noteText isRulerVisible]
                               forType:@"Notes"
                              withName:@"RulerVisible"
                inManagedObjectContext:self.managedObjectContext];
    //	[prefs setPrefBoolValue:[noteText isRulerVisible] forType:@"Notes" withName:@"RulerVisible"];

    // make sure prefs get saved in context
    [self.managedObjectContext save:nil];
	
}

- (void)loadPreferences
{
  
    // the window settings
    NSString *savedWindowFrame = [DocumentPreference prefStringForType:@"Window"
                                                              withName:@"Frame"
                                                          defaultValue:nil
                                                inManagedObjectContext:self.managedObjectContext];

    if (savedWindowFrame) {
		[self.window setFrameFromString:savedWindowFrame];
		// ensure window visibility
		[self.window validateWindowPosition];
	}

    // the notes list columns settings
    [self.notesController.tableView setColumns:[DocumentPreference prefStringForType:@"Sidebar"
                                                             withName:@"NotesColumns"
                                                         defaultValue:nil
                                               inManagedObjectContext:self.managedObjectContext]];
    
    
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
    data = [DocumentPreference prefBlobForType:@"Sidebar"
                                      withName:@"NotesSortDescriptors"
                                  defaultValue:nil
                        inManagedObjectContext:self.managedObjectContext];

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

    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
    // default font
	NSData *defaultFontData = [userDefaults objectForKey:kDefaultFontKey];
	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:defaultFontData];
	self.defaultStringAttributes = @{NSFontAttributeName: defaultFont};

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
    
    NSString *rectString = [DocumentPreference prefStringForType:@"Splitter"
                                                        withName:@"CategoriesFrame"
                                                    defaultValue:nil
                                          inManagedObjectContext:self.managedObjectContext];
    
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
    
    rectString = [DocumentPreference prefStringForType:@"Splitter"
                                              withName:@"NotesFrame"
                                          defaultValue:nil
                                inManagedObjectContext:self.managedObjectContext];
    
    rect = NSRectFromString(rectString);
    float listsWidth = rect.size.width;
    if (listsWidth > 112 + 150) {
        [self.splitView setPosition:listsWidth ofDividerAtIndex:0];
    }
    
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
    data = [DocumentPreference prefBlobForType:@"Notes"
                                              withName:@"Categories"
                                          defaultValue:nil
                                inManagedObjectContext:self.managedObjectContext];
    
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
    self.searchMode = [DocumentPreference prefIntegerForType:@"Find"
                                                    withName:@"SearchMode"
                                                defaultValue:1
                                      inManagedObjectContext:self.managedObjectContext];
    self.searchMode = MIN(2, MAX(1, self.searchMode)); // make sure value within valid range
    
    // search style (1 found notes, 2 wrap around) -- disable this pref setting
    self.searchStyle = (1|2);
    //    [DocumentPreference prefIntegerForType:@"Find"
    //                                  withName:@"SearchStyle"
    //                              defaultValue:1
    //                    inManagedObjectContext:self.managedObjectContext];
    
    // search string
    self.searchString = [DocumentPreference prefStringForType:@"Find"
                                                     withName:@"SearchString"
                                                 defaultValue:@""
                                       inManagedObjectContext:self.managedObjectContext];
//    if ([self.searchString isEqualToString:@""]) {
//        self.searchString = nil;
//    }
    
    // search scope
    self.searchScope = [DocumentPreference prefIntegerForType:@"Find"
                                                     withName:@"SearchScope"
                                                 defaultValue:0
                                       inManagedObjectContext:self.managedObjectContext];
    
    // update our search field interface
    NSMenuItem *menuItem = [[self.searchField.cell searchMenuTemplate] itemWithTag:self.searchMode];
    [self updateSearchField:self.searchField withMenuItem:menuItem];
//    if (self.searchString) {
        //        [self.searchField setStringValue:self.searchString];
    [self filterNotes:self.searchString keepSelection:NO];
//    }
    
    // Current notes ids
    data = [DocumentPreference prefBlobForType:@"Notes"
                                              withName:@"List"
                                          defaultValue:nil
                                inManagedObjectContext:self.managedObjectContext];
    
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
            if (self.pageController.arrangedObjects.count == 0 || self.pageController.arrangedObjects[self.pageController.selectedIndex] != note) {
                [self.pageController navigateForwardToObject:note];
            } else {
                NSLog(@"Note %@ already in History", note);
            }
        }
    }

    double delayInSeconds = 0.1;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [self findStringInNotes];
    });
    
//    [self performSelector:@selector(findStringInNotes) withObject:nil afterDelay:0.1];
    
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

- (void)selectRange:(NSRange)matchedRange hilite:(BOOL)hilite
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
		if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
			@try {
                NSInteger textLength = self.noteText.string.length;
				if (textLength < matchedRange.location + matchedRange.length) {
					// invaild range
					return;
				}
//                NSString *rangeString = NSStringFromRange(matchedRange);
				[self.noteText setSelectedRange:matchedRange];
//                [self scrollToRangeAndHilite:rangeString];
//                [self performSelector:@selector(scrollToRangeAndHilite:) withObject:rangeString afterDelay:0.1];
				[self.noteText scrollRangeToVisible:matchedRange];
//                [self performSelector:@selector(hiliteRange:) withObject:rangeString afterDelay:0.1];
                if (hilite) {
                    [self.noteText showFindIndicatorForRange:matchedRange];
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

#pragma mark - document events handling
- (void)documentClosing
{
    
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

- (void)removeNotes:(NSArray *)notesToRemove delete:(BOOL)delete
{
    
    [self.notesController removeObjects:notesToRemove];
    
    if (delete) {
        [self.document deleteNotes:notesToRemove];
    }
    
}

// public

- (NPDocument *)document
{
    
    return (NPDocument *)[super document];
    
}

- (NSManagedObjectContext *)managedObjectContext
{
    
    return [self document].managedObjectContext;
    
}

#pragma mark - Search handling

- (void)filterNotes:(NSString *)findString keepSelection:(BOOL)keepSelection
{
    
    // clear the new notes array
//    [self.notesToIncludeInFilter removeAllObjects];
    
    // remove all empty notes
    [self.document cleanNotesDatabase];
    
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

    [self.notesController filterNotes:findString
                           searchMode:self.searchMode
                        keepSelection:keepSelection];
    
    if ([self.notesController.arrangedObjects count] > 0) {
        // something found
        
        double delayInSeconds = 0.1;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self findStringInNotes];
        });
        
    } else {

        // take care here of case when filter doesn't yield any result since this will fail to trigger tableview selectionDidChange
        [self updateNoteMessage];

    }
        
}

- (NSRange)findStringInString:(NSString *)findString sourceString:(NSString *)sourceString range:(NSRange)rangeToMatch backwardSearch:(BOOL)backwardSearch
{
    
	// this method searches for next occurrence of a string into another string range, moving backward if desired
	
	// let's start with an invalid range
	NSRange matchedRange = NSNotFoundRange;
    
	if (self.searchMode == 1) {
		// simple search
		
		// split the search in a words array
		NSArray *wordsArray = [findString componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
		
		if ([wordsArray count] > 0) {
			
			NSRange testRange;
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
		
	} else {
		// regex search
		
        NSError *error = nil;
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
			
			matchedRange = [self findStringInString:findString
									   sourceString:sourceString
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
						matchedRange = [self findStringInString:findString
												   sourceString:sourceString
														  range:NSMakeRange(0, textLength)
												 backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
							//  well, some match found - let's select that row
							self.notesController.selectionIndex = index;
//							if (turnAround) {
//								[turnaroundView setFlipped:(backwardSearch ? YES : NO)];
//								[turnaroundView flashWithContext:nil];
//							}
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
						
						matchedRange = [self findStringInString:findString
												   sourceString:sourceString
														  range:NSMakeRange(0, textLength)
												 backwardSearch:backwardSearch];
						
						if (!NSEqualRanges(matchedRange, NSNotFoundRange)) {
//							[turnaroundView setFlipped:(backwardSearch ? YES : NO)];
//							[turnaroundView flashWithContext:nil];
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
	
	// update the scope bar interface
//	[self handleScopeBar:matchedRange];
    [self selectRange:matchedRange hilite:YES];
	
	// free the flag to trigger searches
	self.searchInProgress = NO;
	
}

- (void)updateSearchField:(NSSearchField *)searchField withMenuItem:(NSMenuItem *)menuItem
{
    
    // update the check marks on menu
    [[menuItem.menu itemWithTag:(self.searchMode == searchModeEasy ? searchModeRegex : searchModeEasy)] setState:NSOffState];
    [menuItem setState:NSOnState];

    //    // update formatter
//    [self.searchField.formatter setValue:(self.searchMode == searchModeEasy ? @(NO) : @(YES)) forKey:@"regexSearch"];
    // update placeholder
    
    [self.searchField.cell setPlaceholderString:[menuItem title]];
    
}

- (void)findStringInNotes
{
    
    if (self.searchString.length > 0) {
        
        [self findStringInNotes:self.searchString
                        upStart:YES
                 backwardSearch:NO
               searchFoundNotes:NO
                     wrapAround:YES
                          quiet:YES];
        
    } else {
        
        Note *note = (Note *)[self selectedNote];
        
        if (!NSEqualRanges(note.selectedRange, NSNotFoundRange)) {
            NSInteger textLength = self.noteText.string.length;
            if (textLength >= note.selectedRange.location + note.selectedRange.length) {
                // valid range
                self.noteText.selectedRange = note.selectedRange;
            }
        }
        
    }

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

- (Note *)noteForRow:(NSInteger)row
{
    
    Note *note = nil;
    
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
 
    [self.notesController newEmptyNote:YES editNoteName:YES];
    
//    if (self.searchString.length > 0) {
//        // flag it as wanted in selections
//        [self.notesToIncludeInFilter addObject:newNote];
//    }
    
    
    // Set the default text style
//    [self.noteText setSelectedRange:NSMakeRange(0, 0)];
    [self.noteText setTypingAttributes:self.defaultStringAttributes];
    
}

// public

- (NSArray *)selectedNoteIDs
{
    
    return [self selectedURIsInController:self.notesController];
    
}

- (NSManagedObject *)selectedNote
{
    
    NSManagedObject *note = nil;
    
    NSArray *notes = self.notesController.selectedObjects;
    if (notes.count == 1) {
        note = notes[0];
    }
    
    return note;
    
}

- (BOOL)selectNotes:(NSArray *)notes scrollingToSelection:(BOOL)scrollToSelection
{
    
//    NSArray *arrangedObjects = self.notesController.arrangedObjects;
//    BOOL objectsAvailable = [arrangedObjects containsObjects:notes];
//    
//    if (!objectsAvailable && self.categoriesController.selectionIndex != 0) {
//        // try to locate the wanted notes in All Notes virtual category
//        if ([self.categoriesController setSelectionIndex:0]) {
//            arrangedObjects = self.notesController.arrangedObjects;
//            objectsAvailable = [arrangedObjects containsObjects:notes];
//        }        
//    }
//    
//    if (objectsAvailable) {
//        // controller may abort the selection change
//        objectsAvailable = [self.notesController setSelectedObjects:notes];
//    }
    
//    BOOL success = [self selectObjects:notes inController:self.notesController];
//
//    if (!success && self.searchString.length > 0) {
//        // try to locate the wanted notes removing the search filter
//        self.searchString = @"";
//        [self filterNotes:self.searchString keepSelection:NO];
//        success = [self selectObjects:notes inController:self.notesController];
//    }
//
//    if (!success && self.categoriesController.selectionIndex != 0) {
//        // try to locate the wanted notes in All Notes virtual category
//        if ([self.categoriesController setSelectionIndex:0]) {
//            // controller did allow selection change, try again
//            success = [self selectObjects:notes inController:self.notesController];
//        }
//    }
//    
//    if (success && scrollToSelection) {
//        // caller wants the selection to be visible in table
//        [self.notesTable scrollRowToVisible:self.notesTable.selectedRow];
//    }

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
    
//	if ([[item itemIdentifier] isEqualToString:kLockToolIdentifier]) {
//		if ([self requirePassword]) {
//			[item setImage:[NSImage imageNamed:@"Locked.tif"]];
//			[item setLabel:NSLocalizedString(@"Notes Protected", @"Notes Protected")];
//		} else {
//			[item setImage:[NSImage imageNamed:@"Unlocked.tif"]];
//			[item setLabel:NSLocalizedString(@"Protect Notes", @"Protect Notes")];
//		}
//	}
	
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

	if (splitView == self.listsSplitView) {
        if (subview == splitView.subviews[1]) {
            // can't collapse the notes list
            return NO;
        }
    }
    
	return YES;
    
}

- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex
{
    
    self.collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
    
    double delayInSeconds = 0;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [self toggleLists];
    });
    
//    [self performSelector:@selector(toggleLists) withObject:nil afterDelay:0];
    
    return NO;
    
}

- (void)toggleLists
{
    
    static float dividerPosition;
    
    if (self.collapsePane) {
        dividerPosition = NSMaxX(self.listsSplitView.frame);
        [self.splitView setPosition:0 ofDividerAtIndex:0];
        //		[self collapseLists];
	} else {
        [self.splitView setPosition:dividerPosition ofDividerAtIndex:0];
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

#pragma mark - Table delegate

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

#pragma mark - Text View delegate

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

- (void)pageControllerWillStartLiveTransition:(NSPageController *)pageController
{
    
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
        // perform text selection and hilite when needed
        double delayInSeconds = 0.25;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self updateNoteText:[self selectedNote]];
        });
        
//        [self performSelector:@selector(updateNoteText:) withObject:[self selectedNote] afterDelay:0.25];
//        [self updateNoteText:[self selectedNote]];
    }
    
    // reset swiping flag
    self.swipeNavigating = NO;
    
}

#pragma mark - Actions

- (IBAction)toggleLists:(id)sender
{
    
    self.collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];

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
	
	[self filterNotes:self.searchString keepSelection:YES];

}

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
        
        // update filter
		[self searchNotes:self.searchField];
		
	}

}

- (IBAction)addCategory:(id)sender {
}

- (IBAction)addNote:(id)sender {
    
    [self addEmptyNote:YES editNoteName:YES];
    
}


@end
