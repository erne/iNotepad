//
//  NPMainWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindowController.h"
#import "NPGlobalConstants.h"
#import "NSWindow+Additions.h"
#import "NPDocument.h"
#import "DocumentPreference+Additions.h"
#import "NPTableView.h"
#import "NPCategoriesArraySortDescriptor.h"
#import "NPNotesArraySortDescriptor.h"
#import "NPPageController.h"
#import "NPFadingText.h"

//@interface NSCoder (PlistExplorer)
//
//- (id)_blobForCurrentObject; // returns the current blob object
//                             //- (void)setClass:(Class)arg1 forClassName:(NSString*)name;
//                             //- (void)reset;
//
//@end

@interface NPMainWindowController ()

// Data handling
- (NSArray *)selectedIDsInController:(NSArrayController *)controller;
- (BOOL)selectObjects:(NSArray *)objects inController:(NSArrayController *)controller;

// Interface handling
- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width;
- (void)setSplitterFrames;

// Persistence handling
- (void)savePreferences;
- (void)loadPreferences;

// Lists handling
- (void)toggleLists;

// Message properties
@property (strong, nonatomic) NSString *messageOnNote;
@property BOOL shouldDisplayMessageOnNote;

// Status properties
@property (readwrite) BOOL preferencesInited;
@property (readwrite) BOOL swipeNavigating;
@property (readwrite) BOOL collapsePane;
//@property (readwrite) BOOL updateHistory;
//@property (readwrite) BOOL loadingText;

@end

@implementation NPMainWindowController

