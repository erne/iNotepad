//
//  NPDocument.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPDocument.h"
#import "NPDocumentController.h"
#import "NPMainWindowController.h"
#import "NPNoteWindowController.h"
#import "NPProgressPanelController.h"
#import "NPNote+Additions.h"
#import "NPCategoriesArrayController.h"
#import "NPPrintPanelAccessoryViewController.h"
#import "NPDocumentPreference+Additions.h"
#import "NSWindow+Additions.h"
#import "NPInfoPanelController.h"
#import "NPSavePanelController.h"
//#import "NPPasswordController.h"
//#import "NPCategoriesArraySortDescriptor.h"
//#import "NPNotesArraySortDescriptor.h"
//#import "NPTableView.h"

//#import "NPUndo.h"

@interface NPDocument ()

// Document handling
- (NPDocumentController *)documentController;
- (void)savePreferences;
- (void)saveWindowsPreferences;
- (void)loadPreferences;
- (void)cleanup;
- (void)contextDidSave:(NSNotification *)notification;
//- (void)noticeChanges;

// Security handling
- (void)setRequirePassword:(BOOL)value withPassword:(NSString *)pass;
@property (strong, nonatomic) NSString *password;
@property (strong, nonatomic) NPPasswordController *passwordController;

// Data handling
- (void)addNotes:(NSArray *)notes
  intoCategories:(NSArray *)categories
withProgressPanel:(NPProgressPanelController *)progressPanel
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;
- (void)addNotesWithDictionary:(NSDictionary *)addDictionary;
//- (NSArray *)selectedIDsInController:(NSArrayController *)controller;

//// Font handling
//- (void)handleDefaultFontChange:(NSNotification *)aNotification;

// Categories handling
- (NSArray *)selectedCategoryIDs;

// Notes handling
- (NSArray *)selectedNoteIDs;
- (NPNote *)noteFromFileURL:(NSURL *)noteURL
   inManagedObjectContext:(NSManagedObjectContext *)context
            forCategories:(NSArray *)categories;
- (NPNote *)noteFromNote:(NPNote *)note
     inManagedObjectContext:(NSManagedObjectContext *)context
              forCategories:(NSArray *)categories;

@property (readwrite, nonatomic) NPNote *primitiveObservedNote;

// export handling
- (BOOL)exportString:(NSAttributedString *)stringToExport
               toURL:(NSURL *)noteURL
              asType:(NSString *)type;

- (NSString *)exportNote:(NPNote *)note
                   toURL:(NSURL *)noteURL
                  asType:(NSString *)typeUTI;

- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel;

- (NSString *)preferredExportTypeForNote:(NPNote *)note;

// Import Handling
- (void)importNotesAtFlattenedURLs:(NSArray *)URLs
                    intoCategories:(NSArray *)categories
                 completionHandler:(void (^)(NSArray *importedNotes))completionHandler;
- (void)importNotesWithDictionary:(NSDictionary *)importDictionary;
- (void)importNotesAtURLS:(NSArray *)URLs
           intoCategories:categories
        withProgressPanel:(NPProgressPanelController *)progressPanel
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// Windows handling
//- (NPMainWindowController *)mainWindowController;
- (NSWindowController *)keyWindowController;
- (NPNoteWindowController *)noteWindowControllerForNote:(NPNote *)note;
- (NPNoteWindowController *)openNoteWindow:(NPNote *)note;
- (NSArray *)providersForNote:(NPNote *)note;

// Interface handling
- (BOOL)noteInfoNeeded;
//- (void)updateNoteInfoForNotes:(NSArray *)notes
//                  withProvider:(id <NPNoteDataProvider>)noteDataProvider;
//- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter forWidth:(double)width;
//- (void)setSplitterFrames;

@property (readwrite, nonatomic) NSDictionary *noteInfo;

// Bool keeping track of actual text editing, to be used by TextDidEndEditing to trigger data update
@property (readwrite) BOOL noteTextEdited;

// status handling
@property (readwrite, nonatomic) BOOL preferencesInited;

@end

// text types
NSString * const kSimpleTextType = @"com.apple.traditional-mac-plain-text";
NSString * const kWord97Type = @"com.microsoft.word.doc";
NSString * const kWord2007Type = @"org.openxmlformats.wordprocessingml.document";
NSString * const kWord2003XMLType = @"com.microsoft.word.wordml";
NSString * const kOpenDocumentTextType = @"org.oasis-open.opendocument.text";

NSString * const NPDocumentActivateNotification = @"NPDocumentActivateNotification";
NSString * const NPDocumentDeactivateNotification = @"NPDocumentDeactivateNotification";

static void* const KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED = (void *)@"KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED";
static void* const KVO_CONTEXT_EXPORT_FILE_TYPE_CHANGED = (void *)@"KVO_CONTEXT_EXPORT_FILE_TYPE_CHANGED";
static void* const KVO_CONTEXT_EXPORT_FILE_ENCODING_CHANGED = (void *)@"KVO_CONTEXT_EXPORT_FILE_ENCODING_CHANGED";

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
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(contextDidSave:)
                                                     name:NSManagedObjectContextDidSaveNotification
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(cleanup)
                                                     name:NSApplicationWillTerminateNotification
                                                   object:nil];
        
        // the preferences for type & encoding
        self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
        self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];

        // observe the user defaults for changes in file type and encoding preferences
		[[NSUserDefaults standardUserDefaults] addObserver:self
                                                forKeyPath:kExportFileTypeKey
                                                   options:NSKeyValueObservingOptionNew
                                                   context:KVO_CONTEXT_EXPORT_FILE_TYPE_CHANGED];
		[[NSUserDefaults standardUserDefaults] addObserver:self
                                                forKeyPath:kExportFileEncodingKey
                                                   options:NSKeyValueObservingOptionNew
                                                   context:KVO_CONTEXT_EXPORT_FILE_ENCODING_CHANGED];

//        [self.managedObjectContext setUndoManager:[[NPUndo alloc] init]];
//        [super setUndoManager:self.managedObjectContext.undoManager];
    }
    
    return self;
    
}

- (void)dealloc
{
    
    // unregister as an observer
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    // unregister as observer of the User Defaults
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileTypeKey];
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileEncodingKey];
    
    [self.observedNote removeObserver:self forKeyPath:@"noteTitle"];
    [self.observedNote removeObserver:self forKeyPath:@"noteText"];
    [self.observedNote removeObserver:self forKeyPath:@"categories"];
    
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED) {
        [self updateNoteInfo];
        
    } else  if (context == KVO_CONTEXT_EXPORT_FILE_TYPE_CHANGED) {
        self.formatForExport = [change objectForKey:NSKeyValueChangeNewKey];
        
    } else if (context == KVO_CONTEXT_EXPORT_FILE_ENCODING_CHANGED) {
        self.encodingForExport = [[change objectForKey:NSKeyValueChangeNewKey] unsignedIntegerValue];
        
    } else {
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }

}

//- (void)saveDocument:(id)sender
//{
//    
//    // make sure we have noticed the changes
////    [self noticeChanges];
//    
//    [super saveDocument:sender];
//    
//}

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

//- (BOOL)writeSafelyToURL:(NSURL *)absoluteURL
//				  ofType:(NSString *)typeName
//		forSaveOperation:(NSSaveOperationType)saveOperation
//				   error:(NSError **)outError
//{
//    
//    // make sure we have noticed the changes
//    [self noticeChanges];
//    
//    return [super writeSafelyToURL:absoluteURL
//                     ofType:typeName
//           forSaveOperation:saveOperation
//                      error:outError];
//    
//}

//- (void)close
//{
//
//    [self cleanup];
//
//}

//- (BOOL)revertToContentsOfURL:(NSURL *)inAbsoluteURL ofType:(NSString *)inTypeName error:(NSError **)outError
//{
//    
//    [[self mainWindowController] documentReverting];
//    
//    return [super revertToContentsOfURL:inAbsoluteURL ofType:inTypeName error:outError];
//    
//}

- (void)canCloseDocumentWithDelegate:(id)delegate shouldCloseSelector:(SEL)shouldCloseSelector contextInfo:(void *)contextInfo
{

    [self cleanup];
    
    [super canCloseDocumentWithDelegate:delegate
                    shouldCloseSelector:shouldCloseSelector
                            contextInfo:contextInfo];
    
}

//- (void)shouldCloseWindowController:(NSWindowController *)windowController delegate:(id)delegate shouldCloseSelector:(SEL)shouldCloseSelector contextInfo:(void *)contextInfo
//{
//   
//    [[self mainWindowController] documentClosing];
//
//    [super shouldCloseWindowController:windowController
//                              delegate:delegate
//                   shouldCloseSelector:shouldCloseSelector
//                           contextInfo:contextInfo];
//    
//}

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

    [self loadPreferences];
    
	[[self mainWindow] performSelector:@selector(makeKeyAndOrderFront:) withObject:self afterDelay:0.1];

//    NSLog(@"Ubiquitous URL: %@", [[NSFileManager defaultManager] URLForUbiquityContainerIdentifier:nil]);
    
}

//- (void)addWindowController:(NSWindowController *)windowController
//{
//    
//    [super addWindowController:windowController];
//    
//    if (self.preferencesInited) {
//        [self performSelector:@selector(saveWindowsPreferences) withObject:nil afterDelay:0.5];
//    }
//
//}

//- (void)removeWindowController:(NSWindowController *)windowController
//{
//    
//    [super removeWindowController:windowController];
//    
//    [self saveWindowsPreferences];
//    
//}

//- (void)windowControllerDidLoadNib:(NSWindowController *)aController
//{
//
//    [super windowControllerDidLoadNib:aController];
//    
//    // Add any code here that needs to be executed once the windowController has loaded the document's window.
//    
//    // set up a context for preferences
//    self.prefsContext = [[NSManagedObjectContext alloc] init];
//    [self.prefsContext setPersistentStoreCoordinator:[self.managedObjectContext persistentStoreCoordinator]];
//    self.prefsContext.undoManager = nil;
//    
////	// Observe the preferences change
////	[[NSNotificationCenter defaultCenter] addObserver:self
////											 selector:@selector(handleDefaultFontChange:)
////												 name:kDefaultFontChangeNotification
////											   object:nil];
//    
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

