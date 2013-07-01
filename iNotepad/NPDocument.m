//
//  NPDocument.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPDocument.h"
#import "NPMainWindowController.h"
#import "NPCategoriesArraySortDescriptor.h"
#import "NPNotesArraySortDescriptor.h"
#import "NPTableView.h"
#import "Note+Additions.h"
#import "DocumentPreference+Additions.h"
#import "NSWindow+Additions.h"
#import "NPCategoriesArrayController.h"

@interface NPDocument ()

// Document handling
//- (void)savePreferences;
- (void)noticeChanges;
//- (void)loadPreferences;
- (void)cleanup;
//// Data handling
//- (NSArray *)selectedIDsInController:(NSArrayController *)controller;
// Categories handling
- (NSArray *)selectedCategoryIDs;
// Notes handling
- (NSArray *)selectedNoteIDs;
// Windows handling
- (NPMainWindowController *)mainWindowController;
- (NSWindowController *)keyWindowController;
// Interface handling
//- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width;
//- (void)setSplitterFrames;

// Bool keeping track of actual text editing, to be used by TextDidEndEditing to trigger data update
@property (readwrite) BOOL noteTextEdited;

@end

@implementation NPDocument

- (id)init
{
    self = [super init];
    if (self) {
        // Add your subclass-specific initialization here.
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(cleanup)
                                                     name:NSApplicationWillTerminateNotification
                                                   object:nil];
    }
    return self;
}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)saveDocument:(id)sender
{
    
    // make sure we have noticed the changes
    [self noticeChanges];
    
    [super saveDocument:sender];
    
}

//- (void)saveToURL:(NSURL *)url
//           ofType:(NSString *)typeName
// forSaveOperation:(NSSaveOperationType)saveOperation
//completionHandler:(void (^)(NSError *))completionHandler
//{
//
//    // make sure we have noticed the changes
//    [self noticeChanges];
//    
//    [super saveToURL:url
//              ofType:typeName
//    forSaveOperation:saveOperation
//   completionHandler:completionHandler];
//    
//}

- (BOOL)writeSafelyToURL:(NSURL *)absoluteURL
				  ofType:(NSString *)typeName
		forSaveOperation:(NSSaveOperationType)saveOperation
				   error:(NSError **)outError
{
    
    // make sure we have noticed the changes
    [self noticeChanges];
    
    return [super writeSafelyToURL:absoluteURL
                     ofType:typeName
           forSaveOperation:saveOperation
                      error:outError];
    
}

//- (void)close
//{
//
//    [self cleanup];
//
//}

- (void)canCloseDocumentWithDelegate:(id)delegate shouldCloseSelector:(SEL)shouldCloseSelector contextInfo:(void *)contextInfo
{
    
    [self cleanup];
    
    [super canCloseDocumentWithDelegate:delegate
                    shouldCloseSelector:shouldCloseSelector
                            contextInfo:contextInfo];
    
}

//- (NSString *)windowNibName
//{
//    // Override returning the nib file name of the document
//    // If you need to use a subclass of NSWindowController or if your document supports multiple NSWindowControllers, you should remove this method and override -makeWindowControllers instead.
//    return @"NPDocument";
//}

- (void)makeWindowControllers
{
	// we want our custom window controller to be set
	[self addWindowController:[[NPMainWindowController alloc] init]];
    
    NSLog(@"Ubiquitous URL: %@", [[NSFileManager defaultManager] URLForUbiquityContainerIdentifier:nil]);
    
}

//- (void)windowControllerDidLoadNib:(NSWindowController *)aController
//{
//    [super windowControllerDidLoadNib:aController];
//    // Add any code here that needs to be executed once the windowController has loaded the document's window.
//    
//    aController.shouldCascadeWindows = NO;
//    
//    [self loadPreferences];
//
//}

//- (BOOL)isDocumentEdited
//{
//    
//    return [super isDocumentEdited] || self.appTerminating;
//    
//}

+ (BOOL)autosavesInPlace
{
    return YES;
}

//- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)outError
//{
//
//    if ([super readFromURL:absoluteURL ofType:typeName error:outError]) {
//        return YES;
//    }
//    
//    return NO;
//    
//}

#pragma mark - Document handling