- (id)init
{
    
    self = [super initWithWindowNibName:@"NPDocument"];
    
    if (self) {
        // Closing the main window will close also the document
		[self setShouldCloseDocument:YES];
        self.shouldCascadeWindows = NO;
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
    self.notesTable.delegate = nil;
    self.categoriesTable.delegate = nil;
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    self.noteText.layoutManager.delegate = self;
    
    // set up tab behaviour
    self.categoriesTable.disableTabEditing = YES;
    self.notesTable.disableTabEditing = YES;
//    self.noteText.nextKeyView = self.categoriesTable;
    
//    NSScrollView *scrollView = (NSScrollView *)self.noteText.superview.superview;
//    scrollView.backgroundColor = [NSColor underPageBackgroundColor];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    [self loadPreferences];
    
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
    [DocumentPreference setPrefString:[self.notesTable saveColumnsString]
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

    // the category list settings
    [self.notesTable setColumns:[DocumentPreference prefStringForType:@"Sidebar"
                                                             withName:@"NotesColumns"
                                                         defaultValue:nil
                                               inManagedObjectContext:self.managedObjectContext]];
    
    
    // the splitters settings
	[self setSplitterFrames];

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
    
    // reset props
	data = nil;
	array = nil;
    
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
    
    NSArray *selectedObjects = [self.document managedObjectsFromIDArray:array];
    if (selectedObjects) {
        [self.categoriesController setSelectedObjects:selectedObjects];
    }
    
//    if (array || array.count > 0) {
//        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
//        NSMutableArray *selectedObjects = [NSMutableArray arrayWithCapacity:array.count];
//        for (NSURL *url in array) {
//            NSManagedObjectID *objectID = [coordinator managedObjectIDForURIRepresentation:url];
//            if (objectID) {
//                NSManagedObject *object = [self.managedObjectContext objectWithID:objectID];
//                if (object) {
//                    [selectedObjects addObject:object];
//                }
//            }
//        }
//        [self.categoriesController setSelectedObjects:selectedObjects];
//    }
    
    
    // reset vars
    data = nil;
    selectedObjects = nil;
    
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
 
    // flag needed to start recording history items
    self.preferencesInited = YES;

    selectedObjects = [self.document managedObjectsFromIDArray:array];
    if (!(selectedObjects && [self selectNotes:selectedObjects scrollingToSelection:YES])) {
        // we got no saved selected objects or controller aborted the selection
        NSManagedObject *note = self.selectedNote;
        if (note) {
            // check if we have some note selected on load and tell History Page controller about it
            [self.pageController navigateForwardToObject:note];
        }
    }
    
//    if (array || array.count > 0) {
//        
////        NSLog(@"loading notes selection ids: %@", [self selectedNoteIDs]);
//
//        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
//        NSMutableArray *selectedObjects = [NSMutableArray arrayWithCapacity:array.count];
//        for (NSURL *url in array) {
//            NSManagedObjectID *objectID = [coordinator managedObjectIDForURIRepresentation:url];
//            if (objectID) {
//                NSManagedObject *object = [self.managedObjectContext objectWithID:objectID];
//                if (object) {
//                    [selectedObjects addObject:object];
//                }
//            }
//        }
//        
////        NSLog(@"loading notes selection objects: %@", selectedObjects);
//        
//        if (![self selectNotes:selectedObjects scrollingToSelection:YES]) {
//            NSManagedObject *note = self.selectedNote;
//            if (note) {
//                [self.pageController navigateForwardToObject:note];
//            }
//        }
//
////        [self.notesController setSelectedObjects:selectedObjects];
//    } else {
//        NSManagedObject *note = self.selectedNote;
//        if (note) {
//            [self.pageController navigateForwardToObject:note];
//        }
//    }

}

#pragma mark - Interface handling

- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width
{
    
    if (width < 125.0) {
        dateFormatter.dateStyle = NSDateFormatterShortStyle;
    } else if (width < 140.0) {
        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
    } else if (width < 195.0) {
        dateFormatter.dateStyle = NSDateFormatterLongStyle;
    } else {
        dateFormatter.dateStyle = NSDateFormatterFullStyle;
    }
    
}

- (void)setSplitterFrames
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

#pragma mark - document events handling
- (void)documentClosing
{
    
    [self savePreferences];
    
}

#pragma mark - data handling

- (NPDocument *)document
{
    
    return (NPDocument *)[super document];
    
}

- (NSManagedObjectContext *)managedObjectContext
{
    
    return [self document].managedObjectContext;
    
}

- (NSArray *)selectedIDsInController:(NSArrayController *)controller
{
    
    NSArray *selectedObjects = controller.selectedObjects;
    NSMutableArray *IDs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
        [IDs addObject:obj.objectID.URIRepresentation];
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDs];
    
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


#pragma mark - Categories handling

- (NSArray *)selectedCategoryIDs
{
    
    return [self selectedIDsInController:self.categoriesController];
    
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
    
    BOOL objectsAvailable = [self selectObjects:categories inController:self.categoriesController];
    
    if (objectsAvailable && scrollToSelection) {
        // caller wants the selection to be visible in table
        [self.categoriesTable scrollRowToVisible:self.categoriesTable.selectedRow];
    }
    
    return objectsAvailable;
    
}

#pragma mark - Notes handling

- (NSArray *)selectedNoteIDs
{
    
    return [self selectedIDsInController:self.notesController];
    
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
    
    BOOL success = [self selectObjects:notes inController:self.notesController];

    if (!success && self.categoriesController.selectionIndex != 0) {
        // try to locate the wanted notes in All Notes virtual category
        if ([self.categoriesController setSelectionIndex:0]) {
            // controller did allow selection change, try again
            success = [self selectObjects:notes inController:self.notesController];
        }
    }
    
    if (success && scrollToSelection) {
        // caller wants the selection to be visible in table
        [self.notesTable scrollRowToVisible:self.notesTable.selectedRow];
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

- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview
{
	
	if (subview == self.splitView.subviews[1]) {
		// can't collapse the notes list
		return NO;
	}
	
	return YES;
    
}

- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex
{
    
    self.collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];
    
    [self performSelector:@selector(toggleLists) withObject:nil afterDelay:0];
    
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

- (void)tableViewSelectionDidChange:(NSNotification *)notification
{
    
    NSTableView *senderTable = [notification object];
    
    [senderTable scrollRowToVisible:senderTable.selectedRow];
    
    if (senderTable == self.categoriesTable) {
        NSLog(@"Selected category: %@", [self.categoriesController.selection valueForKey:@"categoryName"]);
    }
    
    if (senderTable == self.notesTable) {
        NSLog(@"Selected note: %@", [self.notesController.selection valueForKey:@"noteTitle"]);
    }
    
    [self updateNoteMessage];
    
}

- (void)tableViewColumnDidResize:(NSNotification *)aNotification
{
    
    NSTableView *theTable = aNotification.object;
    NSTableColumn *theColumn = aNotification.userInfo[@"NSTableColumn"];
    NSNumber *oldWidth = aNotification.userInfo[@"NSOldWidth"];
    NSNumber *newWidth = @(theColumn.width);
    
    NSLog(@"Tableview %@ resized column %@. Old size was %@, new size is %@", theTable, theColumn, oldWidth, newWidth);
    
    if ([oldWidth isEqualToNumber:newWidth]) {
        return;
    }
    
    if (theTable == self.notesTable) {
        if ([theColumn.identifier isEqual: @"noteCreated"]) {
            [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
        }
        if ([theColumn.identifier isEqual: @"noteModified"]) {
            [self updateDateFormatter:self.modifiedDateFormatter forWidth:newWidth.doubleValue];
        }
        [self.notesTable reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:[self.notesTable rowsInRect:self.notesTable.superview.bounds]] columnIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(1, 2)]];
    }
    
}

- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
{
    
    if (tableView == self.notesTable) {
        NSInteger index = [tableView columnWithIdentifier:@"noteCreated"];
        NSTableCellView *createdCell = [rowView viewAtColumn:index];
        createdCell.textField.formatter = self.createdDateFormatter;
        index = [tableView columnWithIdentifier:@"noteModified"];
        createdCell = [rowView viewAtColumn:index];
        createdCell.textField.formatter = self.modifiedDateFormatter;
    }
    
}

#pragma mark - Text View delegate

#pragma mark layoutManagerDelegate

- (void)layoutManager:(NSLayoutManager *)aLayoutManager didCompleteLayoutForTextContainer:(NSTextContainer *)aTextContainer atEnd:(BOOL)flag
{
    
    static NSManagedObject *note;
    
    if (!(self.preferencesInited && flag)) {
        return;
    }
    
    NSManagedObject *currentNote = [self selectedNote];
    
    if (note != currentNote) {
        note = currentNote;
        if (note  && !self.swipeNavigating) {
            [self.pageController navigateForwardToObject:note];
        }
    }
    
}

#pragma mark - Page Controller delegate

- (void)pageControllerWillStartLiveTransition:(NSPageController *)pageController
{
    
    self.swipeNavigating = YES;
    
}

- (void)pageController:(NSPageController *)pageController didTransitionToObject:(id)object
{
    
    if (self.swipeNavigating) {
        
        if (![self selectNotes:@[object] scrollingToSelection:YES]) {
            // something wrong, can't find the wanted note
            NSLog(@"something wrong, can't navigate to note %@", object);
            NSBeep();
        }
        
    }

}

- (void)pageControllerDidEndLiveTransition:(NSPageController *)pageController
{
    
    self.swipeNavigating = NO;
    
    [pageController completeTransition];
    
}

#pragma mark - Actions

- (IBAction)toggleLists:(id)sender
{
    
    self.collapsePane = ![self.splitView isSubviewCollapsed:self.splitView.subviews[0]];

    [self toggleLists];
    
}


@end