- (void)autosaveWithImplicitCancellability:(BOOL)autosavingIsImplicitlyCancellable
                         completionHandler:(void (^)(NSError *))completionHandler
{
    
    [super autosaveWithImplicitCancellability:autosavingIsImplicitlyCancellable
                            completionHandler:completionHandler];
    
}

- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)outError
{

    if ([super readFromURL:absoluteURL ofType:typeName error:outError]) {
        
        // set up a context for preferences
        self.prefsContext = [[NSManagedObjectContext alloc] init];
        [self.prefsContext setPersistentStoreCoordinator:[self.managedObjectContext persistentStoreCoordinator]];
        self.prefsContext.undoManager = nil;

        // Security prefs
        self.requirePassword = [NPDocumentPreference prefBooleanForType:@"Security"
                                                             withName:@"RequirePassword"
                                                         defaultValue:NO
                                               inManagedObjectContext:self.prefsContext];
        self.password = [NPDocumentPreference prefStringForType:@"Security"
                                                     withName:@"Password"
                                                 defaultValue:nil
                                       inManagedObjectContext:self.prefsContext];
        
        if (self.requirePassword) {
            if (!self.passwordController) {
                self.passwordController = [[NPPasswordController alloc] init];
            }
            
            if (![self.passwordController askPassword:self.password]) {
                if ( outError != NULL ) {
                    // pass a meaningful error to caller
                    NSDictionary *errorDictionary = [NSDictionary dictionaryWithObjectsAndKeys:NSLocalizedString(@"Can't open this notes file.", @"Can't open file"), NSLocalizedDescriptionKey,
                                                     NSLocalizedString(@"Sorry, the password you entered is incorrect.", @"Incorrect password"), NSLocalizedFailureReasonErrorKey, nil];
                    *outError = [NSError errorWithDomain:NSOSStatusErrorDomain code:666 userInfo:errorDictionary];
                }
                
                [self close];
                return NO;
                
            }
            
        }
        
        return YES;

    };
    
    return NO;
    
}

//- (void)objectDidBeginEditing:(id)editor
//{
//    
//    [super objectDidBeginEditing:editor];
//    
//}
//
//- (void)objectDidEndEditing:(id)editor
//{
//    
//    [super objectDidEndEditing:editor];
//    
//}

#pragma mark - Document handling

- (NPDocumentController *)documentController
{
    
    return (NPDocumentController *)[NSDocumentController sharedDocumentController];
    
}

- (void)contextDidSave:(NSNotification *)notification
{
    
    NSManagedObjectContext *context = notification.object;
    
    // be sure the notification comes not from our managedObjectContext but pertains to our persistentStoreCoordinator
    if (context != self.managedObjectContext
        && context.persistentStoreCoordinator == self.managedObjectContext.persistentStoreCoordinator
        && context != self.prefsContext) {
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        [self.managedObjectContext mergeChangesFromContextDidSaveNotification:notification];
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
    }
    
}

- (void)cleanup;
{
    
//    [[self mainWindowController] documentClosing];
    
//    // unregister as an observer
//    [[NSNotificationCenter defaultCenter] removeObserver:self];
//    
//    // unregister as observer of the User Defaults
//    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileTypeKey];
//    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kExportFileEncodingKey];

    [self savePreferences];
    
//    [self closeAllNoteWindows];
    
}

- (void)savePreferences
{

    // store preferences on a DB basis
    
    [self saveWindowsPreferences];
	
//	// the subwindows
//    
//	NSArray *orderedWindows = [NSApp orderedWindows];
//	
//	NSArray *windowControllers = [self windowControllers];
//    NSUInteger count = windowControllers.count;
//    if (count == 0) {
//        // really weird, bail out
//        return;
//    }
//    
//    windowControllers = [windowControllers subarrayWithRange:NSMakeRange(1, count - 1)];
//    count = windowControllers.count;
//	NSMutableArray *windowsArray = [NSMutableArray arrayWithCapacity:count];
//    for (NPNoteWindowController *windowController in windowControllers) {
//        [windowsArray addObject:@{@"noteID" : windowController.noteItem.objectID.URIRepresentation,
//         @"windowFrame" : [windowController.window stringWithSavedFrame],
//         @"windowOrder" : @([orderedWindows indexOfObject:windowController.window]),
//         @"windowMinimized" : @([windowController.window isMiniaturized])}];
//    }
//    
////	NSUInteger i, count = [windowControllers count];
////	for (i = 1; i < count; i++) {
////		NPNoteWindowController *windowController = [windowControllers objectAtIndex:i];
////        
////        [windowsArray addObject:@{@"noteID" : windowController.noteItem.objectID.URIRepresentation,
////         @"windowFrame" : [windowController.window stringWithSavedFrame],
////         @"windowOrder" : @([orderedWindows indexOfObject:windowController.window]),
////         @"windowMinimized" : @([windowController.window isMiniaturized])}];
////        
////	}
//	
//	NSData *windowsArrayData = [NSKeyedArchiver archivedDataWithRootObject:windowsArray];
//    [DocumentPreference setPrefBlob:windowsArrayData
//                              forType:@"Window"
//                             withName:@"SubWindows"
//               inManagedObjectContext:self.managedObjectContext];
//    
//    // make sure prefs get saved in context
//    [self.managedObjectContext save:nil];

    
}

- (void)saveWindowsPreferences
{
    
    // the subwindows
    NSArray *orderedWindows = [NSApp orderedWindows];
	
	NSArray *windowControllers = [self windowControllers];
    NSUInteger count = windowControllers.count;
    if (count == 0) {
        // really weird, bail out
        return;
    }
    
    // strip first controller which is Main Window
    windowControllers = [windowControllers subarrayWithRange:NSMakeRange(1, count - 1)];
    count = windowControllers.count;
	NSMutableArray *windowsArray = [NSMutableArray arrayWithCapacity:count];
    for (NPNoteWindowController *windowController in windowControllers) {
        [windowsArray addObject:@{@"noteID" : windowController.noteItem.objectID.URIRepresentation,
                                  @"windowFrame" : [windowController.window stringWithSavedFrame],
                                  @"windowOrder" : @([orderedWindows indexOfObject:windowController.window]),
                                  @"windowMinimized" : @([windowController.window isMiniaturized])}];
    }
    
	NSData *windowsArrayData = [NSKeyedArchiver archivedDataWithRootObject:windowsArray];
    [NPDocumentPreference setPrefBlob:windowsArrayData
                            forType:@"Window"
                           withName:@"SubWindows"
             inManagedObjectContext:self.prefsContext];
    
    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }

}

- (void)loadPreferences
{
    
    self.checkMenu = YES;
    
    // the subwindows
    NSData *windowsArrayData = [NPDocumentPreference prefBlobForType:@"Window"
                                                               withName:@"SubWindows"
                                                           defaultValue:nil
                                                 inManagedObjectContext:self.prefsContext];
    
    if (windowsArrayData) {
        NSArray *windowsArray = [NSKeyedUnarchiver unarchiveObjectWithData:windowsArrayData];
        if (windowsArray) {
            // build a descriptor to sort the windows
            NSSortDescriptor *windowsSortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"windowOrder"
                                                                                  ascending:YES
                                                                                   selector:@selector(compare:)];
            windowsArray = [windowsArray sortedArrayUsingDescriptors:@[windowsSortDescriptor]];
            for (NSDictionary *windowDictionary in windowsArray) {
                NSManagedObjectID *noteID = [self.managedObjectContext.persistentStoreCoordinator managedObjectIDForURIRepresentation:windowDictionary[@"noteID"]];
                NSError __autoreleasing *error;
                NPNote *noteItem = (NPNote *)[self.managedObjectContext existingObjectWithID:noteID error:&error];
                if (noteItem) {
                    NPNoteWindowController *noteWindowController = [self openNoteWindow:noteItem];
                    [noteWindowController setShouldCascadeWindows:NO];
                    [noteWindowController.window setFrameFromString:windowDictionary[@"windowFrame"]];
                    // ensure window visibility
                    [noteWindowController.window validateWindowPosition];
                    [noteWindowController showWindow:self];
                    if ([windowDictionary[@"windowMinimized"] boolValue]) {
                        [[noteWindowController window] miniaturize:self];
                    }
//                    double delayInSeconds = .1;
//                    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//                    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                        // restore previous text selection
//                        [noteWindowController.noteText setSelectedRange:NSRangeFromString(windowDictionary[@"selectedRange"])];
//                    });
                } else if (error)
                    NSLog(@"Could note retrieve a note by ID. %@", error.localizedDescription);
            }
        }
        
        //[[self mainWindow] makeKeyAndOrderFront:self];
        
    }
    
//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    
//    // default font
//	NSData *data = [userDefaults objectForKey:kDefaultFontKey];
//	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//    data = [userDefaults objectForKey:kDefaultFontColorKey];
//    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchiveObjectWithData:data];
//	self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
//                                     NSForegroundColorAttributeName : defaultFontColor};

    self.preferencesInited = YES;
    
}

//- (void)handleDefaultFontChange:(NSNotification *)aNotification
//{
//    
//	// the prefs window will notify us for default note attributes change
//    NSDictionary *attributes = aNotification.userInfo;
//    
//    NSFont *defaultFont = attributes[NSFontAttributeName];
//    if (!defaultFont) {
//        defaultFont = self.defaultStringAttributes[NSFontAttributeName];
//    }
//    NSColor *defaultFontColor = attributes[NSForegroundColorAttributeName];
//    if (!defaultFontColor) {
//        defaultFontColor = self.defaultStringAttributes[NSForegroundColorAttributeName];
//    }
//    
//    self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
//                                     NSForegroundColorAttributeName : defaultFontColor};
//	
//}

//- (void)noticeChanges
//{
//    
//    // make sure we have noticed the changes
//    NSLog(@"Should be noticing changes");
//    
//    return;
//    
//    if (self.isDocumentEdited) {
//        // force coredata bindings to update
//        id firstResponder = self.mainWindow.firstResponder;
//        [self.mainWindow makeFirstResponder:nil];
//        [self.mainWindow makeFirstResponder:firstResponder];
//    }
//
//}
#pragma mark - Security handling

- (void)setRequirePassword:(BOOL)value withPassword:(NSString *)pass
{
    
	self.requirePassword = value;
	self.password = pass;
	
	// Update interface
//    [self.mainWindowController setLock:value];

	// save security prefs
	[NPDocumentPreference setPrefBoolean:value
                               forType:@"Security"
                              withName:@"RequirePassword"
                inManagedObjectContext:self.prefsContext];
    [NPDocumentPreference setPrefString:pass
                              forType:@"Security"
                             withName:@"Password"
               inManagedObjectContext:self.prefsContext];
	
    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:nil];
    }
    
}