- (void)cleanup;
{
    
    [[self mainWindowController] documentClosing];
    
    //    [self savePreferences];
    
    //    if (!clean) {
    //        // we're about to close this document but we have to do some housekeeping
    //        //        NSLog(@"cleaning");
    //        //        NSLog(@"DB open %d", [mDB isOpen]);
    //
    //        clean = YES;
    //
    //        // save prefs
    //        [self savePreferences];
    //
    //        // close subwindows
    //        [self closeAllNoteWindows];
    //
    //        // Save & Close
    //        if ([self isDocumentEdited]) {
    //            // if document is still marked as edited, save it now
    //            [self saveNote];
    //        }
    //
    //        // some housekeeping on the DB
    //        [self cleanDB];
    //        [mDB close];
    //
    //        // unregister as an observer
    //        [[NSNotificationCenter defaultCenter] removeObserver:self];
    //
    //        // unregister as observer of the notes splitter visibility status
    //        [noteSplitter removeObserver:self
    //                          forKeyPath:@"listsHidden"];
    //
    //        // unregister as observer of the lists selection
    //        [tableCategoriesController removeObserver:self
    //                                       forKeyPath:@"selectionIndex"];
    //
    //        [tableNotesController removeObserver:self
    //                                  forKeyPath:@"selectionIndex"];
    //        [tableNotesController removeObserver:self
    //                                  forKeyPath:@"selectionIndexes"];
    //
    //        // unregister as observer of the User Defaults
    //        [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileTypeKey];
    //        [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileEncodingKey];
    //    
    //        
    //        
    //    }
    
}