#pragma mark - Categories handling

- (NSArray *)selectedCategoryIDs
{
    
    return [[self mainWindowController] selectedCategoryIDs];
    
}

#pragma mark - Notes handling

// public

//- (BOOL)isNoteClicked
//{
//	
//	// the clicked note, useful for fine tuning menus in bindings
//	return [[self mainWindowController] isNoteClicked];
//	
//}
//
//- (BOOL)hasAvailableNotes
//{
//    
//	// if at least 1 note is available, useful for fine tuning menus in bindings
//    return [[self mainWindowController] hasAvailableNotes];
//    
//}
//
//- (BOOL)isNoteSelected
//{
//    
//	// the selected note, useful for fine tuning menus in bindings
//    return [[self mainWindowController] isNoteSelected];
//    
//}

- (NPNote *)selectedNote
{
    
    return [[self mainWindowController] selectedNote];
    
}

- (NPNote *)observedNote
{
    
    return self.primitiveObservedNote;
    
}

- (void)setObservedNote:(NPNote *)observedNote
{
    
    if (observedNote == self.observedNote) {
        return;
    }
    
    [self.observedNote removeObserver:self forKeyPath:@"noteTitle"];
    [self.observedNote removeObserver:self forKeyPath:@"noteText"];
    [self.observedNote removeObserver:self forKeyPath:@"categories"];
    
    self.primitiveObservedNote = observedNote;
    
    [self.observedNote addObserver:self
                        forKeyPath:@"noteTitle"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];
    
    [self.observedNote addObserver:self
                        forKeyPath:@"noteText"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];
    
    [self.observedNote addObserver:self
                        forKeyPath:@"categories"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];

}

- (void)showNoteInMainWindowList:(NPNote *)note;
{

    [[self mainWindowController] selectNotes:@[note] scrollingToSelection:YES];
    
}

- (void)updateNoteInfo
{
	
	// helper method, will compute the current data provider (i.e. this class for main or the window controller holding the currently edited note) and call the designated method
	
	id <NPNoteDataProvider> noteDataProvider = (id <NPNoteDataProvider>)[self keyWindowController];
	
//	// get the frontmost window
//	NSWindowController *currentWindowController = [self keyWindowController];
//	
//	if (currentWindowController == [self mainWindowController]) {
//		// MyDocument is the provider for main window data
//		noteDataProvider = currentWindowController;
//	} else {
//		// the frontmost note window controller
//		noteDataProvider = (NoteWindowController *)currentWindowController;
//	}
	
	// call the designated method
	[self updateNoteInfoForNotes:[noteDataProvider selectedNotes]
                    withProvider:noteDataProvider];
	
}

- (void)updateNoteInfoForNotes:(NSArray *)notes
                  withProvider:(id <NPNoteDataProvider>)noteDataProvider
{
	
	if (![self noteInfoNeeded]) {
		// perform check at this designated method level so all callers can rely on it
		return;
	}
	
	// update var keeping info about note, this will be observed and used by info panel
//	[self willChangeValueForKey:@"noteInfo"];
    
	NSUInteger selectionCount = notes.count;
	
	if (selectionCount == 0) {
		// no selection makes up for an empty info
		NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
		NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
		NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"no note selected", @"no note selected"), selectionCount];
		NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
																		attributes:attributes];
		self.noteInfo = @{@"headInfo": headInfo,
                    @"linkedCategories" : @""};
		
	} else if (selectionCount > 1) {
		// more than 1 note selected, generic info needed
		NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
		NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
		NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"%d notes selected", @"multiple notes selected"), selectionCount];
		NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
                                                                        attributes:attributes];
		
        self.noteInfo = @{@"noteIcon": [NSImage imageNamed:@"MultiNotes"],
                          @"headInfo" : headInfo,
                          @"linkedCategories" : @""};
		
	} else {
		// 1 note selected, full info needed
        NPNote *noteItem = notes[0];
//		NSInteger noteID = [[[noteIDs objectAtIndex:0] objectForKey:@"noteID"] integerValue];
//		NSDictionary *noteItem = [self noteItemDictionaryForID:noteID];
		
//		if (noteItem) {
        
        self.observedNote = noteItem;
			
        // init a label string and a size to use for calculate tab indent
        NSString *label = nil;
        NSSize labelSize;
        CGFloat labelOffset = 0.0;
        
        NSFont *infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
        NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
        
        // create the attributed string for description
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateStyle:NSDateFormatterFullStyle];
        [dateFormatter setTimeStyle:NSDateFormatterNoStyle];
        [dateFormatter setDoesRelativeDateFormatting:YES];
        
        label = NSLocalizedString(@"Created:", @"Created Label");
        labelSize = [label sizeWithAttributes:attributes];
        labelOffset = labelSize.width;
        NSString *infoString = [NSString stringWithFormat:@"\t%@", label];
        infoString = [infoString stringByAppendingFormat:@"\t%@\n", [dateFormatter stringFromDate:noteItem.noteCreated]];
        
        label = NSLocalizedString(@"Modified:", @"Modified Label");
        labelSize = [label sizeWithAttributes:attributes];
        labelOffset = fmax(labelOffset, labelSize.width);
        infoString = [infoString stringByAppendingFormat:@"\t%@", label];
        infoString = [infoString stringByAppendingFormat:@"\t%@\n", [dateFormatter stringFromDate:noteItem.noteModified]];
        
        NSTextStorage *noteTextStorage = [noteDataProvider.noteTextView textStorage];
        
        label = NSLocalizedString(@"Characters:", @"Characters Label");
        labelSize = [label sizeWithAttributes:attributes];
        labelOffset = fmax(labelOffset, labelSize.width);
        infoString = [infoString stringByAppendingFormat:@"\t%@", label];
        infoString = [infoString stringByAppendingFormat:@"\t%ld\n", (unsigned long)noteTextStorage.length];
        
        label = NSLocalizedString(@"Words:", @"Words Label");
        labelSize = [label sizeWithAttributes:attributes];
        labelOffset = fmax(labelOffset, labelSize.width);
        infoString = [infoString stringByAppendingFormat:@"\t%@", label];
        infoString = [infoString stringByAppendingFormat:@"\t%ld\n", (unsigned long)noteTextStorage.words.count];
        
        label = NSLocalizedString(@"Paragraphs:", @"Paragraphs Label");
        labelSize = [label sizeWithAttributes:attributes];
        labelOffset = fmax(labelOffset, labelSize.width);
        infoString = [infoString stringByAppendingFormat:@"\t%@", label];
        infoString = [infoString stringByAppendingFormat:@"\t%ld\n", (unsigned long)noteTextStorage.paragraphs.count];
        
        CGFloat firstTabLocation = labelOffset;
        CGFloat secondTabLocation = firstTabLocation + [@" " sizeWithAttributes:attributes].width;
        NSMutableParagraphStyle *infoParagraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
        NSArray *tabStops = @[[[NSTextTab alloc] initWithType:NSRightTabStopType
                                                     location:firstTabLocation],
                              [[NSTextTab alloc] initWithType:NSLeftTabStopType
                                                     location:secondTabLocation]];
        [infoParagraphStyle setTabStops:tabStops];
        [infoParagraphStyle setFirstLineHeadIndent:0.00];
        [infoParagraphStyle setHeadIndent:secondTabLocation];
        
        attributes = @{NSFontAttributeName: infoFont,
                       NSForegroundColorAttributeName : [NSColor whiteColor],
                       NSParagraphStyleAttributeName : infoParagraphStyle};
        
        NSAttributedString *info = [[NSAttributedString alloc] initWithString:infoString attributes:attributes];
        
        // now create the attributed string for info header
        infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
        attributes = @{NSFontAttributeName: infoFont};
        NSString *noteName = noteItem.noteTitle;
        if (!noteName) {
            // if name not yet assigned use a placeholder
            noteName = NSLocalizedString(@"<New note>", @"<New note>");
        }
        NSMutableAttributedString *headInfo = [[NSMutableAttributedString alloc] initWithString:noteName
                                                                                      attributes:attributes];
        
        NSArray *linkedCategories = noteItem.categories.allObjects;
        NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:linkedCategories.count];
        
        for (NPCategory *category in linkedCategories) {
            if ([category isMemberOfClass:[NPCategory class]]) {
                [categoryNames addObject:category.categoryName];
            }
        }
        
        if (linkedCategories) {
            infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
            attributes = @{NSFontAttributeName : infoFont,
                           NSForegroundColorAttributeName : [NSColor lightGrayColor]};
            [headInfo appendAttributedString:[[NSAttributedString alloc]
                                               initWithString:[NSString stringWithFormat:@"\n%@", [categoryNames componentsJoinedByString:@"; "]]
                                               attributes:attributes]];
        }
        
        self.noteInfo = @{@"noteIcon" : [NSImage imageNamed:@"Note"],
                          @"headInfo" : headInfo,
                          @"attributedString" : info};
			
//		}		
	}
    
}

//private

- (NSArray *)selectedNoteIDs
{
    
    return [[self mainWindowController] selectedNoteIDs];
    
}

- (NPNote *)noteFromFileURL:(NSURL *)noteURL
   inManagedObjectContext:(NSManagedObjectContext *)context
            forCategories:(NSArray *)categories;
{
	
	if (!noteURL) {
		// no URL, no party
		return nil;
	}
	
	// get the URL into an attributed string
	NSAttributedString *importedString = [[NSAttributedString alloc] initWithURL:noteURL documentAttributes:NULL];
	
	if (!importedString) {
		// no valid string, bail out
		return nil;
	}
	
	// get the name for the note from the file name
	NSString *fileName = [[[noteURL path] lastPathComponent] stringByDeletingPathExtension];
    //	NSRange allRange = NSMakeRange(0, [importedString length]);
	
    //	// get the style data to be stored into the DB
    //	NSData *styleData = ([importedString containsAttachments] ?
    //						 [importedString RTFDFromRange:allRange documentAttributes:NULL] :
    //						 [importedString RTFFromRange:allRange documentAttributes:NULL]);
    
    if (self.managedObjectContext != context) {
        
        // operating in different contexts, get the categories by ID
        categories = [NPGlobalConstants getManagedObjects:categories inContext:context];
        
    }
	
	// set up a note with the imported data
    NPNote *newNote = [NPNote newNoteInManagedObjectContext:context
                                               withName:fileName
                                          forCategories:[NSSet setWithArray:categories]];
    
    //    newNote.noteName = fileName;
    [newNote setAttributedString:importedString];
    newNote.lastImportFlag = @(YES);
    
    //	NSDictionary *noteDictionary = [NSDictionary dictionaryWithObjectsAndKeys:
    //									fileName, @"noteName",
    //									[importedString string], @"note",
    //									styleData, @"noteStyles",
    //									[NSNumber numberWithBool:YES], @"lastImportFlag", nil];
	
	// pass it up
	return newNote;
	
}

- (NPNote *)noteFromNote:(NPNote *)note
  inManagedObjectContext:(NSManagedObjectContext *)context
           forCategories:(NSArray *)categories;
{
	
	if (!note) {
		// no note, no party
		return nil;
	}
    
    NSSet *categoriesSet;
    
    if (!categories) {
        // nil categories need to be handled, try to derive them from the note iteself
        categoriesSet = note.categories;
    }
    
    
    if (self.managedObjectContext != context) {
        
        // operating in different contexts, get the categories by ID
        categoriesSet = [NSSet setWithArray:[NPGlobalConstants getManagedObjects:categories inContext:context]];
        
    }
	
	// get the name for the note
	NSString *noteName = note.noteName;
	
	// set up a note with the imported data
    NPNote *newNote = [NPNote newNoteInManagedObjectContext:context
                                                   withName:noteName
                                              forCategories:categoriesSet];
    
    newNote.noteStyles = note.noteStyles;
    newNote.noteTitle = note.noteTitle;
	
	// pass it up
	return newNote;
	
}

#pragma mark - import handling

// public
- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        completionHandler:(void (^)(NSArray *))completionHandler
{
	
	NSFileManager *fileManager = [[NSFileManager alloc] init];
	// init the array to contain the flattened URLs
	NSMutableArray *flattenedURLS = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
	for (NSURL __strong *noteURL in URLs) {
		
        // alias check removed, left to caller
//        NSError * __autoreleasing error = nil;
//        
//        // check for aliases
//        NSNumber __autoreleasing *value = nil;
//        
//        if ([noteURL getResourceValue:&value
//                               forKey:NSURLIsAliasFileKey
//                                error:&error]) {
//            if (value.boolValue) {
//                // it's an alias, needs to be resolved but sandbox doesn't like it
//                // so ignore this item
//                continue;
//                
//                // any attempt to resolve aliases failed in sandbox :-(
////                NSData *bookmarkData = [NSURL bookmarkDataWithContentsOfURL:noteURL
////                                                                      error:&error];
////                if (!error) {
////                    noteURL = [NSURL URLByResolvingBookmarkData:bookmarkData
////                                                        options:NSURLBookmarkResolutionWithSecurityScope | NSURLBookmarkResolutionWithoutUI
////                                                  relativeToURL:nil
////                                            bookmarkDataIsStale:nil
////                                                          error:&error];
////                    if (!error) {
////                        // gain access to the file
//////                        [noteURL startAccessingSecurityScopedResource];
////                        
////                    } else {
////                        // some error, log it
////                        NSLog(@"Error resolving bookmark data from alias '%@': %@", noteURL.path, error.localizedDescription);
////                        // and ignore this item
////                        continue;
////                        
////                    }
////                } else {
////                    // some error, log it
////                    NSLog(@"Error getting bookmark data from alias '%@': %@", noteURL.path, error.localizedDescription);
////                }
//            }
//            
//        } else {
//            // some error, log it
//            NSLog(@"Error getting alias resource for file '%@': %@", noteURL.path, error.localizedDescription);
//            continue;
//        }

        
		// start assuming it's not a folder
		BOOL isDirectory = NO;
		
		NSString *notePath = [noteURL path];
		
        // make sure the file exists
        // this file manager method will tell if it's a folder even if it's actually a symbolic link pointing to a folder
		if ([fileManager fileExistsAtPath:notePath isDirectory:&isDirectory]) {
			NSError * __autoreleasing error = nil;
			
			// get the file's attributes
			NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:notePath error:&error];
			if (error) {
				// an error occurred, so skip this item
				continue;
			}
			
			if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
                
				// got some symbolic link so let's get the original item
				notePath = [fileManager destinationOfSymbolicLinkAtPath:notePath error:&error];
				if (error) {
					// an error occurred, so skip this item
					continue;
				}
				// set the URL to original item
				noteURL = [NSURL URLWithString:[notePath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
                
			}
            
			if (isDirectory && ![[NSWorkspace sharedWorkspace] isFilePackageAtPath:notePath]) {
				// scan a directory but not a file package
				NSArray *directoryContents = [fileManager contentsOfDirectoryAtPath:notePath error:&error];
				if (error) {
					// an error occurred, so skip this item
					continue;
				}
				for (NSString __strong *containedNote in directoryContents) {
					error = nil;
					isDirectory = NO;
					containedNote = [notePath stringByAppendingPathComponent:containedNote];
					if ([fileManager fileExistsAtPath:containedNote isDirectory:&isDirectory]) {
						if ([NPGlobalConstants fileIsInvisibleAtPath:containedNote]) {
							continue;
						}
						if (!isDirectory
							|| [[NSWorkspace sharedWorkspace] isFilePackageAtPath:containedNote]) {  // don't go too deep into folders but try to work with packages
							fileAttributes = [fileManager attributesOfItemAtPath:containedNote error:&error];
							if (error) {
								// an error occurred, so skip this item
								continue;
							}
							if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
								containedNote = [fileManager destinationOfSymbolicLinkAtPath:containedNote error:&error];
								if (error) {
									// an error occurred, so skip this item
									continue;
								}
							}
							
							// at last add the file to the array to process
							[flattenedURLS addObject:[NSURL fileURLWithPath:containedNote]];
                            
						}
					}
				}
				
			} else {
				
				// at last add the file to the array to process
				[flattenedURLS addObject:noteURL];
				
			}
			
		}
		
	}
	
	// call the designated method
	[self importNotesAtFlattenedURLs:flattenedURLS
                      intoCategories:categories
                   completionHandler:completionHandler];
	
}

- (void)importCategoriesAtURLs:(NSArray *)URLs
             completionHandler:(void (^)(NSArray *))completionHandler
{
    
    for (NSURL *folderURL in URLs) {
        // assuming we got only valid folders from caller
        
    }
    
}

// private
- (void)importNotesAtFlattenedURLs:(NSArray *)URLs
                    intoCategories:(NSArray *)categories
                 completionHandler:(void (^)(NSArray *importedNotes))completionHandler
{
	
    // sanity check
    if (!URLs) {
        return;
    }
    if (!categories) {
        categories = [[NSArray alloc] init];
    }
    
	// URLs passed by importNotesAtURLs are already flattened, i.e. referring to single files or packages
	
	if ([URLs count] > 15) {
		// if URLs to process are more than 15 , use a progress panel thread
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		
        id handler = [NSNull null];
        if (completionHandler) {
            handler = completionHandler;
        };
		[progressPanel runWithWindow:self.mainWindow
							  target:self
							selector:@selector(importNotesWithDictionary:)
					  userDictionary:@{@"URLs": URLs, @"categories": categories, @"completionHandler": handler}];
		
	} else {
		// process them straight away in main thread
		[self importNotesAtURLS:URLs
                 intoCategories:categories
			  withProgressPanel:nil
              completionHandler:completionHandler];
	}
    
}

- (void)importNotesWithDictionary:(NSDictionary *)importDictionary
{
	
	// called by progress panel with a dictionary contaning an array of URLs
	
	NPProgressPanelController *progressPanel = importDictionary[@"progressPanel"];
	NSArray *URLs = importDictionary[@"URLs"];
    NSArray *categories = importDictionary[@"categories"];
    void (^completionHandler)(NSArray *) = importDictionary[@"completionHandler"];
	
	// call the importer method with the URLs array
	[self importNotesAtURLS:URLs
             intoCategories:categories
		  withProgressPanel:progressPanel
          completionHandler:completionHandler];
	
}