//- (void)savePreferences
//{
//	
//    NPMainWindowController *mainWindowController = [self mainWindowController];
//    
//	NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    
//    NSTextView *noteText = mainWindowController.noteText;
//	
//	[userDefaults setBool:[noteText smartInsertDeleteEnabled] forKey:@"smartCopyPaste"];
//	[userDefaults setBool:[noteText isAutomaticQuoteSubstitutionEnabled] forKey:@"smartQuotes"];
//	[userDefaults setBool:[noteText isAutomaticLinkDetectionEnabled] forKey:@"smartLinks"];
//	[userDefaults setBool:[noteText isContinuousSpellCheckingEnabled] forKey:@"checkSpelling"];
//	[userDefaults setBool:[noteText isGrammarCheckingEnabled] forKey:@"checkGrammar"];
//    [userDefaults setBool:[noteText isAutomaticTextReplacementEnabled] forKey:@"textReplacement"];
//    [userDefaults setBool:[noteText isAutomaticDashSubstitutionEnabled] forKey:@"smartDashes"];
//    [userDefaults setBool:[noteText isAutomaticSpellingCorrectionEnabled] forKey:@"autoCorrectSpelling"];
//		
//    // store preferences on a DB basis
//	
//	// the subwindows
//    
////	NSArray *orderedWindows = [NSApp orderedWindows];
////	
////	NSArray *windowControllers = [self windowControllers];
////	NSMutableArray *windowsArray = [NSMutableArray arrayWithCapacity:[windowControllers count] - 1];
////	NSUInteger i, count = [windowControllers count];
////	for (i = 1; i < count; i++) {
////		NoteWindowController *windowController = [windowControllers objectAtIndex:i];
////		[windowsArray addObject:[NSDictionary dictionaryWithObjectsAndKeys:
////								 [NSNumber numberWithInteger:[windowController noteID]], @"noteID",
////								 [[windowController window] stringWithSavedFrame], @"windowFrame",
////								 [NSNumber numberWithInteger:[orderedWindows indexOfObject:[windowController window]]], @"windowOrder",
////								 [NSNumber numberWithBool:[[windowController window] isMiniaturized]], @"windowMinimized", nil]];
////	}
////	
////	NSData *windowsArrayData = [NSKeyedArchiver archivedDataWithRootObject:windowsArray];
////	[prefs setPrefBlobValue:windowsArrayData
////					forType:@"Window"
////				   withName:@"SubWindows"];
//    
//	// the window frame
//    [DocumentPreference setPrefString:[[self mainWindow] stringWithSavedFrame]
//                              forType:@"Window"
//                             withName:@"Frame"
//               inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefStringValue:[[self mainWindow] stringWithSavedFrame] forType:@"Window" withName:@"Frame"];
//	
//	// the Lists Frames
//    NSArray *splitViewPanes = self.mainWindowController.splitView.subviews;
//    
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:0] frame])
//                              forType:@"Splitter"
//                             withName:@"CategoriesFrame"
//               inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"CategoriesFrame"];
//	
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:1] frame])
//                              forType:@"Splitter"
//                             withName:@"NotesFrame"
//               inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"NotesFrame"];
//	
//	// the collapsed status
////	[prefs setPrefBoolValue:[noteSplitter listsHidden] forType:@"Sidebar" withName:@"ListHidden"];
//	
//	// the Main frames
////	rectString = NSStringFromRect([[listsView superview] frame]);
////	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"ListsFrame"];
//	
//    [DocumentPreference setPrefString:NSStringFromRect([[splitViewPanes objectAtIndex:2] frame])
//                              forType:@"Splitter"
//                             withName:@"NoteTextFrame"
//               inManagedObjectContext:self.managedObjectContext];
////	rectString = NSStringFromRect([noteView frame]);
////	[prefs setPrefStringValue:rectString forType:@"Sidebar" withName:@"NoteTextFrame"];
//	
//	// categories sidebar prefs
//    [DocumentPreference setPrefBoolean:mainWindowController.showNoCategory
//                              forType:@"Sidebar"
//                             withName:@"ShowNoCategory"
//               inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBoolValue:showNoCategory forType:@"Sidebar" withName:@"ShowNoCategory"];
//    [DocumentPreference setPrefBoolean:mainWindowController.showLastImport
//                               forType:@"Sidebar"
//                              withName:@"ShowLastImport"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBoolValue:showLastImport forType:@"Sidebar" withName:@"ShowLastImport"];
//	    
//	// notes list prefs
//    [DocumentPreference setPrefString:[mainWindowController.notesTable saveColumnsString]
//                              forType:@"Sidebar"
//                             withName:@"NotesColumns"
//               inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefStringValue:[tableNotesController saveColumnsString]
////					  forType:@"Sidebar" withName:@"NotesColumns"];
//    [DocumentPreference setPrefBoolean:mainWindowController.showNoteCreatedColumn
//                               forType:@"Sidebar"
//                              withName:@"ShowNoteCreatedColumn"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBoolValue:showNoteCreatedColumn
////					forType:@"Sidebar" withName:@"NotesCreatedColumnVisible"];
//    [DocumentPreference setPrefBoolean:mainWindowController.showNoteModifiedColumn
//                               forType:@"Sidebar"
//                              withName:@"ShowNoteModifiedColumn"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBoolValue:showNoteModifiedColumn
////					forType:@"Sidebar" withName:@"NotesModifiedColumnVisible"];
//	
//	// sort prefs
//	NSData *sortDescriptorsData;
//	
//	// categories sort
//	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[mainWindowController.categoriesController sortDescriptors]];
//	//NSLog(@"sort data: %@", sortDescriptorsData);
//    [DocumentPreference setPrefBlob:sortDescriptorsData
//                            forType:@"Sidebar"
//                           withName:@"CategoriesSortDescriptors"
//             inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"CategoriesSortDescriptors"];
//    
//	// notes sort
//	sortDescriptorsData = [NSKeyedArchiver archivedDataWithRootObject:[mainWindowController.notesController sortDescriptors]];
//	//NSLog(@"sort data: %@", sortDescriptorsData);
//    [DocumentPreference setPrefBlob:sortDescriptorsData
//                            forType:@"Sidebar"
//                           withName:@"NotesSortDescriptors"
//             inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBlobValue:sortDescriptorsData forType:@"Sidebar" withName:@"NotesSortDescriptors"];
//    
//	// search mode (1 simple, 2 regex)
//    [DocumentPreference setPrefInteger:self.searchMode
//                               forType:@"Find"
//                              withName:@"SearchMode"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefIntegerValue:searchMode forType:@"Find" withName:@"SearchMode"];
//	// search style (1 found notes, 2 wrap around)
//    [DocumentPreference setPrefInteger:self.searchStyle
//                               forType:@"Find"
//                              withName:@"SearchStyle"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefIntegerValue:searchStyle forType:@"Find" withName:@"SearchStyle"];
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
////	[prefs setPrefIntegerValue:[[scopeMatrix selectedCell] tag] forType:@"Find" withName:@"SearchScope"];
//	
//	// cursor persistence
////	BOOL setSelection = NO;
////	if ([notesArray count] != [[mDB notes] recordCount]) {
////		setSelection = YES;
////		[self setSelectionFlag:YES];
////	}
////	[prefs setPrefBoolValue:setSelection forType:@"Notes" withName:@"SqlQuery"];
//    
//	// Current category id
//    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedCategoryIDs]]
//                            forType:@"Notes"
//                           withName:@"Categories"
//             inManagedObjectContext:self.managedObjectContext];
//    
//	// Current note id
//    [DocumentPreference setPrefBlob:[NSKeyedArchiver archivedDataWithRootObject:[self selectedNoteIDs]]
//                            forType:@"Notes"
//                           withName:@"List"
//             inManagedObjectContext:self.managedObjectContext];
//	
//	// ruler status
//    [DocumentPreference setPrefBoolean:[noteText isRulerVisible]
//                               forType:@"Notes"
//                              withName:@"RulerVisible"
//                inManagedObjectContext:self.managedObjectContext];
////	[prefs setPrefBoolValue:[noteText isRulerVisible] forType:@"Notes" withName:@"RulerVisible"];
//	
//}

//- (void)loadPreferences
//{
//    
//    NPMainWindowController *mainWindowController = [self mainWindowController];
//	
//	// the window settings
//    NSString *savedWindowFrame = [DocumentPreference prefStringForType:@"Window"
//                                                              withName:@"Frame"
//                                                          defaultValue:nil
//                                                inManagedObjectContext:self.managedObjectContext];
////	NSString *savedWindowFrame = [prefs prefStringValue:@"Window" withName:@"Frame" defaultValue:nil];
//	//NSLog(@"Window frame: %@", savedWindowFrame);
//	if (savedWindowFrame) {
//		NSWindow *mainWindow = [self mainWindow];
//		[mainWindow setFrameFromString:savedWindowFrame];
//		// ensure window visibility
//		[mainWindow validateWindowPosition];
//	}
//    
//	// the category list settings
////	[self setShowNoCategory:[prefs prefBoolValue:@"Sidebar" withName:@"ShowNoCategory" defaultValue:NO]];
////	[self setShowLastImport:[prefs prefBoolValue:@"Sidebar" withName:@"ShowLastImport" defaultValue:NO]];
//	
//	// the notes list settings
////	[self setShowNoteCreatedColumn:[prefs prefBoolValue:@"Sidebar"
////											   withName:@"NotesCreatedColumnVisible"
////										   defaultValue:YES]];
////	[self setShowNoteModifiedColumn:[prefs prefBoolValue:@"Sidebar"
////												withName:@"NotesModifiedColumnVisible"
////											defaultValue:YES]];
//    [mainWindowController.notesTable setColumns:[DocumentPreference prefStringForType:@"Sidebar"
//                                                             withName:@"NotesColumns"
//                                                         defaultValue:nil
//                                               inManagedObjectContext:self.managedObjectContext]];
////	[tableNotesController setColumns:[prefs prefStringValue:@"Sidebar" withName:@"NotesColumns" defaultValue:nil]];
//	
//	// sort prefs
//	NSData *sortDescriptorsData = nil;
//	NSArray *sortDescriptors = nil;
//    
//	// categories sort
//	
//	// try to retrieve them from prefs
//    sortDescriptorsData = [DocumentPreference prefBlobForType:@"Sidebar"
//                                                     withName:@"CategoriesSortDescriptors"
//                                                 defaultValue:nil
//                                       inManagedObjectContext:self.managedObjectContext];
////	sortDescriptorsData = [prefs prefBlobValue:@"Sidebar" withName:@"CategoriesSortDescriptors" defaultValue:nil];
//	if (sortDescriptorsData) {
//		//NSLog(@"sort data: %@", sortDescriptorsData);
//        @try {
//            sortDescriptors = [NSKeyedUnarchiver unarchiveObjectWithData:sortDescriptorsData];
//        }
//        @catch (NSException *exception) {
//            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
//                sortDescriptors = nil;
//            }
//        }
//    }
//	
//	if (!sortDescriptors) {
//		// create a default descriptor
//		NPCategoriesArraySortDescriptor *defaultSort = [[NPCategoriesArraySortDescriptor alloc] initWithKey:@"categoryName"
//																							   ascending:YES
//																								selector:@selector(localizedCaseInsensitiveCompare:)];
//		sortDescriptors = [NSArray arrayWithObject:defaultSort];
//	}
//    
//	// this will trigger a change so lock change trigger
////	BOOL wasRearrangingList = rearrangingList;  // save lock status
////	rearrangingList = YES;
//	[mainWindowController.categoriesController setSortDescriptors:sortDescriptors];
////	rearrangingList = wasRearrangingList;
//	
//	// reset props
//	sortDescriptorsData = nil;
//	sortDescriptors = nil;
//    
//	// notes sort
//    sortDescriptorsData = [DocumentPreference prefBlobForType:@"Sidebar"
//                                                     withName:@"NotesSortDescriptors"
//                                                 defaultValue:nil
//                                       inManagedObjectContext:self.managedObjectContext];
////	sortDescriptorsData = [prefs prefBlobValue:@"Sidebar" withName:@"NotesSortDescriptors" defaultValue:sortDescriptorsData];
//	if (sortDescriptorsData) {
//		//NSLog(@"sort data: %@", sortDescriptorsData);
//        @try {
//            sortDescriptors = [NSKeyedUnarchiver unarchiveObjectWithData:sortDescriptorsData];
//        }
//        @catch (NSException *exception) {
//            if ([exception.name isEqualToString:NSInvalidArchiveOperationException]) {
//                sortDescriptors = nil;
//            }
//        }
//	}
//	
//	if (!sortDescriptors || [sortDescriptors count] == 0) {
//		// create a default descriptor
//		NPNotesArraySortDescriptor *defaultSort = [[NPNotesArraySortDescriptor alloc] initWithKey:@"noteTitle"
//                                                                                     ascending:YES
//                                                                                      selector:@selector(localizedCaseInsensitiveCompare:)];
//		sortDescriptors = [NSArray arrayWithObject:defaultSort];
//	}
//	
//	// this will trigger a change so lock change trigger
////	wasRearrangingList = rearrangingList;  // save lock status
////	rearrangingList = YES;
//    mainWindowController.notesController.sortDescriptors = sortDescriptors;
////	[self.notesTable setSortDescriptors:sortDescriptors];
////	rearrangingList = wasRearrangingList;
//	
//	// the splitters settings
//	[self setSplitterFrames];
//    
////	NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    
//	// ruler status
////	NSString *rulerUnits = [userDefaults objectForKey:kRulerUnitsKey];
////	[[[noteText enclosingScrollView] horizontalRulerView] setMeasurementUnits:rulerUnits];
////	[noteText setRulerVisible:[prefs prefBoolValue:@"Notes" withName:@"RulerVisible" defaultValue:NO]];
////    
////	// default font
////	NSData *defaultFontData = [userDefaults objectForKey:kDefaultFontKey];
////	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:defaultFontData];
////	defaultStringAttributes = [[NSDictionary dictionaryWithObject:defaultFont
////														   forKey:NSFontAttributeName] retain];
////	
////	// text options
////	[noteText setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
////	[noteText setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
////	[noteText setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
////	[noteText setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
////	[noteText setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
////
////	NSMethodSignature *aSignature;
////	NSInvocation *anInvocation;
////	SEL aSelector = @selector(setAutomaticTextReplacementEnabled:);
////	if ([noteText respondsToSelector:aSelector]) {
////		BOOL value = [userDefaults boolForKey:@"textReplacement"];
////		aSignature = [noteText methodSignatureForSelector:aSelector];
////		anInvocation = [NSInvocation invocationWithMethodSignature:aSignature];
////		[anInvocation setSelector:aSelector];
////		[anInvocation setTarget:noteText];
////		[anInvocation setArgument:&value atIndex:2];
////		[anInvocation invoke];
////	}
////    
////	aSelector = @selector(setAutomaticDashSubstitutionEnabled:);
////	if ([noteText respondsToSelector:aSelector]) {
////		BOOL value = [userDefaults boolForKey:@"smartDashes"];
////		aSignature = [noteText methodSignatureForSelector:aSelector];
////		anInvocation = [NSInvocation invocationWithMethodSignature:aSignature];
////		[anInvocation setSelector:aSelector];
////		[anInvocation setTarget:noteText];
////		[anInvocation setArgument:&value atIndex:2];
////		[anInvocation invoke];
////	}
////    
////	aSelector = @selector(setAutomaticSpellingCorrectionEnabled:);
////	if ([noteText respondsToSelector:aSelector]) {
////		BOOL value = [userDefaults boolForKey:@"autoCorrectSpelling"];
////		aSignature = [noteText methodSignatureForSelector:aSelector];
////		anInvocation = [NSInvocation invocationWithMethodSignature:aSignature];
////		[anInvocation setSelector:aSelector];
////		[anInvocation setTarget:noteText];
////		[anInvocation setArgument:&value atIndex:2];
////		[anInvocation invoke];
////	}
////	
////	// the find settings
////	searchMode = [prefs prefIntegerValue:@"Find" withName:@"SearchMode" defaultValue:1];
////	NSMenuItem *menuItem = [[[searchField cell] searchMenuTemplate] itemWithTag:searchMode];
////	[menuItem setState:NSOnState];
////	// update placeholder
////	[[searchField cell] setPlaceholderString:[menuItem title]];
////	searchStyle = (1|2);  // disable this pref setting [prefs prefIntegerValue:@"Find" withName:@"SearchStyle" defaultValue:(1|2)];
////	self.searchString = [prefs prefStringValue:@"Find" withName:@"SearchStr" defaultValue:nil];
////	searchScope = [prefs prefIntegerValue:@"Find" withName:@"SearchScope" defaultValue:1];
////	
////	// the subwindows
////	NSData *windowsDictionaryData = [prefs prefBlobValue:@"Window"
////												withName:@"SubWindows"
////											defaultValue:nil];
////	if (windowsDictionaryData) {
////		NSArray *windowsArray = [NSKeyedUnarchiver unarchiveObjectWithData:windowsDictionaryData];
////		if (windowsArray) {
////			// build a descriptor to sort the windows
////			NSSortDescriptor *windowsSortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"windowOrder"
////																				  ascending:NO
////																				   selector:@selector(compare:)];
////			NSArray *windowsSortDescriptorsArray = [NSArray arrayWithObject:windowsSortDescriptor];
////			[windowsSortDescriptor release];
////			
////			windowsArray = [windowsArray sortedArrayUsingDescriptors:windowsSortDescriptorsArray];
////			for (NSDictionary *windowDictionary in windowsArray) {
////				NSDictionary *noteItem = [self noteItemDictionaryForID:[[windowDictionary objectForKey:@"noteID"] integerValue]];
////				if (noteItem) {
////					NoteWindowController *noteWindowController = [self openNoteWindow:noteItem];
////					[noteWindowController setShouldCascadeWindows:NO];
////					[[noteWindowController window] setFrameFromString:[windowDictionary objectForKey:@"windowFrame"]];
////					// ensure window visibility
////					[[noteWindowController window] validateWindowPosition];
////					[noteWindowController showWindow:self];
////					if ([[windowDictionary objectForKey:@"windowMinimized"] boolValue]) {
////						[[noteWindowController window] miniaturize:self];
////					}
////                    
////				}
////			}
////		}
////		
////		//[[self mainWindow] makeKeyAndOrderFront:self];
////		
////	}
//	
//}