- (void)importNotesAtURLS:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        withProgressPanel:(NPProgressPanelController *)progressPanel
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler
{
	
	if (progressPanel) {
		// we have a progress panel to handle
		[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
		// show the barber pole while reading the files
		[progressPanel setProgressBarValue:-1];
		[progressPanel setMessage:NSLocalizedString(@"Importing file:", @"Importing file:")];
	}
    
	// vars needed to handle the progress panel
    NSUInteger URLsCount = [URLs count];
    
    if (URLsCount == 0) {
        // no notes to add
		return;
    }

    // create a separate import context, this will gain benefits like unheard notificatios and disabled undo
    NSManagedObjectContext *importContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    NSPersistentStoreCoordinator *coordinator = [self.managedObjectContext persistentStoreCoordinator];
    [importContext setPersistentStoreCoordinator:coordinator];
//    [importContext processPendingChanges];
    importContext.undoManager = nil;

//    NSManagedObjectContext *importContext = [[NSManagedObjectContext alloc] init]; //self.managedObjectContext;
//    [importContext setPersistentStoreCoordinator:self.managedObjectContext.persistentStoreCoordinator];
//    [importContext setUndoManager:nil];
//    
//    NSMutableArray *importCategories = [NSMutableArray arrayWithCapacity:categories.count];
//    for (NSManagedObject *object in categories) {
//        [importCategories addObject:[importContext objectWithID:object.objectID]];
//    }

//    NSString *actionName;
//    if (URLsCount == 1) {
//        actionName = NSLocalizedString(@"Import Note", @"Import Note Undo");
//    } else {
//        actionName = NSLocalizedString(@"Import Notes", @"Import Notes Undo");
//    }
//    [managedObjectContext.undoManager setActionName:actionName];
    
    // reset last import flags
    [NPNote resetLastImportFlagsInManagedObjectContext:importContext];
	
    __block NSMutableArray *importNotesArray = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
    [importContext performBlockAndWait:^{

        NSUInteger count = 0;

        while (count < URLsCount) {
            if ([progressPanel stopped]) {
                // user stopped the import
                //					NSLog(@"Stop executed");
                break;
            }
            NSRange batchRange = NSMakeRange(count, MIN(15, URLsCount - count));
            NSArray *batchArray = [URLs subarrayWithRange:batchRange];
            @autoreleasepool {
                for (NSURL *noteURL in batchArray) {
                    count++;
                    if (progressPanel) {
                        // handle the progress panel
                        double delta = (count * 100)/URLsCount;
                        if (delta > [progressPanel progressBarValue]) {
                            [progressPanel setProgressBarValue:delta];
                        }
                        
                        [progressPanel setDetails:[[noteURL path] lastPathComponent]];
                        if ([progressPanel stopped]) {
                            // user stopped the import
                            //					NSLog(@"Stop executed");
                            break;
                        }
                    }
                    
                    // get the note info into a dictionary
                    NPNote *newNote = [self noteFromFileURL:noteURL
                                     inManagedObjectContext:importContext
                                              forCategories:categories];
                    
                    if (newNote) {
                        // valid note dictionary, add it to the array to process,
                        [importNotesArray addObject:newNote];
                        // break references cycles
                        [importContext refreshObject:newNote mergeChanges:YES];
                    }
                    
                }
                
                // save
                NSError * __autoreleasing error;
                [importContext save:&error];
                if (error) {
                    NSLog(@"Error saving import batch: %@", error);
                }
                
//                // saving is safe only on the main thread
//                dispatch_queue_t mainQueue = dispatch_get_main_queue();
//                if (mainQueue == dispatch_get_current_queue()) {
//                    // do it in async mode or app will hang
//                    dispatch_async(mainQueue, ^{
//                        NSError * __autoreleasing error;
//                        [importContext save:&error];
//                        if (error) {
//                            NSLog(@"Error saving import batch: %@", error);
//                        }
//                    });
//                    
//                } else {
//                    // do it in sync mode or contexts will get mangled
//                    dispatch_sync(mainQueue, ^{
//                        NSError * __autoreleasing error;
//                        [importContext save:&error];
//                        if (error) {
//                            NSLog(@"Error saving import batch: %@", error);
//                        }
//                    });
//                    
//                }
            }
        }

    }];
    
    
    
//	for (NSURL *noteURL in URLs) {
//		
//		if (progressPanel) {
//			// handle the progress panel
//			double delta = (count++ * 100)/URLsCount;
//			if (delta > [progressPanel progressBarValue]) {
//				[progressPanel setProgressBarValue:delta];
//			}
//            
//			[progressPanel setDetails:[[noteURL path] lastPathComponent]];
//			if ([progressPanel stopped]) {
//				// user stopped the import
//				//					NSLog(@"Stop executed");
//				break;
//			}
//		}
//		
//        // get the note info into a dictionary
//		Note *newNote = [self noteFromFileURL:noteURL inCategories:categories];
//		if (newNote) {
//			// valid note dictionary, add it to the array to process,
//			[importNotesArray addObject:newNote];
//		}
//        
//	}
    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}
	
//    [importContext processPendingChanges];
//    [importContext.undoManager enableUndoRegistration];

    if (completionHandler) {
        completionHandler([NPGlobalConstants getManagedObjects:importNotesArray inContext:self.managedObjectContext]);
    }
    
//	if ([importNotesArray count] > 0) {
//        
//		// add the notes to our array (not sure if actually needed)
//		[self addObjects:importNotesArray];
//        
//	}
	
}

#pragma mark - export handling

- (NSString *)preferredExportTypeForNote:(NPNote *)note
{
    
	// get data for note id
	id data = [note noteTextData];
	
	if ([data isKindOfClass:[NSAttributedString class]]) {
		// got an attributed string
		if ([(NSAttributedString *)data containsAttachments]) {
			// contains attachments so return RTFD
			return (NSString *)kUTTypeRTFD;
		} else {
			// no attachments, return RTF
			return (NSString *)kUTTypeRTF;
		}
	} else {
		// plain text
		return (NSString *)kUTTypePlainText;
	}
	
}

- (BOOL)exportString:(NSAttributedString *)stringToExport toURL:(NSURL *)noteURL asType:(NSString *)type
{
	
	// set up a dictionary for document attributes
	NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
	// set up the document type key
    attributes[NSDocumentTypeDocumentAttribute] = type;
	
	if ([type isEqualToString:NSPlainTextDocumentType]) {
		// for plain text add the encoding key
        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
	}
    
	if ([stringToExport containsAttachments] &&
		([type isEqualToString:NSHTMLTextDocumentType] ||
		 [type isEqualToString:NSMacSimpleTextDocumentType])) {
			// strip the attachments from the string or the html exporter will add the attachment files into the file wrapper folder
			NSData *RTFData = [stringToExport RTFFromRange:NSMakeRange(0, [stringToExport length])
										documentAttributes:attributes];
			stringToExport = [[NSAttributedString alloc] initWithRTF:RTFData documentAttributes:NULL];
		}
	
	// set up the file wrapper
	NSFileWrapper *noteFile = [stringToExport fileWrapperFromRange:NSMakeRange(0, [stringToExport length])
												documentAttributes:attributes
															 error:NULL];
	
	if ([type isEqualToString:NSHTMLTextDocumentType] && [noteFile isDirectory]) {
		// html exporter will create a folder wrapper with all eventual attachments files in it
		// this loop should not be necessary as we already have stripped all attachments
		for (NSFileWrapper *theFile in [[noteFile fileWrappers] allValues]) {
			if ([[[noteFile keyForFileWrapper:theFile] pathExtension] isEqualToString:@"html"]) {
				// pick the html file
				noteFile = theFile;
				break;
			}
		}
		
		// this could be enough, but just for safety we use the above loop to retrieve the html
		//noteFile = [[[noteFile fileWrappers] allValues] objectAtIndex:0];
		
	}
    
	NSNumber *extensionHidden = [[NSUserDefaults standardUserDefaults] objectForKey:@"NSNavLastUserSetHideExtensionButtonState"];
	if (extensionHidden) {
		// if we want to hide the extension we must set up a file attributes dictionary
		NSMutableDictionary *fileAttributes = [NSMutableDictionary dictionaryWithDictionary:[noteFile fileAttributes]];
		[fileAttributes setObject:extensionHidden forKey:NSFileExtensionHidden];
		[noteFile setFileAttributes:fileAttributes];
	}
    
	return [noteFile writeToURL:noteURL
						options:NSFileWrapperWritingAtomic
			originalContentsURL:nil
						  error:NULL];
	
}

- (NSString *)exportNote:(NPNote *)note toURL:(NSURL *)noteURL asType:(NSString *)typeUTI
{
	
	// set up needed vars
	NSString *type = nil, *ext = nil, *noteName = nil;
	NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
	
	if (typeUTI  && ![typeUTI isEqualToString:@"Auto"]) {
		
		// find the proper type and extension to pass for export
		if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTFD]) {
			type = NSRTFDTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTF]) {
			type = NSRTFTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeHTML]) {
			type = NSHTMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeWebArchive]) {
			type = NSWebArchiveTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kSimpleTextType]) {
			type = NSMacSimpleTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord97Type]) {
			type = NSDocFormatTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord2007Type]) {
			type = NSOfficeOpenXMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord2003XMLType]) {
			type = NSWordMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kOpenDocumentTextType]) {
			type = NSOpenDocumentTextDocumentType;
		} else {
			type = NSPlainTextDocumentType;
		}
		
		ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:typeUTI];
		
	}
    
	// set up var for data
	NSAttributedString *attributedString = nil;
	
	if (type && [type isEqualToString:NSPlainTextDocumentType]) {
		// get the plain text data into an attributed string
        NSString *noteText = note.noteText;
        if (!noteText) {
            noteText = @"";
        }
		NSData *data = [noteText dataUsingEncoding:self.encodingForExport allowLossyConversion:YES];
        
		if (!data) {
			return nil;
		}
        
		NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
        attributes[NSDocumentTypeDocumentAttribute] = type;
        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
		
		attributedString = [[NSAttributedString alloc] initWithData:data
                                                            options:attributes
                                                 documentAttributes:NULL
                                                              error:NULL];
		
	}
    
	if (!attributedString) {
		// we got no attributed string yet
		// try to get one
        
		id textData = [note noteTextData];
		
		if ([textData isKindOfClass:[NSAttributedString class]]) {
			// we got one!
			attributedString = (NSAttributedString *)textData;
			if (!type) {
				// we don't have a type explicitly set, so use RTF or RFTD as appropriate
				if ([attributedString containsAttachments]) {
					type = NSRTFDTextDocumentType;
					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTFD];
				} else {
					type = NSRTFTextDocumentType;
					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTF];
				}
			}
			
		} else {
			// we got only plain text, let's build it into an attributed string
			attributedString = [[NSAttributedString alloc]
                                initWithString:(NSString *)textData];
			if (!type) {
				// we don't have a type explicitly set, so use TXT
				type = NSPlainTextDocumentType;
				ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypePlainText];
			}
			
		}
		
	}
	
	if (attributedString) {
		// OK we got something to export
		
		NSURL *exportedNoteURL = nil;
		NSFileManager *fileManager = [[NSFileManager alloc] init];
		BOOL isDirectory = NO;
		
		if ([fileManager fileExistsAtPath:[noteURL path] isDirectory:&isDirectory] && isDirectory) {
			
			// get a name for the file
			noteName = note.noteTitle;
			
			// try to avoid overwrite existing files
			if ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [noteName stringByAppendingPathExtension:ext] : noteName)]]) {
				NSString *tempName;
				NSInteger i = 0;
				do {
					i++;
					tempName = [NSString stringWithFormat:@"%@ %ld", noteName, (long)i];
				} while ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [tempName stringByAppendingPathExtension:ext] : tempName)]]);
				noteName = tempName;
			}
            
			if (ext) {
				// add the extension if we got one
				noteName = [noteName stringByAppendingPathExtension:ext];
			}
			
			// build an URL for the file
			// replace question mark, why cannnot be done by stringByAddingPercentEscapesUsingEncoding function?
//            CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
//                                                                             (CFStringRef)noteName,
//                                                                             NULL,
//                                                                             CFSTR("?"),
//                                                                             kCFStringEncodingUTF8);
            
//			exportedNoteURL = [NSURL URLWithString:(__bridge NSString *)escapedURL
//                                     relativeToURL:noteURL];
            NSString *notePath = [noteURL.path stringByAppendingPathComponent:noteName];
            exportedNoteURL = [NSURL fileURLWithPath:notePath isDirectory:YES];
            
            // release the escapedURL
//            CFRelease(escapedURL);
            
		} else {
			
			// we already have a valid URL for the file
			noteName = [[noteURL path] lastPathComponent];
			exportedNoteURL = noteURL;
			
		}
		
		if (![self exportString:attributedString
                          toURL:exportedNoteURL
                         asType:type]) {
			// some better error handling due here
			NSLog(@"Failed to export note:'%@' to URL: %@", noteName, noteURL);
		}
		
	}
	
	return noteName;
	
}

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
	
    //	if ([self isDocumentEdited]) {
    //		[self saveNote];
    //	}
    
    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext save:nil];
    }
    
	if ([notesToExport count] > 15) {
		// use a progress panel thread if exporting more than 15 notes
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		
		NSDictionary *userDictionary;
		if (exportedFilesNames) {
			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, exportedFilesNames, nil]
														 forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", @"exportedFilesNames", nil]];
		} else {
			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, nil]
                                                         forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", nil]];
		}
		
		[progressPanel runWithWindow:[self mainWindow]
							  target:self
							selector:@selector(exportNotesWithDictionary:)
					  userDictionary:userDictionary];
		
	} else {
		// call the designated method right away on the main thread
		[self exportNotes:notesToExport
					toURL:noteURL
	   exportedFilesNames:exportedFilesNames
		withProgressPanel:nil];
	}
	
}

- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary
{
	
	// this method is called by the Progress Panel controller thread with a dictionary containing necessary info
	
	NPProgressPanelController *progressPanel = exportDictionary[@"progressPanel"];  // [exportDictionary objectForKey:@"progressPanel"];
	NSArray *notesToExport = exportDictionary[@"notesToExport"];  // [exportDictionary objectForKey:@"notesToExport"];
	NSURL *noteURL = exportDictionary[@"noteURL"];  // [exportDictionary objectForKey:@"noteURL"];
	NSMutableArray *exportedFilesNames = exportDictionary[@"exportedFilesNames"];  // [exportDictionary objectForKey:@"exportedFilesNames"];
	
	// call the designated method
	[self exportNotes:notesToExport
				toURL:noteURL
   exportedFilesNames:exportedFilesNames
	withProgressPanel:progressPanel];
	
}

- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel
{
    
	if (progressPanel) {
		// we have a progress panel to handle
		[progressPanel setWindowTitle:NSLocalizedString(@"Export", @"Export")];
		[progressPanel setMessage:NSLocalizedString(@"Exporting to file:", @"Exporting to file:")];
	}
	
	// vars needed to handle the progress panel
	NSUInteger notesCount = [notesToExport count];
	NSUInteger count = 1;
	
	for (NPNote *note in notesToExport) {
		
		// call the designated method that will return the name of exported file if successful
		NSString *noteName = [self exportNote:note
                                        toURL:noteURL
                                       asType:self.formatForExport];
		
		if (noteName) {
			// export succeeded
			if (progressPanel) {
				// handle the progress panel
				double delta = (count++*100)/notesCount;
				if (delta > [progressPanel progressBarValue]) {
					// progress bar needs update
					[progressPanel setProgressBarValue:delta];
				}
				[progressPanel setDetails:noteName];
				if ([progressPanel stopped]) {
					// user stopped the export
					//					NSLog(@"Stop executed");
					break;
				}
				
			}
			
			if (exportedFilesNames) {
				// we have an array to fill with file names
				[exportedFilesNames addObject:noteName];
			}
			
		}
		
	}
	
	if (progressPanel) {
		// handle the progress panel
		[progressPanel endProgress];
	}
	
	// reset props that may have been changed in the save panel to default
	self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
	self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
	
}

- (void)exportNotes:(NSArray *)notesToExport
{
	
	// the preferences for type & encoding
	self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
	self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
	
	if ([notesToExport count] == 1) {
		// single note export
		NPNote *note = [notesToExport objectAtIndex:0];
		NSString *preferredType = [self preferredExportTypeForNote:note];
		NSSavePanel *savePanel = [NSSavePanel savePanel];
		[savePanel setTitle:NSLocalizedString(@"Export Note", @"Export Note")];
		[savePanel setNameFieldLabel:NSLocalizedString(@"Save as:", @"Save as")];
		//[savePanel setPrompt:NSLocalizedString(@"Export", "Export note button")];
		[savePanel setCanSelectHiddenExtension:YES];
        
		BOOL addExtension = [[NSUserDefaults standardUserDefaults] boolForKey:kExportAddExtensionKey];
		
		NSString *type = [NSString stringWithString:self.formatForExport];
		
		if ([[NSWorkspace sharedWorkspace] type:type conformsToType:(NSString *)kUTTypePlainText]) {
			// for plain text
			if (addExtension) {
				// if we want to be able to add custom extension
				[savePanel setAllowsOtherFileTypes:YES];
				type = (NSString *)kUTTypePlainText;
			} else {
				// will force the text extension to be added
				[savePanel setAllowsOtherFileTypes:NO];
				type = nil;
			}
		}
		
		[savePanel setAllowedFileTypes:(type ? @[([type isEqualToString:@"Auto"] ? preferredType : type)] : nil)];
        
		// call the class method to obtain a singleton instance of the Save Accessory View
		[savePanel setAccessoryView:[NPSavePanelController saveAccessoryView:self.formatForExport
                                                             preferredFormat:preferredType
                                                                      target:self
                                                        formatsPopupSelector:@selector(formatsPopupChanged:)
                                                      encodingsPopupSelector:@selector(encodingsPopupChanged:)]];
		// don't need to handle the extension check box which is binded directly to user defaults
		//											  addExtensionCheckboxSelector:@selector(addExtensionCheckboxChanged:)]];
        
        [savePanel setNameFieldStringValue:note.noteTitle]; //[self noteNameForNoteID:noteID maxLength:kMaxNoteTitleLength]];
        
        [savePanel beginSheetModalForWindow:[self keyWindow]
                          completionHandler:^(NSInteger result) {
                              
                              if (result == NSOKButton) {
                                  
                                  // the user confirmed single note export, we got note ID in the context info
                                  [self exportNote:note
                                             toURL:[savePanel URL]
                                            asType:self.formatForExport];
                                  
                              }
                              
                              // reset props that may have been changed in the save panel to default
                              self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
                              self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
                              
                              //                              [self savePanelDidEnd:savePanel
                              //                                         returnCode:result
                              //                                        contextInfo:(void *)noteID];
                          }
         
         ];
		
	} else if ([notesToExport count] > 1) {
		// multiple notes export
		NSOpenPanel *saveDirectoryPanel = [NSOpenPanel openPanel];
		[saveDirectoryPanel setCanChooseFiles:NO];
		[saveDirectoryPanel setCanChooseDirectories:YES];
		[saveDirectoryPanel setCanCreateDirectories:YES];
		[saveDirectoryPanel setPrompt:NSLocalizedString(@"Export", "Export folder button")];
		[saveDirectoryPanel setMessage:NSLocalizedString(@"Choose a folder destination for the exported notes.", @"Choose a folder destination for the exported notes")];
		
		[saveDirectoryPanel setAccessoryView:[NPSavePanelController saveAccessoryView:self.formatForExport
                                                                      preferredFormat:nil
                                                                               target:self
                                                                 formatsPopupSelector:@selector(formatsPopupChanged:)
                                                               encodingsPopupSelector:@selector(encodingsPopupChanged:)]];
		
        [saveDirectoryPanel beginSheetModalForWindow:[self windowForSheet]
                                   completionHandler:^(NSInteger result) {
                                       
                                       [saveDirectoryPanel orderOut:nil];
                                       
                                       if (result == NSOKButton) {
                                           // the user confirmed multiple notes export, we got notes array in the context info
                                           [self exportNotes:notesToExport
                                                       toURL:[[saveDirectoryPanel URLs] objectAtIndex:0]
                                          exportedFilesNames:nil];
                                           
                                       } else {
                                           // reset props that may have been changed in the save panel to default
                                           self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
                                           self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
                                           
                                       }
                                       
                                       //                              [self saveDirectoryPanelDidEnd:saveDirectoryPanel
                                       //                                         returnCode:result
                                       //                                        contextInfo:notesToExport];
                                   }
         
         ];
        
	}
	
}

- (void)encodingsPopupChanged:(NSPopUpButton *)encodingPopup
{
	
	// called by the encodings popup from export dialog or prefs pane
	self.encodingForExport = [[[encodingPopup selectedItem] representedObject] unsignedIntegerValue];
	
}

- (void)formatsPopupChanged:(NSPopUpButton *)formatPopup
{
	
	// called by the file formats popup from export dialog or prefs pane
	self.formatForExport = [[formatPopup selectedItem] representedObject];
	
}

#pragma mark - Data handling

- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray
{
    
    if (IDArray && IDArray.count > 0) {
        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
        NSMutableArray *objects = [NSMutableArray arrayWithCapacity:IDArray.count];
        for (id URI in IDArray) {
            // check if url contains the allNotesCategory identifier
            if ([URI isKindOfClass:[NSURL class]]) {
//                if ([URI isEqualTo:kAllNotesCategoryIdentifier]) {
//                id allNotesCategory = [self mainWindowController].categoriesController.allNotesCategory;
//                if (allNotesCategory) {
//                    [objects addObject:[self mainWindowController].categoriesController.allNotesCategory];
//                }
//            } else {
                NSManagedObjectID *objectID = [coordinator managedObjectIDForURIRepresentation:URI];
                if (objectID) {
                    NSManagedObject *object = [self.managedObjectContext existingObjectWithID:objectID error:nil];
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
    NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:[NPNote entityName]];
    NSPredicate *emptyPredicate = [NSPredicate predicateWithFormat:@"(noteName = nil OR noteName = '' OR noteName MATCHES '^\\s*$') AND (noteText = nil OR noteText = '' OR noteText MATCHES '^\\s*$')"];
//    NSPredicate *emptyPredicate = [NSPredicate predicateWithFormat:@"noteName = '' AND noteText = ''"];
    [fetchRequest setPredicate:emptyPredicate];
    NSError * __autoreleasing error = nil;
    NSArray *emptyNotesArray = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    if (!error && emptyNotesArray.count > 0) {
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager disableUndoRegistration];
        for (NSManagedObject *object in emptyNotesArray) {
            [self.managedObjectContext deleteObject:object];
        }
//        [self.managedObjectContext processPendingChanges];
//        [self.managedObjectContext.undoManager enableUndoRegistration];
    }
    
}

- (void)deleteNotes:(NSArray *)notesToDelete
{

    // delete the passed notes
    NSManagedObjectContext *context = self.managedObjectContext;
    for (NPNote *note in notesToDelete) {
        
        // handle note windows
        NPNoteWindowController *noteWindowController = [self noteWindowControllerForNote:note];
        if (noteWindowController) {
            // close the window of a deleted note
            [noteWindowController close];
        }
        
        [context deleteObject:note];
        
    }
    
}

- (void)addNotes:(NSArray *)notes
                    intoCategories:(NSArray *)categories
                 completionHandler:(void (^)(NSArray *addedNotes))completionHandler
{
		
	if (notes.count > 15) {
		// if notes to process are more than 15 , use a progress panel thread
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		
        // make sure we pass a valid object to dictionary when no completion handler is passed
        id handler = [NSNull null];
        if (completionHandler) {
            handler = completionHandler;
        };
        
		[progressPanel runWithWindow:[self windowForSheet]
							  target:self
							selector:@selector(addNotesWithDictionary:)
					  userDictionary:@{@"notes": notes, @"categories": categories, @"completionHandler": handler}];
		
	} else {
		// process them straight away in main thread
		[self addNotes:notes
        intoCategories:categories
     withProgressPanel:nil
     completionHandler:completionHandler];
	}
    
}

- (void)addNotesWithDictionary:(NSDictionary *)addDictionary
{
	
	// called by progress panel with a dictionary contaning an array of URLs
	
	NPProgressPanelController *progressPanel = addDictionary[@"progressPanel"];
	NSArray *notes = addDictionary[@"notes"];
    NSArray *categories = addDictionary[@"categories"];
    void (^completionHandler)(NSArray *) = addDictionary[@"completionHandler"];
	
	// call the importer method with the URLs array
    [self addNotes:notes
    intoCategories:categories
 withProgressPanel:progressPanel
 completionHandler:completionHandler];
	
}

- (void)addNotes:(NSArray *)notes
  intoCategories:(NSArray *)categories
withProgressPanel:(NPProgressPanelController *)progressPanel
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;
{
	
	// vars needed to handle the progress panel
	NSUInteger notesCount = notes.count;
	NSUInteger count = 0;
	
	if (notesCount == 0) {
		// no notes to add
		return;
	}
	
	if (progressPanel) {
		// we have a progress panel to handle
		//[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
		[progressPanel setMessage:NSLocalizedString(@"Adding note:", @"Adding note:")];
	}
	
//#ifndef XSTORE
//    
//	if ([self checkAddNoteRegistrationLimit:[notesToAdd count]]) {
//		// max notes limit for unregistered app
//		return;
//		
//	}
//	
//#endif
	
	// check if there's an empty note around
//	[self clearEmptyNewNote];
    
	// init an array ready to hold the added note items
	NSMutableArray *addedNotes = [[NSMutableArray alloc] initWithCapacity:notes.count];
	
//	for (NPNote *note in notes) {
//        
//		// create the note item from the dictionary
//		NPNote *noteItem = [self noteFromNote:note
//                       inManagedObjectContext:self.managedObjectContext
//                                forCategories:categories];
//        
////		if (noteItem) {
////			// add it to the array
////			[addedNotes addObject:noteItem];
////		}
//        
//		if (progressPanel) {
//			// handle the progress panel
//			double delta = (count++ * 100)/notesCount;
//			if (delta > [progressPanel progressBarValue]) {
//				[progressPanel setProgressBarValue:delta];
//			}
//			[progressPanel setDetails:noteItem.noteName];
//			if ([progressPanel stopped]) {
//				// user stopped the import
//				//					NSLog(@"Stop executed");
//				break;
//			}
//		}
//	}

    NSManagedObjectContext *importContext = self.managedObjectContext;
    
//    NSManagedObjectContext *importContext = [[NSManagedObjectContext alloc] init];
//    NSPersistentStoreCoordinator *coordinator = [self.managedObjectContext persistentStoreCoordinator];
//    [importContext setPersistentStoreCoordinator:coordinator];
//    //    [importContext processPendingChanges];
//    importContext.undoManager = nil;
    
    //    NSManagedObjectContext *importContext = [[NSManagedObjectContext alloc] init]; //self.managedObjectContext;
    //    [importContext setPersistentStoreCoordinator:self.managedObjectContext.persistentStoreCoordinator];
    //    [importContext setUndoManager:nil];
    //
    //    NSMutableArray *importCategories = [NSMutableArray arrayWithCapacity:categories.count];
    //    for (NSManagedObject *object in categories) {
    //        [importCategories addObject:[importContext objectWithID:object.objectID]];
    //    }
    
    //    NSString *actionName;
    //    if (URLsCount == 1) {
    //        actionName = NSLocalizedString(@"Import Note", @"Import Note Undo");
    //    } else {
    //        actionName = NSLocalizedString(@"Import Notes", @"Import Notes Undo");
    //    }
    //    [managedObjectContext.undoManager setActionName:actionName];
    
    //    NSMutableArray *importNotesArray = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
    while (count < notesCount) {
        
        NSRange batchRange = NSMakeRange(count, MIN(15, notesCount - count));
        NSArray *batchArray = [notes subarrayWithRange:batchRange];
        
        @autoreleasepool {
            
            for (NPNote *note in batchArray) {
                count++;
                if (progressPanel) {
                    // handle the progress panel
                    double delta = (count * 100)/notesCount;
                    if (delta > [progressPanel progressBarValue]) {
                        [progressPanel setProgressBarValue:delta];
                    }
                    
                    [progressPanel setDetails:note.noteName];
                    if ([progressPanel stopped]) {
                        // user stopped the import
                        //					NSLog(@"Stop executed");
                        break;
                    }
                }
                
                // create the note item
                NPNote *noteItem = [self noteFromNote:note
                               inManagedObjectContext:importContext
                                        forCategories:categories];
                
                if (noteItem) {
                    // valid note dictionary, add it to the array to process,
                    [addedNotes addObject:noteItem];
                }
                
            }
            
            NSError * __autoreleasing error;
            [importContext save:&error];
            if (error) {
                NSLog(@"Error saving import batch");
            }

//            // saving is safe only on the main thread
//            dispatch_queue_t mainQueue = dispatch_get_main_queue();
//            dispatch_async(mainQueue, ^{
//                NSError * __autoreleasing error;
//                [importContext save:&error];
//                if (error) {
//                    NSLog(@"Error saving import batch");
//                }
//            });
            
        }
        
    }

    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}
	
//    [importContext processPendingChanges];
//    [importContext.undoManager enableUndoRegistration];
    
    if (completionHandler) {
        completionHandler(addedNotes);
//        completionHandler([NPGlobalConstants getManagedObjects:addedNotes inContext:self.managedObjectContext]);
    }

//	if (progressPanel) {
//		// show the barber pole while finalizing the import
//		[progressPanel setProgressBarValue:-1];
//	}
	
//	// time to save on disk
//	[mDB flush];
//	
//	// handle the undo
//	ignoreAction = YES;
//	NSUndoManager *undoManager = [self undoManager];
//	[[undoManager prepareWithInvocationTarget:self] deleteNotes:addedNotes];
//	//	NSLog(@"Adding undo for Import");
//	if (![undoManager isUndoing]) {
//		// using this function only to import to date so use the import tag for undo menu
//		NSString *actionName;
//		if ([addedNotes count] == 1) {
//			actionName = NSLocalizedString(@"Add Note", @"Add Note Undo");
//		} else {
//			actionName = NSLocalizedString(@"Add Notes", @"Add Notes Undo");
//		}
//		[undoManager setActionName:actionName];
//	}
//	
//	// make sure the adding will be noticed by the binding system
//	NSRange range = NSMakeRange([notesArray count],[addedNotes count]);
//	NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
//	[self willChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
//	[notesArray addObjectsFromArray:addedNotes];
//	[self didChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
	
//	if (progressPanel) {
//		// close the progress panel
//		[progressPanel endProgress];
//		[tableNotesController performSelectorOnMainThread:@selector(rearrangeObjects)
//                                               withObject:nil
//                                            waitUntilDone:NO];
//	} else {
//		[tableNotesController rearrangeObjects];
//	}
    
//	// force change
//	NSInteger selectedRow = [tableNotesController selectedRow];
//	if (selectedRow < 0) {
//		if ([[tableNotesController arrangedObjects] count] > 0) {
//			// make sure to select something
//			[tableNotesController selectRow:0];
//		}
//	} else {
//		[self noteSelected:selectedRow];
//	}
	
}

#pragma mark - Windows handling

- (NPMainWindowController *)mainWindowController
{
    
    // the first controller (the one at index 0) is the main window controller
    // make sure it is
    NSArray *controllers = self.windowControllers;
    if (controllers.count > 0) {
        NSWindowController *controller = controllers[0];
        if ([controller isKindOfClass:[NPMainWindowController class]]) {
            return (NPMainWindowController *)controller;
        }
    }

    return nil;
    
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
//	// show sheets on the key window
//	return [self keyWindow];
//	
//}

- (NPNoteWindowController *)noteWindowControllerForNote:(NPNote *)note
{
	
	// loop through the window controllers to find a window that manages the given note
    NSArray *windowControllers = [self windowControllers];
    NSUInteger count = windowControllers.count;
    
    if (count > 1) {
        // remove first item since we're certain it's a Main Window controller
        windowControllers = [windowControllers subarrayWithRange:NSMakeRange(1, count - 1)];
        for (NPNoteWindowController *windowController in windowControllers) {
            
			if (windowController.noteItem == note) {
				// the managed note is the one we want, so return it
				return windowController;
			}
            
        }
    }
	
	// otherwise return nil
	return nil;
	
}

- (NSArray *)providersForNote:(NPNote *)note
{
    
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"noteItem == %@", note];
    
    return [self.windowControllers filteredArrayUsingPredicate:predicate];
    
}

- (NPNoteWindowController *)openNoteWindow:(NPNote *)note
{
    
	// try to find a window controller that already manages the wanted note
	NPNoteWindowController *noteWindowController = [self noteWindowControllerForNote:note];
    
	if (!noteWindowController) {
		// not found, so we need to open a new one
		noteWindowController = [[NPNoteWindowController alloc] initWithNote:note];
		if (noteWindowController) {			
			[self addWindowController:noteWindowController];
		}
	}
	
	return noteWindowController;
	
}

- (void)openNoteWindowsForNotes:(NSArray *)notes
{
	
	for (NPNote *note in notes) {
		
		// get a window controller for the note
		NPNoteWindowController *noteWindowController = [self openNoteWindow:note];
		
		if (([[NSApp currentEvent] modifierFlags] & NSShiftKeyMask) == NO) {
			[noteWindowController showWindow:self];
		} else {
			// shift click prevents to bring child to front
			[[noteWindowController window] orderWindow:NSWindowBelow relativeTo:[[self mainWindow] windowNumber]];
		}
        
	}
    
}

- (void)closeAllNoteWindows
{
	
	// reverse iterate window controllers and close them
	// leave the main window open
	NSArray *windowControllers = [self windowControllers];
	NSInteger i, count = [windowControllers count] - 1;
	for (i = count; i > 0; i--) {
		NSWindowController *controller = [windowControllers objectAtIndex:i];
		[controller close];
	}
	
}

- (id<NPNoteDataProvider>)noteDataProviderMatchingProvider:(id<NPNoteDataProvider>)callerProvider
{
    
    NSArray *providers = [self providersForNote:callerProvider.noteItem];
    
    for (id<NPNoteDataProvider> provider in providers) {
        if (provider != callerProvider) {
            return provider;
        }
    }
    
    return nil;
    
}

#pragma mark - Text handling

- (NSDictionary *)defaultStringAttributes
{
    
    return [self documentController].defaultStringAttributes;
    
}

//- (NSTextStorage *)noteTextStorageForProvider:(id<NPNoteDataProvider>)provider
//{
//    
//    if ([provider isKindOfClass:[NPMainWindowController class]]) {
//        return self.mainWindowController.noteText.textStorage;
//    } else {
//        return [[[self noteWindowControllerForNote:[provider noteItem]] noteText] textStorage];
//    }
//    
//}

#pragma mark - Print stuff

- (NSView *)printableViewForPrintInfo:(NSPrintInfo *)printInfo
{
    
    id<NPNoteDataProvider> controller = (id<NPNoteDataProvider>)[self keyWindowController];
    
    return [controller printView];
    
//    NoteTextView *printView;
//	
//    // CREATE THE PRINT VIEW
//    // get the frame from the printer setup
//	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
//													[printInfo leftMargin],
//													[printInfo topMargin]));
//    printView = [[[NoteTextView alloc] initWithFrame:frameRect] autorelease];
//    [printView setVerticallyResizable:YES];
//    [printView setHorizontallyResizable:NO];
//	
//    // ADD THE TEXT
//	NSTextStorage *printTextStorage = nil;
//	NSWindowController *windowController = [self keyWindowController];
//	if (windowController == [self mainWindowController]) {
//		// we're printing from the main window
//		printTextStorage = [noteText textStorage];
//		[printView setDelegate:self];
//	} else {
//		// we're printing from a sub window
//		NoteWindowController *noteWindowController = (NoteWindowController *)windowController;
//		printTextStorage = [noteWindowController noteTextStorage];
//		[printView setDelegate:noteWindowController];
//	}
//    
//	// load the text storage into the print view
//	[[printView textStorage] setAttributedString:printTextStorage];
//	
//    
//    // Resize the print view to fit the added text
//    // (Is this done automatically?)
//    //    [printView sizeToFit];
//    
//    return printView;
    
}

- (NSPrintOperation *)printOperationWithSettings:(NSDictionary *)printSettings error:(NSError **)outError
{
	
	// get a custom print info
	NSPrintInfo *tempPrintInfo = [self printInfo];
	// Get the margins from prefs
	double x = [[NSUserDefaults standardUserDefaults] doubleForKey:kLeftRightPrintMargins];
	[tempPrintInfo setLeftMargin:x];   //72.0];
	[tempPrintInfo setRightMargin:x]; //72.0];
	x = [[NSUserDefaults standardUserDefaults] doubleForKey:kTopBottomPrintMargins];
	[tempPrintInfo setTopMargin:x];   //72.0];
	[tempPrintInfo setBottomMargin:x];  //72.0];
                                        // get the page numbering prefs
    BOOL numberPages = [[NSUserDefaults standardUserDefaults] boolForKey:kNumberPagesWhenPrinting];
    if ([printSettings count] || numberPages) {
		// we got entries in printsettings that need to be added to the print info
//		tempPrintInfo = [tempPrintInfo copy];
		[[tempPrintInfo dictionary] addEntriesFromDictionary:printSettings];
		if (numberPages) {
			[[tempPrintInfo dictionary] setValue:[NSNumber numberWithBool:YES] forKey:NSPrintHeaderAndFooter];
		}
    }
	
	// get a view suitable for print
	NSView *printableView = [self printableViewForPrintInfo:tempPrintInfo];
	// use it to set up a print operation
	NSPrintOperation *op = [NSPrintOperation printOperationWithView:printableView printInfo:tempPrintInfo];
    [op setShowsPrintPanel:YES];
    [op setShowsProgressPanel:YES];
    
	// get the print panel
    NSPrintPanel *printPanel = [op printPanel];
	// add our accessory view
    [printPanel addAccessoryController:[[NPPrintPanelAccessoryViewController alloc] initWithPrintView:printableView]];
    // We allow changing print parameters
    //	[printPanel setOptions:[printPanel options] | NSPrintPanelShowsPaperSize | NSPrintPanelShowsOrientation];
    
    return op;
	
}

//- (BOOL)shouldChangePrintInfo:(NSPrintInfo *)newPrintInfo
//{
//    
//	// allow change the print info but avoid the changes count to be updated
//	ignoreAction = YES;
//	return YES;
//	
//}

- (NSPrintInfo *)printInfo {
	
	static BOOL setUpPrintInfoDefaults = NO;
	
	// get the standard print info
    NSPrintInfo *printInfo = [super printInfo];
	
    if (!setUpPrintInfoDefaults) {
		// set these on first call
		setUpPrintInfoDefaults = YES;
		[printInfo setHorizontalPagination:NSFitPagination];
		[printInfo setHorizontallyCentered:NO];
		[printInfo setVerticallyCentered:NO];
    }
    
    return printInfo;
    
}

#pragma mark - Interface handling

- (BOOL)noteInfoNeeded
{

    return [[[NPInfoPanelController sharedInfoPanelController] window] isVisible];
    
}

- (BOOL)isSearchScopeBarVisible
{
    
    return ![[self mainWindowController] isSearchScopeBarHidden];
    
}

- (void)postNotification:(NSString *)notificationName
{
    
    NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
    
    [notificationCenter postNotificationName:notificationName object:self];
    
}

- (void)noteDataProviderDidBecomeMain:(id <NPNoteDataProvider>)provider
{
    
    [self updateNoteInfoForNotes:provider.selectedNotes
                    withProvider:provider];
    
    [self postNotification:NPDocumentActivateNotification];

}

- (void)noteDataProviderDidResignMain:(id <NPNoteDataProvider>)provider
{
    
    [self postNotification:NPDocumentDeactivateNotification];
    
}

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

- (IBAction)toggleInfoPanel:(id)sender
{
	
    [[NPInfoPanelController sharedInfoPanelController] toggleInfoPanel];
    if ([self noteInfoNeeded]) {
        [self updateNoteInfo];
    }
	
}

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
//        [[[self mainWindowController] pageController] buildMenu:menu];
//
//    }
//
//}

// the following calls are broken in Xcode 5
//- (NSInteger)numberOfItemsInMenu:(NSMenu *)menu
//{
//	
//    // get the needed info from the page controller
//	return [[[self mainWindowController] pageController] numberOfItemsInHistoryMenu:menu];
//	
//}
//
//- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel
//{
//	
//	if (shouldCancel) {
//		// we don't need to show the menu, just remove all items after the one passed
//		for (NSInteger i = [menu numberOfItems]; i >= index; i--) {
//			[menu removeItemAtIndex:i];
//		}
//		return NO;
//	}
//	
//	// update the passed menu, get the needed info from the history controller
//	[[[self mainWindowController] pageController] menu:menu
//                                            updateItem:item
//                                               atIndex:index
//                                          shouldCancel:NO];
//	
//	return YES;
//	
//}

#pragma mark menu validation
- (BOOL)validateMenuItem:(NSMenuItem *)anItem
{
	
	if ([anItem action] == @selector(toggleInfoPanel:)) {
		// Toggle info menu needs title update
		[anItem setTitle:(self.noteInfoNeeded ?
		 NSLocalizedString(@"Hide Info", @"Hide Info Title") :
		 NSLocalizedString(@"Show Info", @"Show Info Title"))];
    }
    
	return [super validateMenuItem:anItem];
	
}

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

#pragma mark - Password Controller delegate

- (void)passwordSet:(NSString *)password
{
    
    BOOL requirePassword = (password ? YES : NO);
    [self setRequirePassword:requirePassword
                withPassword:password];
    
    self.passwordController = nil;
    
}

#pragma mark - Actions

- (IBAction)toggleLock:(id)sender {
	
	if (self.requirePassword) {
		[self setRequirePassword:NO withPassword:nil];
	} else {
		if (!self.passwordController) {
			self.passwordController = [[NPPasswordController alloc] init];
		}
		
		[self.passwordController setPasswordForWindow:[self mainWindow]
                                         withDelegate:self];
        
	}
    
}

- (IBAction)importNotes:(id)sender
{
    
    NSOpenPanel *openPanel = [NSOpenPanel openPanel];
	[openPanel setAllowsMultipleSelection:YES];
	[openPanel setCanChooseFiles:YES];
	[openPanel setCanChooseDirectories:YES];
	[openPanel setCanCreateDirectories:NO];
	[openPanel setPrompt:NSLocalizedString(@"Import", "Import button")];
	[openPanel setMessage:NSLocalizedString(@"Select files and folders to import.", @"Select files and folders to import")];
	
    [openPanel beginSheetModalForWindow:[self mainWindow]
                      completionHandler:^(NSInteger result) {
                          
                          if (result == NSOKButton) {
                              
                              // user selected something to import
                              [self importNotesAtURLs:[openPanel URLs]
                                       intoCategories:self.mainWindowController.selectedPlainCategories
                                    completionHandler:NULL];
                              
                          }
                          
                      }
     ];
    
}

@end