- (void)noticeChanges
{
    
    // make sure we have noticed the changes
    if (self.isDocumentEdited) {
        // force coredata bindings to update
        id firstResponder = self.mainWindow.firstResponder;
        [self.mainWindow makeFirstResponder:nil];
        [self.mainWindow makeFirstResponder:firstResponder];
    }

}

#pragma mark - Data handling

//// Data handling
//- (NSArray *)selectedIDsInController:(NSArrayController *)controller
//{
//    
//    NSArray *selectedObjects = controller.selectedObjects;
//    NSMutableArray *IDs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
//    for (NSManagedObject *obj in selectedObjects) {
//        [IDs addObject:obj.objectID.URIRepresentation];
//    }
//    
//    return IDs;
//    
//}

#pragma mark - Categories handling

- (NSArray *)selectedCategoryIDs
{
    
    return [[self mainWindowController] selectedCategoryIDs];
    
}

#pragma mark - Notes handling

- (NSArray *)selectedNoteIDs
{
    
    return [[self mainWindowController] selectedNoteIDs];
    
}

#pragma mark - Data handling
- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray
{
    
    if (IDArray && IDArray.count > 0) {
        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
        NSMutableArray *objects = [NSMutableArray arrayWithCapacity:IDArray.count];
        for (id url in IDArray) {
            // check if url contains the allNotesCategory identifier
            if ([url isEqualTo:kAllNotesCategoryIdentifier]) {
                id allNotesCategory = [self mainWindowController].categoriesController.allNotesCategory;
                if (allNotesCategory) {
                    [objects addObject:[self mainWindowController].categoriesController.allNotesCategory];
                }
            } else {
                NSManagedObjectID *objectID = [coordinator managedObjectIDForURIRepresentation:url];
                if (objectID) {
                    NSManagedObject *object = [self.managedObjectContext objectWithID:objectID];
                    if (object) {
                        [objects addObject:object];
                    }
                }                
            }
        }
        // make sure to return immutable array
        return [NSArray arrayWithArray:objects];
    }

    return nil;
    
}

- (void)cleanNotesDatabase
{
    
    // remove all empty notes
    NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:[Note entityName]];
    NSPredicate *emptyPredicate = [NSPredicate predicateWithFormat:@"(noteName = nil OR noteName = '' OR noteName MATCHES '^\\s*$') AND (noteText = nil OR noteText = '' OR noteText MATCHES '^\\s*$')"];
//    NSPredicate *emptyPredicate = [NSPredicate predicateWithFormat:@"noteName = '' AND noteText = ''"];
    [fetchRequest setPredicate:emptyPredicate];
    NSError *error = nil;
    NSArray *emptyNotesArray = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    if (!error && emptyNotesArray.count > 0) {
        [self.managedObjectContext.undoManager disableUndoRegistration];
        for (NSManagedObject *object in emptyNotesArray) {
            [self.managedObjectContext deleteObject:object];
        }
        [self.managedObjectContext.undoManager enableUndoRegistration];
    }
    
}

- (void)deleteNotes:(NSArray *)notesToDelete
{
    
    // delete the passed notes
    for (NSManagedObject *object in notesToDelete) {
        [self.managedObjectContext deleteObject:object];
    }
    
}

#pragma mark - Windows handling

- (NPMainWindowController *)mainWindowController
{
    
    // the first controller (the one at index 0) is the main window controller
    return (self.windowControllers.count > 0 ? self.windowControllers[0] : nil);
    
}
 
- (NSWindowController *)keyWindowController
{
    
    // iterate all controllers to find the one that controls the key window
    for (NSWindowController *windowController in [self windowControllers]) {
        
        if ([windowController isWindowLoaded] && [[windowController window] isKeyWindow]) {
            return windowController;
        }
        
    }
    
    return nil;
    
}
 
- (NSWindow *)mainWindow
{
    
    NSWindowController *mainWindowController = [self mainWindowController];
    if ([mainWindowController isWindowLoaded]) {
        // make sure to return a valid inited window
        return [mainWindowController window];
    }
    
    return nil;
    
}
 
- (NSWindow *)keyWindow
{
    
    // the window responding to keyboard
    return [[self keyWindowController] window];
    
}
 
//- (NSWindow *)windowForSheet
//{
//    
//    // show sheets on the key window
//    return [self keyWindow];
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

//- (void)setSplitterFrames
//{
//    
//    NSString *categoriesRectString = [DocumentPreference prefStringForType:@"Splitter"
//                                                        withName:@"CategoriesFrame"
//                                                    defaultValue:nil
//                                          inManagedObjectContext:self.managedObjectContext];
//    
//    if (!categoriesRectString) {
//        // likely first open, just bail out
//        return;
//    }
//    
//    NSString *notesRectString = [DocumentPreference prefStringForType:@"Splitter"
//                                                        withName:@"NotesFrame"
//                                                    defaultValue:nil
//                                          inManagedObjectContext:self.managedObjectContext];
//    
//    NSDictionary *splitterFramesDictionary = @{@"CategoriesFrame": categoriesRectString,
//                                               @"NotesFrame": notesRectString};
//    
//    [[self mainWindowController] setSplitterFramesWithDictionary:splitterFramesDictionary];
//    	
//
////	@try {
////				
////        
////        
////		// the collapsed status
////		BOOL listsHidden = [DocumentPreference prefBooleanForType:@"Splitter"
////                                                         withName:@"ListHidden"
////                                                     defaultValue:NO
////                                           inManagedObjectContext:self.managedObjectContext];
//		
//		// the splitters settings
////		NSString *rectString;
////		NSRect windowFrame, noteFrame, listsFrame, categoriesFrame, notesFrame;
////		
////		windowFrame = [[[self mainWindow] contentView] frame];
////		
////		// the Main frames
////        rectString = [DocumentPreference prefStringForType:@"Sidebar"
////                                                  withName:@"NoteTextFrame"
////                                              defaultValue:nil
////                                    inManagedObjectContext:self.managedObjectContext];
//////		rectString = [prefs prefStringValue:@"Sidebar" withName:@"NoteTextFrame" defaultValue:nil];
////		if (!rectString) {
////			// likely first open, just bail out
////			return;
////		}
////		//NSAssert(rectString, @"No note frame data available");
////		noteFrame = NSRectFromString(rectString);
////		NSAssert(NSMinX(noteFrame) >= NSMinX(windowFrame), @"Note frame left edge inconsitency");
////		NSAssert(NSMaxX(noteFrame) == NSMaxX(windowFrame), @"Note frame right edge inconsitency");
////		NSAssert(NSMaxY(noteFrame) == NSMaxY(windowFrame), @"Note frame top edge inconsitency");
////		NSAssert(NSMinY(noteFrame) == NSMinY(windowFrame), @"Note frame bottom edge inconsitency");
////		
////		rectString = [prefs prefStringValue:@"Sidebar" withName:@"ListsFrame" defaultValue:nil];
////		NSAssert(rectString, @"No lists frame data available");
////		listsFrame = NSRectFromString(rectString);
////		NSAssert(NSMinX(listsFrame) == NSMinX(windowFrame), @"Lists frame left edge inconsitency");
////		NSAssert(listsHidden ? NSMaxX(listsFrame) <= NSMaxX(windowFrame) - 1 : NSMaxX(listsFrame) == NSMinX(noteFrame) - 1, @"Lists frame right edge inconsitency");
////		NSAssert(NSMaxY(listsFrame) == NSMaxY(windowFrame), @"Lists frame top edge inconsitency");
////		NSAssert(NSMinY(listsFrame) == NSMinY(windowFrame), @"Lists frame bottom edge inconsitency");
////		
////		// the Lists Frames
////		rectString = [prefs prefStringValue:@"Sidebar" withName:@"CategoriesFrame" defaultValue:nil];
////		NSAssert(rectString, @"No categories frame data available");
////		categoriesFrame = NSRectFromString(rectString);
////		NSAssert(NSMinX(categoriesFrame) == NSMinX(windowFrame), @"Categories frame left edge inconsitency");
////		NSAssert(NSMaxX(categoriesFrame) < NSMaxX(listsFrame) && NSMaxX(categoriesFrame) <= kMaximumCategoriesListWidth, @"Categories frame right edge inconsitency");
////		NSAssert(NSMaxY(categoriesFrame) == NSMaxY(windowFrame), @"Categories frame top edge inconsitency");
////		NSAssert(NSMinY(categoriesFrame) == NSMinY(windowFrame), @"Categories frame bottom edge inconsitency");
////		
////		rectString = [prefs prefStringValue:@"Sidebar" withName:@"NotesFrame" defaultValue:nil];
////		NSAssert(rectString, @"No notes frame data available");
////		notesFrame = NSRectFromString(rectString);
////		NSAssert(NSMinX(notesFrame) == NSMaxX(categoriesFrame) + 1 , @"Notes frame left edge inconsitency");
////		NSAssert(NSMaxX(notesFrame) == NSMaxX(listsFrame), @"Notes frame right edge inconsitency");
////		NSAssert(NSMaxY(listsFrame) == NSMaxY(windowFrame), @"Notes frame top edge inconsitency");
////		NSAssert(NSMinY(listsFrame) == NSMinY(windowFrame), @"Notes frame bottom edge inconsitency");
////		
////		[noteView setFrame:noteFrame];
////		[[listsView superview] setFrame:listsFrame];
////		[[[listsView subviews] objectAtIndex:0] setFrame:categoriesFrame];
////		[[[listsView subviews] objectAtIndex:1] setFrame:notesFrame];
////		
////		if (listsHidden) {
////			[self toggleLists:self];
////		}
////		
////	}
////	@catch (NSException * e) {
////		NSLog(@"%@", [e description]);
////		return;
////	}
//    
//}

#pragma mark - Table delegate

//- (void)tableViewSelectionDidChange:(NSNotification *)notification
//{
// 
//    NSTableView *senderTable = [notification object];
//    
//    if (senderTable == self.categoriesTable) {
//        NSLog(@"Selected category: %@", [self.categoriesController.selection valueForKey:@"categoryName"]);
//    }
//
//    if (senderTable == self.notesTable) {
//        NSLog(@"Selected note: %@", [self.notesController.selection valueForKey:@"noteTitle"]);
//    }
//
//}
//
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
//        if ([theColumn.identifier isEqual: @"CreatedColumn"]) {
//            [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
//        }
//        if ([theColumn.identifier isEqual: @"ModifiedColumn"]) {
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
//        NSTableCellView *createdCell = [rowView viewAtColumn:1];
//        createdCell.textField.formatter = self.createdDateFormatter;
//        createdCell = [rowView viewAtColumn:2];
//        createdCell.textField.formatter = self.modifiedDateFormatter;
//    }
//    
//}

#pragma mark - TextField delegate

//- (void)textDidBeginEditing:(NSNotification *)aNotification
//{
//    
//    NSText *theText = aNotification.object;
//    if ([theText isEqual:self.noteText]) {
//        self.noteTextEdited = YES;
//    }
//    
//}
//
//- (void)textDidEndEditing:(NSNotification *)aNotification
//{
//
//    NSText *theText = aNotification.object;
//    if ([theText isEqual:self.noteText] && self.noteTextEdited) {
//        self.noteTextEdited = NO;
//        NSArray *notesArray = self.notesController.selectedObjects;
//        if (notesArray.count == 1) {
//            Note *note = notesArray[0];
//            [note updateNoteText:self.noteText.attributedString.string];
//        }
//    }
//
//}

//- (BOOL)control:(NSControl *)control textShouldEndEditing:(NSText *)fieldEditor
//{
//    
//    if ([control isEqual:self.noteText]) {
//        NSArray *notesArray = self.notesController.selectedObjects;
//        if (notesArray.count == 1) {
//            Note *note = notesArray[0];
//            [note updateNoteText:self.noteText.attributedString.string];
//        }
//    }
//    
//    return YES;
//    
//}

//- (BOOL)control:(NSControl *)control textView:(NSTextView *)textView doCommandBySelector:(SEL)command
//{
//    
//    NSLog(@"Command Selector: %@", NSStringFromSelector(command));
//    
//    NSView *superview = control.superview;
//    while (![superview isKindOfClass:[NPTableView class]]) {
//        superview = superview.superview;
//    }
//    
//    if (superview) {
//        NPTableView *tableView = (NPTableView *)superview;
//        if (command == @selector(insertTab:) || command == @selector(selectNextKeyView:)) {
//            [tableView.window makeFirstResponder:tableView.myNextKeyView];
//            return  YES;
//        }
//        if (command == @selector(insertBackTab:) || command == @selector(selectPreviousKeyView:)) {
//            [tableView.window makeFirstResponder:tableView.myPreviousKeyView];
//            return  YES;
//        }
//
//    }
//        
//    return NO;
//    
//}


@end
