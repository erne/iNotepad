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
#import "NPNoteDataProvider.h"
#import "NPProgressPanelController.h"
#import "NPNote+Additions.h"
#import "NPCategoriesArrayController.h"
#import "NPPrintPanelAccessoryViewController.h"
#import "NPDocumentPreference+Additions.h"
#import "NSWindow+Additions.h"
#import "NPInfoPanelController.h"
#import "NPSavePanelController.h"
#import "NSFileManager+Additions.h"
#import "OverlayViewController.h"
#import "OverlayWindowController.h"

@interface NPDocument ()

// Document handling
/*!
 Returns our subclass of Document controller
 */
- (NPDocumentController *)documentController;

/*!
 Saves the document specific preferences, most of which have been already saved by the Main window controller.
 */
- (void)savePreferences;

/*!
 Saves the document windows preferences.
 */
- (void)saveWindowsPreferences;

/*!
 Load the document specific preferences, most of which have been already loaded by the Main window controller.
 */
- (void)loadPreferences;

/*!
 Load the document windows preferences.
 */
- (void)loadWindowsPreferences;

/*!
 Makes sure the document status gets saved.
 */
- (void)cleanup;

// events handling

/*!
 The method called by the core data notification system when context gets saved.
 */
- (void)contextDidSave:(NSNotification *)notification;

/*!
 Utility method to get the appropriate overlay messenger when an undo action is about to be performed.
 */
- (id<OverlayMessenger>)undoMessenger;

/*!
 The method called by the undo manager notification system when an undo action is about to be performed.
 */
- (void)undoManagerWillUndo:(NSNotification *)aNotification;

/*!
 The method called by the undo manager notification system when an redo action is about to be performed.
 */
- (void)undoManagerWillRedo:(NSNotification *)aNotification;

/*!
 The method called by the undo manager notification system when an undo action has been performed.
 */
//- (void)undoManagerDidUndo:(NSNotification *)aNotification;

/*!
 The method called by the undo manager notification system when an redo action has been performed.
 */
//- (void)undoManagerDidRedo:(NSNotification *)aNotification;

// Security handling
/*!
 Private method to set a password protection for the document.
 */
- (void)setRequirePassword:(BOOL)value withPassword:(NSString *)pass;

/*!
 The password protecting the document.
 */
@property (strong, nonatomic) NSString *password;

/*!
 The controller managing the password window.
 */
@property (strong, nonatomic) NPPasswordController *passwordController;

// Categories handling
/*!
 Private utility method to get the URI objects representing the Category objects selected in the category list of the main window.
 */
- (NSArray *)selectedCategoryIDs;

// Notes handling
/*!
 Private utility method to get the URI objects representing the Note objects selected in the notes list of the main window.
 */
- (NSArray *)selectedNoteIDs;

/*!
 Private method to get a Note object from the contents of a text file located at the passed URL and link it to the passed Category objects.
 @param noteURL
 The URL pointing to the file whose contents will be used to create the new note.
 @param context
 The managed object context into which the note will be created.
 @param categories
 The array of Category objects that will be linked to the created note.
 @result
 The created Note object or nil on failure.
 */
- (NPNote *)noteFromFileURL:(NSURL *)noteURL
   inManagedObjectContext:(NSManagedObjectContext *)context
            forCategories:(NSArray *)categories;

/*!
 Private method to get a Note object from the contents of the passed Note object and link it to the passed Category objects.
 @param note
 The Note object whose contents will be used to create the new note.
 @param context
 The managed object context into which the note will be created.
 @param categories
 The array of Category objects that will be linked to the created note.
 @result
 The created Note object or nil on failure.
 */
- (NPNote *)noteFromNote:(NPNote *)note
     inManagedObjectContext:(NSManagedObjectContext *)context
              forCategories:(NSArray *)categories;

/*!
 Private method to update the info to be displayed for the passed notes.
 @param notes
 The note objects about which we want to display info.
 */
- (void)updateInfoForNotes:(NSArray *)notes;

/*!
 Private method to update our observation of the note being edited or viewed.
 */
- (void)updateObservedNote:(NPNote *)observedNote;

/*!
 Private method to handle changes in the observed note styled text.
 */
- (void)observedNoteStylesChanged;

/*!
 Private property holding a reference to the note being observed.
 */
@property (readwrite, nonatomic) NPNote *observedNote;

// Data handling
/*!
 Private method to add the passed notes into our document data store.
 
 @param notes
 An NSArray of Note objects that must be added to our store.
 
 @param categories
 An NSArray of Category objects that must be linked to the added notes.
 
 @param progressPanel
 A progress panel to display the progress of the operation.
 
 @param completionHandler
 A block to be executed once the adding has been completed.
 
 */
- (void)addNotes:(NSArray *)notes
  intoCategories:(NSArray *)categories
withProgressPanel:(NPProgressPanelController *)progressPanel
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;

/*!
 Private method to add notes from a thread using a dictionary that encapsulates all needed objects. The dictionary can have the following key/data pairs: required "notes" holding an NSArray of Note objects to be added,  optional "progressPanel" holding a NPProgressPanelController object,optional "categories" holding an NSArray of Category objects to be linked to the added notes, optional "completionHandler" holding a block object to be executed once the adding has been completed.
*/
 - (void)addNotesWithDictionary:(NSDictionary *)addDictionary;

// export handling
/*!
 Private method to export the passed attributed string to a text file of the passed type on disk.
 @param stringToExport
 The attributed string to be written on disk.
 @param noteURL
 The location on disk where the file must be created.
 @param type
 The document type of the text file being created.
 @result
 Yes if the file has been successfully created, NO otherwise.
 */
- (BOOL)exportString:(NSAttributedString *)stringToExport
               toURL:(NSURL *)noteURL
              asType:(NSString *)type;

/*!
 Private method to export the passed Note object to a text file of the passed type on disk.
 @param note
 The Note object whose contents have to be written on disk.
 @param noteURL
 The location on disk where the file must be created.
 @param type
 The document type of the text file being created.
 @result
 The name of the created file or nil on failure.
 */
- (NSString *)exportNote:(NPNote *)note
                   toURL:(NSURL *)noteURL
                  asType:(NSString *)typeUTI;

/*!
 Private method to export each of the Note objects in the passed array to a text file of the passed type on disk.
 @param notesToExport
 The array of Note object whose contents have to be written on disk.
 @param noteURL
 The location on disk where the files must be created.
 @param exportedFilesNames
 An array to be filled with the names of the created files.
 @param progressPanel
 A progress panel to give feedback to user.
 */
- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel;

/*!
 Private utility method to try to determine the best document type depending on the Note object's contents.
 */
- (NSString *)preferredExportTypeForNote:(NPNote *)note;

// Import Handling
/*!
 Private method to import as notes each of the text files located at the passed URL objects.
 @param URLs
 The array of URL objects pointing to text files whose contents have to be imported as notes. These URL objects have already been flattened, which means they point to files only and not folders.
 @param categories
 An array of Category objects that must be linkd to the imported notes.
 @param completionHandler
 A block to be executed once the import is complete, an array of the imported Note objects will be passed as parameter.
 */
- (void)importNotesAtFlattenedURLs:(NSArray *)URLs
                    intoCategories:(NSArray *)categories
                 completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

/*!
 Private method to import notes from a thread using a dictionary that encapsulates all needed objects. The dictionary can have the following key/data pairs: required "notes" holding an NSArray of Note objects to be added,  optional "progressPanel" holding a NPProgressPanelController object,optional "categories" holding an NSArray of Category objects to be linked to the added notes, optional "completionHandler" holding a block object to be executed once the adding has been completed.
 */
- (void)importNotesWithDictionary:(NSDictionary *)importDictionary;

/*!
 Private method to import as notes each of the text files located at the passed URL objects.
 @param URLs
 The array of URL objects pointing to locations on disk whose contents have to be imported as notes. These URL objects will be flattened, which means that if they point to folders, the folders contents will be stored in a flat only files array. The nested folders will be ignored.
 @param categories
 An array of Category objects that must be linkd to the imported notes.
 @param progressPanel
 A progress panel to give feedback to user.
 @param completionHandler
 A block to be executed once the import is complete, an array of the imported Note objects will be passed as parameter.
 */
- (void)importNotesAtURLS:(NSArray *)URLs
           intoCategories:categories
        withProgressPanel:(NPProgressPanelController *)progressPanel
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// Windows handling
/*!
 Private utility method to get the controller of the main window.
 */
- (NPMainWindowController *)mainWindowController;

/*!
 Private utility method to get the controller of the window that gets the keyboard input.
 */
- (NSWindowController *)keyWindowController;

/*!
 Private utility method to get the controller of the Note window that manages the passed Note object.
 */
- (NPNoteWindowController *)noteWindowControllerForNote:(NPNote *)note;

/*!
 Private utility method to open a Note window that manages the passed Note object and get its controller.
 */
- (NPNoteWindowController *)openNoteWindow:(NPNote *)note;

/*!
 Private utility method to get an array of objects conforming to the NPNoteDataProvider protocol that manage the passed Note object.
 */
- (NSArray *)providersForNote:(NPNote *)note;

///*!
// Private utility method to get a float normalized to nearest passed quantum step.
// */
//- (CGFloat)normalizedFactor:(CGFloat)factor quantum:(CGFloat)quantum;

// Interface handling
/*!
 Private utility method to determine if note info should be processed.
 */
- (BOOL)noteInfoNeeded;

/*!
 Private utility method to post a notification with the passed name.
 */
- (void)postNotification:(NSString *)notificationName;

/*!
 Private dictionary object containing the processed note info.
 */
@property (readwrite, nonatomic) NSDictionary *noteInfo;

/*!
 Private property holding a reference to an overlay view controller used to display info about undo actions.
 */
@property (strong, readonly) OverlayWindowController *undoWindowMessenger;
//@property (strong, readonly) OverlayViewController *undoViewMessenger;

///*! Bool keeping track of actual text editing, to be used by TextDidEndEditing to trigger data update
// */
//@property (readwrite, nonatomic) BOOL noteTextEdited;

// print handling
/*! Bool keeping track of printing, to be used by windowForSheet to pass the correct window for the print panel.
 */
@property (readwrite, nonatomic) BOOL sheetForPrinting;

// status handling
/*! Bool keeping track of clean status, to be used when cleaning up.
 */
@property (readwrite, nonatomic) BOOL clean;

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

const NSInteger BATCH_COUNT = 15;

@implementation NPDocument

//@synthesize undoViewMessenger = _undoViewMessenger;
@synthesize undoWindowMessenger = _undoWindowMessenger;

+ (NSSet *)keyPathsForValuesAffectingIsCool
{
    
    return [NSSet setWithObject:@"documentController.isCool"];
    
}

//- (void)setManagedObjectContext:(NSManagedObjectContext *)managedObjectContext {
//    NSManagedObjectContext *moc = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
//    [moc setPersistentStoreCoordinator:managedObjectContext.persistentStoreCoordinator];
//    [super setManagedObjectContext:moc];
//}

- (id)init
{
    self = [super init];
    if (self) {
        // Add your subclass-specific initialization here.

        NSNotificationCenter *defaultCenter = [NSNotificationCenter defaultCenter];
        
        [defaultCenter addObserver:self
                           selector:@selector(cleanup)
                               name:NSApplicationWillTerminateNotification
                             object:nil];
        
        [defaultCenter addObserver:self
                           selector:@selector(contextDidSave:)
                               name:NSManagedObjectContextDidSaveNotification
                             object:nil];
        
        NSUndoManager *undoManager = self.managedObjectContext.undoManager;

//        [defaultCenter addObserver:self
//                           selector:@selector(undoManagerDidUndo:)
//                               name:NSUndoManagerDidUndoChangeNotification
//                             object:undoManager];
//
//        [defaultCenter addObserver:self
//                          selector:@selector(undoManagerDidRedo:)
//                              name:NSUndoManagerDidRedoChangeNotification
//                            object:undoManager];
        

        [defaultCenter addObserver:self
                           selector:@selector(undoManagerWillUndo:)
                               name:NSUndoManagerWillUndoChangeNotification
                             object:undoManager];
        
        [defaultCenter addObserver:self
                           selector:@selector(undoManagerWillRedo:)
                               name:NSUndoManagerWillRedoChangeNotification
                             object:undoManager];
        
//        [defaultCenter addObserver:self
//                          selector:@selector(magnifyTextView:)
//                              name:@"MagnifyTextView"
//                            object:nil];
        
        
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
    
    // clear observation on current note
    [self.observedNote removeObserver:self forKeyPath:@"noteTitle"];
    [self.observedNote removeObserver:self forKeyPath:@"noteStyles"];
    [self.observedNote removeObserver:self forKeyPath:@"categories"];
    
    
}

//- (void)updateChangeCount:(NSDocumentChangeType)change
//{
//    
//    [super updateChangeCount:change];
//    
//}
//
//- (void)updateChangeCountWithToken:(id)changeCountToken forSaveOperation:(NSSaveOperationType)saveOperation
//{
//    
//    [super updateChangeCountWithToken:changeCountToken forSaveOperation:saveOperation];
//    
//}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED) {
        // the contents of the note being observed have changed
        
        if ([keyPath isEqualToString:@"noteStyles"]) {
            [self observedNoteStylesChanged];
        }
        
//        if ([keyPath isEqualToString:@"noteStyles"] && self.undoingNoteChanges) {
//            // deal with eventual separate note window
//            NPNoteWindowController *noteWindowController = [self noteWindowControllerForNote:self.observedNote];
//            [noteWindowController.noteTextView saveSelection];
//            noteWindowController.skipTextStorageUpdate = YES;
//
//            // the attribute affected by changes is the note's text and has been modified by an undo action so we need to update the note text field's contents
//            [[self mainWindowController] refreshNoteText];
//            
//            // deal with eventual note window
//           [noteWindowController.noteTextView loadSelection];
////          noteWindowController.skipTextStorageUpdate = NO;
//           
//        }
        
        // update the note info dictionary
        [self updateNoteInfo];
        
    } else  if (context == KVO_CONTEXT_EXPORT_FILE_TYPE_CHANGED) {
        // the format for file export has been changed, update our property with the new value
        self.formatForExport = [change objectForKey:NSKeyValueChangeNewKey];
        
    } else if (context == KVO_CONTEXT_EXPORT_FILE_ENCODING_CHANGED) {
        // the encoding for file export has been changed, update our property with the new value
        self.encodingForExport = [[change objectForKey:NSKeyValueChangeNewKey] unsignedIntegerValue];
        
    } else {
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }

}

- (void)close
{

    // we're about to close this document but we have to do some housekeeping
    [self cleanup];
    
    [super close];
    
}

- (void)canCloseDocumentWithDelegate:(id)delegate shouldCloseSelector:(SEL)shouldCloseSelector contextInfo:(void *)contextInfo
{
    
    // time to save preferences
    [self cleanup];
    
    [super canCloseDocumentWithDelegate:delegate
                    shouldCloseSelector:shouldCloseSelector
                            contextInfo:contextInfo];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // just in case close was canceled
        self.clean = NO;
    });

}

- (void)makeWindowControllers
{

	// we want our custom window controller to be set
	[self addWindowController:[[NPMainWindowController alloc] init]];
    
    // restore the saved status
    [self loadPreferences];
    
    // mak sure main window is front
	[[self mainWindow] performSelector:@selector(makeKeyAndOrderFront:) withObject:self afterDelay:0.1];

//    NSLog(@"Ubiquitous URL: %@", [[NSFileManager defaultManager] URLForUbiquityContainerIdentifier:nil]);
    
}

+ (BOOL)autosavesInPlace
{
    // enable autosave
    return YES;
}

- (NSManagedObjectContext *)prefsContext
{

    if (!_prefsContext) {
        // set up a context for preferences
        _prefsContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        [_prefsContext setPersistentStoreCoordinator:[self.managedObjectContext persistentStoreCoordinator]];
        _prefsContext.undoManager = nil;
    }
    
    return _prefsContext;
    
}

- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)outError
{

    if ([super readFromURL:absoluteURL ofType:typeName error:outError]) {
        
//        // set up a context for preferences
//        self.prefsContext = [[NSManagedObjectContext alloc] init];
//        [self.prefsContext setPersistentStoreCoordinator:[self.managedObjectContext persistentStoreCoordinator]];
//        self.prefsContext.undoManager = nil;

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
            // have to ask password
            if (!self.passwordController) {
                // create the controller
                self.passwordController = [[NPPasswordController alloc] init];
            }
            
            if (![self.passwordController askPassword:self.password]) {
                // ask for the password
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

#pragma mark - Document handling

- (NPDocumentController *)documentController
{
    
    return (NPDocumentController *)[NSDocumentController sharedDocumentController];
    
}

- (void)addDefaultCategories
{

    // add some default categories
    NSArray *defaultCategories = @[NSLocalizedString(@"Home", @"HomeCategory"),
                                   NSLocalizedString(@"Family", @"FamilyCategory"),
                                   NSLocalizedString(@"Friends", @"FriendsCategory"),
                                   NSLocalizedString(@"Work", @"WorkCategory")];
    
    for (NSString *categoryName in defaultCategories) {
        NPCategory *category = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                             inManagedObjectContext:self.managedObjectContext];
        
        // set the identifier
//        category.categoryID = kDefaultCategoryIdentifier;
        
        // set the name
        category.categoryName = categoryName;
        
    }

}


- (BOOL)checkAddNoteRegistrationLimit:(NSInteger)notesToAdd showWarning:(BOOL)showWarning
{
    
#ifndef TIME_TRIAL
#ifdef REG_REQUIRED
    
    if (![[self documentController] isCool]) {
        NSFetchRequest *request = [[NSFetchRequest alloc] initWithEntityName:@"Note"];
        [request setPredicate:[NSPredicate predicateWithFormat:@"trashFlag = NO"]];

        NSError * __autoreleasing error;
        NSUInteger notesCount = [self.managedObjectContext countForFetchRequest:request
                                                                     error:&error];
        
        if (notesCount + notesToAdd > MAX_NOTES_LIMIT) {
            
            if (showWarning) {

                [[self documentController] unregisteredFeatureWarning:addNoteFeature];

            }
                        
            return NO;
            
        }
        
    }
   
#endif // REG_REQUIRED
#endif // !TIME_TRIAL
    
    
    return YES;
    
}

- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning
{
    
#ifndef TIME_TRIAL
#ifdef REG_REQUIRED
    
    if (![[self documentController] isCool]) {
        
        // cannot add categories at all
        if (showWarning) {
            // display alert to user
            [[self documentController] unregisteredFeatureWarning:addCategoryFeature];
            
        }
        
        return NO;
        
//        NSFetchRequest *request = [[NSFetchRequest alloc] initWithEntityName:@"Category"];
//        
//        NSError * __autoreleasing error;
//        NSUInteger categoriesCount = [self.managedObjectContext countForFetchRequest:request
//                                                                               error:&error];
//        
//        // take into count the built-in categories
//        if (categoriesCount + categoriesToAdd > (MAX_CATEGORIES_LIMIT + [[NPCategory builtInCategoryIdentifiers] count])) {
//            
//            if (showWarning) {
//                // display alert to user
//                [[self documentController] unregisteredFeatureWarning:addCategoryFeature];
//                
//            }
//            
//            return NO;
//            
//        }
        
    }
    
#endif // REG_REQUIRED
#endif // !TIME_TRIAL
    
    return YES;
    
}

#pragma mark - Events handling

- (void)contextDidSave:(NSNotification *)notification
{
    
    NSManagedObjectContext *context = notification.object;
    
    // be sure the notification comes not from our managedObjectContext but pertains to our persistentStoreCoordinator
    if (context != self.managedObjectContext
        && context.persistentStoreCoordinator == self.managedObjectContext.persistentStoreCoordinator
        && context != self.prefsContext) {
        // sync the changes
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager disableUndoRegistration];
            [self.managedObjectContext mergeChangesFromContextDidSaveNotification:notification];
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager enableUndoRegistration];
        });
    }
    
}

// lazy overlay controller instantiation
- (id<OverlayMessenger>)undoMessenger
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
//        _undoViewMessenger = [[OverlayViewController alloc] init];
        self->_undoWindowMessenger = [[OverlayWindowController alloc] init];
    });
    
    // we use an overlay window when no note is selected to work around a bug in the note background showing black artifacts when using the overlay view. On the other hand overlay window has its own glitches so I prefer to use the view whenever possible.
    return _undoWindowMessenger; //(self.selectedNote ? _undoViewMessenger : _undoWindowMessenger);
    
}

- (void)undoManagerWillUndo:(NSNotification *)aNotification
{
  
    NSUndoManager *undoManager = [aNotification object];
    NSString *undoMessage = [NSString stringWithFormat:NSLocalizedString(@"Undone\n%@", @"Undone"), [undoManager undoActionName]];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.undoMessenger showInWindow:[self mainWindow] withMessage:undoMessage];
    });

//    // try to identify undo action target by name
//    NSUndoManager *undoManager = [aNotification object];
//    NSString *undoActionName = [undoManager undoActionName];
//    NSString *undoPrefix = NSLocalizedString(@"Changes in Note", @"Undo Changes in Note");
//    if (!NSEqualRanges([undoActionName rangeOfString:undoPrefix], NSNotFoundRange)) {
//        // set the core data undo signal flag
//        self.undoingNoteChanges = YES;
//    }
    
}

- (void)undoManagerWillRedo:(NSNotification *)aNotification
{
    
    NSUndoManager *undoManager = [aNotification object];
    NSString *undoMessage = [NSString stringWithFormat:NSLocalizedString(@"Redone\n%@", @"Redone"), [undoManager redoActionName]];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.undoMessenger showInWindow:[self mainWindow] withMessage:undoMessage];
    });

//    // try to identify undo action target by name
//    NSUndoManager *undoManager = [aNotification object];
//    NSString *undoActionName = [undoManager redoActionName];
//    NSString *undoPrefix = NSLocalizedString(@"Changes in Note", @"Undo Changes in Note");
//    if (!NSEqualRanges([undoActionName rangeOfString:undoPrefix], NSNotFoundRange)) {
//        // set the core data undo signal flag
//        self.undoingNoteChanges = YES;
//    }
    
}

//- (void)undoManagerDidUndo:(NSNotification *)aNotification
//{
//    
//    NSUndoManager *undoManager = [aNotification object];
//    NSString *undoMessage = [NSString stringWithFormat:NSLocalizedString(@"Undone\n%@", @"Undone"), [undoManager undoActionName]];
//   
//    [OverlayViewController showInWindow:[self mainWindow] withMessage:undoMessage];
//    
//    // clear the core data undo signal flag
////    self.undoingNoteChanges = NO;
//    
//}
//
//- (void)undoManagerDidRedo:(NSNotification *)aNotification
//{
//    
//    
//    NSUndoManager *undoManager = [aNotification object];
//    NSString *undoMessage = [NSString stringWithFormat:NSLocalizedString(@"Redone\n%@", @"Redone"), [undoManager redoActionName]];
//    
//    [OverlayViewController showInWindow:[self mainWindow] withMessage:undoMessage];
//    
//}

- (void)cleanup;
{

    if (!self.clean) {
        // tell it to the main window (giving it a chance to save its prefs)
        [self.mainWindowController documentWillClose];
        // save our own prefs
        [self savePreferences];
        // flag that cleanup has been performed
        self.clean = YES;
    }
    
}

- (void)savePreferences
{

    // store preferences on a DB basis
//    [NPDocumentPreference setPrefInteger:self.zoomFactor * 100 forType:@"View" withName:@"ZoomFactor" inManagedObjectContext:self.prefsContext];
    
    [self saveWindowsPreferences];
    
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
    
    // strip first controller which is Main Window already saved by Main window controller
    windowControllers = [windowControllers subarrayWithRange:NSMakeRange(1, count - 1)];
    count = windowControllers.count;
	NSMutableArray *windowsArray = [NSMutableArray arrayWithCapacity:count];
    for (NPNoteWindowController *windowController in windowControllers) {
        [windowsArray addObject:@{@"noteID" : windowController.noteItem.objectID.URIRepresentation,
                                  @"windowFrame" : [windowController.window stringWithSavedFrame],
                                  @"windowOrder" : @([orderedWindows indexOfObject:windowController.window]),
                                  @"windowMinimized" : @([windowController.window isMiniaturized]),
                                  @"zoomFactor": @(windowController.noteTextView.zoomFactor)}];
    }
    
	NSData *windowsArrayData = [NSKeyedArchiver archivedDataWithRootObject:windowsArray];
    [NPDocumentPreference setPrefBlob:windowsArrayData
                            forType:@"Window"
                           withName:@"SubWindows"
             inManagedObjectContext:self.prefsContext];
    
    // make sure prefs get saved in context
    if (self.prefsContext.persistentStoreCoordinator.persistentStores.count > 0) {
        [self.prefsContext save:NULL];
    }

}

- (void)loadPreferences
{
 
    // load preferences on a DB basis

    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        // is a first open for this document
        [self addDefaultCategories];        
    }
    
    [self loadWindowsPreferences];
    
//    self.zoomFactor = [NPDocumentPreference prefIntegerForType:@"View" withName:@"ZoomFactor" defaultValue:100 inManagedObjectContext:self.prefsContext] / 100.0;
//    
//    if (self.zoomFactor != 1.0) {
//        [self zoomToFactor:self.zoomFactor];
//    }    
    
}

- (void)loadWindowsPreferences
{
    
//    self.checkMenu = YES; don't remember what it's for, just remove it
    
    // the subwindows
    NSData *windowsArrayData = [NPDocumentPreference prefBlobForType:@"Window"
                                                               withName:@"SubWindows"
                                                           defaultValue:nil
                                                 inManagedObjectContext:self.prefsContext];
    
    if (windowsArrayData) {
        NSArray *windowsArray = [NSKeyedUnarchiver unarchiveObjectWithData:windowsArrayData];
        if (windowsArray) {
            // build a descriptor and sort the windows
            NSSortDescriptor *windowsSortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"windowOrder"
                                                                                  ascending:YES
                                                                                   selector:@selector(compare:)];
            windowsArray = [windowsArray sortedArrayUsingDescriptors:@[windowsSortDescriptor]];
            
            @try {
                
                for (NSDictionary *windowDictionary in windowsArray) {
                    // get ID of the Note object managed by the window
                    NSManagedObjectID *noteID = [self.managedObjectContext.persistentStoreCoordinator managedObjectIDForURIRepresentation:windowDictionary[@"noteID"]];
                    
                    // get the Note object from the ID
                    NSError __autoreleasing *error;
                    NPNote *noteItem = (NPNote *)[self.managedObjectContext existingObjectWithID:noteID error:&error];
                    if (noteItem) {
                        // got a note, open a window for it
                        NPNoteWindowController *noteWindowController = [self openNoteWindow:noteItem];
                        [noteWindowController setShouldCascadeWindows:NO];
                        [noteWindowController.window setFrameFromString:windowDictionary[@"windowFrame"]];
                        // ensure window visibility
                        [noteWindowController.window validateWindowPosition];
                        [noteWindowController showWindow:self];
                        if ([windowDictionary[@"windowMinimized"] boolValue]) {
                            [[noteWindowController window] miniaturize:self];
                        }
                        if (windowDictionary[@"zoomFactor"]) {
                            [noteWindowController zoomToFactor:[windowDictionary[@"zoomFactor"] floatValue]];
                        }
                    } else if (error)
                        NSLog(@"Could note retrieve a note by ID. %@", error.localizedDescription);
                }
            }
            
            @catch (NSException *exception) {
                NSLog(@"Error processing windows data. %@", exception.reason);
            }
            
        }
       
    }
    
}

#pragma mark - Security handling

- (void)setRequirePassword:(BOOL)value withPassword:(NSString *)pass
{
    
	self.requirePassword = value;
	self.password = pass;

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
        [self.prefsContext save:NULL];
    }
    
}


#pragma mark - Categories handling

- (NSArray *)selectedCategories
{
    
    return [[self mainWindowController] selectedCategories];
    
}

- (NSArray *)selectedCategoryIDs
{
    
    return [[self mainWindowController] selectedCategoryIDs];
    
}

#pragma mark - Notes handling

// public

- (NPNote *)selectedNote
{
    
    return [[self mainWindowController] selectedNote];
    
}

- (void)showNotesInMainWindowList:(NSArray *)notes;
{

    [[self mainWindowController] selectNotes:notes scrollingToSelection:YES];
    
}

//private

- (void)updateObservedNote:(NPNote *)observedNote
{
    
    if (observedNote == self.observedNote) {
        return;
    }
    
    [self.observedNote removeObserver:self forKeyPath:@"noteTitle"];
    [self.observedNote removeObserver:self forKeyPath:@"noteStyles"];
    [self.observedNote removeObserver:self forKeyPath:@"categories"];
    
    self.observedNote = observedNote;
    
    [self.observedNote addObserver:self
                        forKeyPath:@"noteTitle"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];
    
    [self.observedNote addObserver:self
                        forKeyPath:@"noteStyles"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];
    
    [self.observedNote addObserver:self
                        forKeyPath:@"categories"
                           options:0
                           context:KVO_CONTEXT_OBSERVED_NOTE_CONTENTS_CHANGED];
    
}

- (void)observedNoteStylesChanged
{
    
//    if (self.undoingNoteChanges) {
//        
//        if ([self hasWindowForNote:self.observedNote]) {
//            // note is open in a separate note window, let it handle the refresh
//            return;
//        }
//        
//        // the attribute affected by changes is the note's text and has been modified by an undo action so we need to update the note text field's contents
//        [[self mainWindowController] refreshNoteText];
//
//    }

}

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
    
    if (!categories && (note.managedObjectContext == self.managedObjectContext)) {
        // nil categories in the same context will be handled as duplicate, try to derive them from the note itself
        categories = note.categories.allObjects;
    }
    
    NSSet *categoriesSet;
    
    if (self.managedObjectContext != context) {
        
        // operating in different contexts, get the categories by ID
        categoriesSet = [NSSet setWithArray:[NPGlobalConstants getManagedObjects:categories inContext:context]];
        
    } else {
        
        categoriesSet = [NSSet setWithArray:categories];
        
    }
	
	// set up a note with the imported data
    NPNote *newNote = [NPNote noteWithNote:note
                    inManagedObjectContext:context
                             forCategories:categoriesSet];
    
	// pass it up
	return newNote;
	
}

#pragma mark - Data handling

// public

- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray
{
    
    if (IDArray && IDArray.count > 0) {
        // got something to work with
        
        // get our persistent store coordinator
        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
        
        // set up a mutable array to hold the retrieved objects
        NSMutableArray *objects = [NSMutableArray arrayWithCapacity:IDArray.count];
        for (id URI in IDArray) {
            // get the object ID from the coordinator
            NSManagedObjectID *objectID = [coordinator managedObjectIDForURIRepresentation:URI];
            if (objectID) {
                // get the object from the context, but only if it actually exists
                NSManagedObject *object = [self.managedObjectContext existingObjectWithID:objectID error:nil];
                if (object) {
                    // make sure we got one and add it to the array
                    [objects addObject:object];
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
    [fetchRequest setPredicate:emptyPredicate];
    NSError * __autoreleasing error = nil;
    NSArray *emptyNotesArray = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    if (!error && emptyNotesArray.count > 0) {
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        for (NSManagedObject *object in emptyNotesArray) {
            [self.managedObjectContext deleteObject:object];
        }
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
    }
    
}

- (void)deleteNotes:(NSArray *)notesToDelete
{
    
    // delete the passed notes
    
    // get our managed object context
    NSManagedObjectContext *context = self.managedObjectContext;
    
//    // make sure objects are valid in context
//    NSError * __autoreleasing error;
//    if (context.persistentStoreCoordinator.persistentStores.count > 0) {
//        // we're going to delete these notes, so make sure we're up to date
//        if (![context save:&error]) {
//            NSLog(@"save failed in new empty note creation: %@", error.localizedDescription);
//        }
//    }

    for (NPNote *note in notesToDelete) {
        
        // handle note windows
        NPNoteWindowController *noteWindowController = [self noteWindowControllerForNote:note];
        if (noteWindowController) {
            // close the window of a deleted note
            [noteWindowController close];
        }
        
            // kill relationships
            [note setCategories:nil];
            // do the thing
            [context deleteObject:note];

    }
    
}

- (void)addNotes:(NSArray *)notes
  intoCategories:(NSArray *)categories
completionHandler:(void (^)(NSArray *addedNotes))completionHandler
{
    
    //  get the coordinator
    NSPersistentStoreCoordinator *coordinator = [self.managedObjectContext persistentStoreCoordinator];
    
    if (coordinator.persistentStores.count == 0) {
        // document never saved yet, we must create a destination file for import
        
        // we don't want this action to be registered by the undo system
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        
        // still document must be marked as changed
        [self updateChangeCount:NSChangeDone];
        
        // re-enable the undo system registration
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
        
        // create a file for our coordinator
        [self autosaveWithImplicitCancellability:YES completionHandler:^(NSError * _Nullable errorOrNil) {
            if (!errorOrNil) {
                // recursively call this method once the save has completed
                [self addNotes:notes
                intoCategories:categories
             completionHandler:completionHandler];
            }
        }];
        
        // bail out
        return;
    }
    
    // be sure to commit editing here
    [[self mainWindowController] endEditing];
    
	if (notes.count > BATCH_COUNT) {
        // if notes to process are more than 15 , use a progress panel thread
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];

        NSMutableDictionary *userDictionary = [NSMutableDictionary dictionary];
        
        [userDictionary setObject:notes forKey:@"notes"];
        
        if (categories) {
            [userDictionary setObject:categories forKey:@"categories"];
        }
        
        // make sure we pass a valid object to dictionary when no category is passed
        if (completionHandler) {
            [userDictionary setObject:completionHandler forKey:@"completionHandler"];
        };
        
        // execute the add from a progress panel sheet thread
		[progressPanel runWithWindow:[self windowForSheet]
							  target:self
							selector:@selector(addNotesWithDictionary:)
					  userDictionary:userDictionary];
		
	} else {
		// process them straight away in main thread
		[self addNotes:notes
        intoCategories:categories
     withProgressPanel:nil
     completionHandler:completionHandler];
	}
    
}

// private

- (void)addNotesWithDictionary:(NSDictionary *)addDictionary
{
	
	// called by progress panel with a dictionary contaning an array of URLs and maybe other optional objects
	
    // required
	NSArray *notes = addDictionary[@"notes"];
    if (notes) {
        // optional
        NPProgressPanelController *progressPanel = addDictionary[@"progressPanel"];
        NSArray *categories = addDictionary[@"categories"];
        void (^completionHandler)(NSArray *) = addDictionary[@"completionHandler"];
        
        // call the importer method with the URLs array
        [self addNotes:notes
        intoCategories:categories
     withProgressPanel:progressPanel
     completionHandler:completionHandler];
    }
	
}

- (void)addNotes:(NSArray *)notes
  intoCategories:(NSArray *)categories
withProgressPanel:(NPProgressPanelController *)progressPanel
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;
{
	
	// vars needed to handle the batch import and the progress panel
	NSUInteger notesCount = notes.count;
	NSUInteger count = 0;
	
	if (notesCount == 0) {
		// no notes to add
		return;
	}
	
	if (progressPanel) {
		// we have a progress panel to handle
        dispatch_async(dispatch_get_main_queue(), ^{
            //[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
            [progressPanel setMessage:NSLocalizedString(@"Adding note:", @"Adding Note Message")];
        });
	}
    
	// init an array ready to hold the added note items
	NSMutableArray *addedNotes = [[NSMutableArray alloc] initWithCapacity:notes.count];
	
    // use our managed object context for import, can't use it in a different thread from the one in which it was created, that is the main thread in our case
    NSManagedObjectContext *importContext = self.managedObjectContext;
	
    while (count < notesCount) {
        
        // batch add 15 notes at a time
        NSRange batchRange = NSMakeRange(count, MIN(BATCH_COUNT, notesCount - count));
        // fill a subarray with 15 or less Note objects
        NSArray *batchArray = [notes subarrayWithRange:batchRange];
        
        // process batches in own autorelease pool
        @autoreleasepool {
            
            for (NPNote *note in batchArray) {
                // increment count
                count++;
                if (progressPanel) {
                    // handle the progress panel
                    dispatch_async(dispatch_get_main_queue(), ^{
                        double delta = (count * 100)/notesCount;
                        if (delta > [progressPanel progressBarValue]) {
                            [progressPanel setProgressBarValue:delta];
                        }
                        
                        NSString *noteTitle = note.noteTitle;
                        if (!noteTitle) {
                            noteTitle = kEmptyNoteName;
                        }
                        
                        [progressPanel setDetails:noteTitle];
                    });
                    
                    if ([progressPanel stopped]) {
                        // user stopped the import, set count var to exit the add loop
                        count = notesCount;
                        //					NSLog(@"Stop executed");
                        // exit the batch loop
                        break;
                    }
                    
                }
                
                // operations on managed object context must be always performed on main thread
                if ([NSThread isMainThread]) {
                    // we're on main thread already, proceed as usual
                    // create the note item
                    NPNote *noteItem = [self noteFromNote:note
                                   inManagedObjectContext:importContext
                                            forCategories:categories];
                    if (noteItem) {
                        // valid note dictionary, add it to the array to process,
                        [addedNotes addObject:noteItem];
                    }
                } else {
                    // we're not on main thread, dispatch the operation on main
                    NPNote __block *noteItem = nil;
                    // create the note item in the main thread
                    dispatch_queue_t mainQueue = dispatch_get_main_queue();
                    dispatch_sync(mainQueue, ^{
                        noteItem = [self noteFromNote:note
                               inManagedObjectContext:importContext
                                        forCategories:categories];
                    });
                    if (noteItem) {
                        // valid note dictionary, add it to the array to process,
                        [addedNotes addObject:noteItem];
                    }
               }

                
            }
            
            // operations on managed object context must be always performed on main thread
           if ([NSThread isMainThread]) {
               // we're on main thread already, proceed as usual
               // save the batch
                NSError * __autoreleasing error;
                [importContext save:&error];
                if (error) {
                    NSLog(@"Error saving import batch");
                }
            } else {
                // we're not on main thread, dispatch the operation on main
                // save the batch in the main thread
                dispatch_queue_t mainQueue = dispatch_get_main_queue();
                dispatch_sync(mainQueue, ^{
                    NSError * __autoreleasing error;
                    [importContext save:&error];
                    if (error) {
                        NSLog(@"Error saving import batch");
                    }
                });
            }
            
        }
        
    }
    
    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}
    
    if (completionHandler) {
        // execute the completion block, if any
        completionHandler(addedNotes);
    }
	
}

#pragma mark - import handling

// public
- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        completionHandler:(void (^)(NSArray *))completionHandler
{
    
    //  get the coordinator
    NSPersistentStoreCoordinator *coordinator = [self.managedObjectContext persistentStoreCoordinator];
    
    if (coordinator.persistentStores.count == 0) {
        // document never saved yet, we must create a destination file for import
        
        // we don't want this action to be registered by the undo system
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        
        // still document must be marked as changed
        [self updateChangeCount:NSChangeDone];
        
        // re-enable the undo system registration
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
        
        // create a file for our coordinator
        [self autosaveWithImplicitCancellability:YES completionHandler:^(NSError * _Nullable errorOrNil) {
            if (!errorOrNil) {
                // recursively call this method once the save has completed
                [self importNotesAtURLs:URLs
                         intoCategories:categories
                      completionHandler:completionHandler];
            }
        }];
        
        // bail out
        return;
    }
	
	NSFileManager *fileManager = [[NSFileManager alloc] init];
	// init the array to contain the flattened URLs
	NSMutableArray *flattenedURLS = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
	for (NSURL __strong *noteURL in URLs) {
        
        // URL approach
        
        // Retrieve whether a directory. From NSURLIsDirectoryKey
        NSNumber * __autoreleasing isDirectory = @(NO);
        [noteURL getResourceValue:&isDirectory forKey:NSURLIsDirectoryKey error:NULL];
        
        if (isDirectory.boolValue) {
            // check if it's a package
            NSNumber * __autoreleasing isPackage = @(NO);
            [noteURL getResourceValue:&isPackage forKey:NSURLIsPackageKey error:NULL];
            if (isPackage.boolValue) {
                // it's a package so treat it as a file
                isDirectory = @(NO);
            }
            
        }

        if (isDirectory.boolValue) {
            
            NSDirectoryEnumerator *dirEnumerator = [fileManager enumeratorAtURL:noteURL
                                                     includingPropertiesForKeys:@[NSURLIsDirectoryKey, NSURLIsAliasFileKey, NSURLFileResourceTypeKey]
                                                                        options:NSDirectoryEnumerationSkipsHiddenFiles | NSDirectoryEnumerationSkipsPackageDescendants
                                                                   errorHandler:nil];
            
            for (NSURL *URL in dirEnumerator) {
                
                NSNumber * __autoreleasing boolResult = @(NO);
                
                // filter out directories
                [URL getResourceValue:&boolResult
                               forKey:NSURLIsDirectoryKey
                                error:nil];
                
                if (boolResult.boolValue) {
                    // check if it's a package
                    NSNumber * __autoreleasing isPackage = @(NO);
                    [URL getResourceValue:&isPackage forKey:NSURLIsPackageKey error:NULL];
                    
                    if (isPackage.boolValue) {
                        // it's a package so treat it as a file
                        boolResult = @(NO);
                    }
                    
                } else {

                    NSString * __autoreleasing stringResult = nil;
                    
                    // filter out not regular files
                    [URL getResourceValue:&stringResult
                                   forKey:NSURLFileResourceTypeKey
                                    error:nil];
                    
                    if (stringResult != NSURLFileResourceTypeRegular) {
                        boolResult = @(YES);
                    }
                    
                }

                if (boolResult.boolValue) {
                    continue;
                }
                
                // filter out aliases since sandbox plays not nice with them
                [URL getResourceValue:&boolResult
                               forKey:NSURLIsAliasFileKey
                                error:nil];
                
                if (boolResult.boolValue) {
                    continue;
                }
                
//                NSString * __autoreleasing stringResult = nil;
//                
//                // filter out not regular files
//                [URL getResourceValue:&stringResult
//                               forKey:NSURLFileResourceTypeKey
//                                error:nil];
//                
//                if (stringResult != NSURLFileResourceTypeRegular) {
//                    continue;
//                }
                
                // at last add the file to the array to process
                [flattenedURLS addObject:URL];
                
            }
            
        } else {
            
            // it is a file, add it to the list
            [flattenedURLS addObject:noteURL];
            
        }

		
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
//		BOOL isDirectory = NO;
//		
//		NSString *notePath = [noteURL path];
//		
//        // make sure the file exists
//        // this file manager method will tell if it's a folder even if it's actually a symbolic link pointing to a folder
//		if ([fileManager fileExistsAtPath:notePath isDirectory:&isDirectory]) {
//			NSError * __autoreleasing error = nil;
//			
//			// get the file's attributes
//			NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:notePath error:&error];
//			if (error) {
//				// an error occurred, so skip this item
//				continue;
//			}
//			
//			if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
//                
//				// got some symbolic link so let's get the original item
//				notePath = [fileManager destinationOfSymbolicLinkAtPath:notePath error:&error];
//				if (error) {
//					// an error occurred, so skip this item
//					continue;
//				}
//				// set the URL to original item
//				noteURL = [NSURL URLWithString:[notePath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
//                
//			}
//            
//			if (isDirectory && ![[NSWorkspace sharedWorkspace] isFilePackageAtPath:notePath]) {
//				// scan a directory but not a file package
//				NSArray *directoryContents = [fileManager contentsOfDirectoryAtPath:notePath error:&error];
//				if (error) {
//					// an error occurred, so skip this item
//					continue;
//				}
//				for (NSString __strong *containedNote in directoryContents) {
//					error = nil;
//					isDirectory = NO;
//					containedNote = [notePath stringByAppendingPathComponent:containedNote];
//					if ([fileManager fileExistsAtPath:containedNote isDirectory:&isDirectory]) {
//						if ([NPGlobalConstants fileIsInvisibleAtPath:containedNote]) {
//							continue;
//						}
//						if (!isDirectory
//							|| [[NSWorkspace sharedWorkspace] isFilePackageAtPath:containedNote]) {  // don't go too deep into folders but try to work with packages
//							fileAttributes = [fileManager attributesOfItemAtPath:containedNote error:&error];
//							if (error) {
//								// an error occurred, so skip this item
//								continue;
//							}
//							if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
//								containedNote = [fileManager destinationOfSymbolicLinkAtPath:containedNote error:&error];
//								if (error) {
//									// an error occurred, so skip this item
//									continue;
//								}
//							}
//							
//							// at last add the file to the array to process
//							[flattenedURLS addObject:[NSURL fileURLWithPath:containedNote]];
//                            
//						}
//					}
//				}
//				
//			} else {
//				
//				// at last add the file to the array to process
//				[flattenedURLS addObject:noteURL];
//				
//			}
//			
//		}
		
	}
	
	// call the designated method
	[self importNotesAtFlattenedURLs:flattenedURLS
                      intoCategories:categories
                   completionHandler:completionHandler];
	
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

    // remove notes limit for unregistered apps
//    if (![self checkAddNoteRegistrationLimit:URLs.count showWarning:YES]) {
//        return;
//    }
    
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
        dispatch_async(dispatch_get_main_queue(), ^{
            [progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import Window Title")];
            // show the barber pole while reading the files
            [progressPanel setProgressBarValue:-1];
            [progressPanel setMessage:NSLocalizedString(@"Importing file:", @"Importing File Message")];
        });
	}
    
	// vars needed to handle the progress panel
    NSUInteger URLsCount = [URLs count];
    
    if (URLsCount == 0) {
        // no notes to add
		return;
    }

    // Make sure to save changes
    [self.managedObjectContext processPendingChanges ];
    
    // create a separate import context, this will gain benefits like unheard notificatios and disabled undo
    NSManagedObjectContext *importContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    NSPersistentStoreCoordinator *coordinator = [self.managedObjectContext persistentStoreCoordinator];
    [importContext setPersistentStoreCoordinator:coordinator];
    importContext.undoManager = nil;
    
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
                        dispatch_async(dispatch_get_main_queue(), ^{
                            double delta = (count * 100)/URLsCount;
                            if (delta > [progressPanel progressBarValue]) {
                                [progressPanel setProgressBarValue:delta];
                            }
                            
                            [progressPanel setDetails:[[noteURL path] lastPathComponent]];
                        });
                        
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
                
                // save here since we know the context was created in this thread
                NSError * __autoreleasing error;
                [importContext save:&error];
                if (error) {
                    NSLog(@"Error saving import batch: %@", error);
                }
            }
        }

    }];
    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}

    if (completionHandler) {
        // execute the completion handler, if any
        // make sure to pass objects in the correct context
        completionHandler([NPGlobalConstants getManagedObjects:importNotesArray inContext:self.managedObjectContext]);
    }
	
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
															 error:nil];
	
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
    
    NSError __autoreleasing *error = nil;
    BOOL success = [noteFile writeToURL:noteURL
                               options:NSFileWrapperWritingAtomic
                   originalContentsURL:nil
                                 error:&error];
    
    if (!success) {
        NSLog(@"%@", [error localizedDescription]);
    }
    
    return success;
	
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
                                                              error:nil];
		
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
        
        // URL approach
        NSNumber * __autoreleasing boolResult = @(NO);
        
        // filter out directories
        [noteURL getResourceValue:&boolResult
                           forKey:NSURLIsDirectoryKey
                            error:nil];
        
        if (boolResult.boolValue) {
            
			// get a name for the file
			noteName = [[note.noteTitle stringByReplacingOccurrencesOfString:@":" withString:@"-"] stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
			if (ext) {
				// add the extension if we got one
				noteName = [noteName stringByAppendingPathExtension:ext];
			}
            
            // get an unique name for the file
            noteName = [fileManager uniqueFileName:noteName forPath:[noteURL path]];
			
			// build an URL for the file
            NSString *notePath = [noteURL.path stringByAppendingPathComponent:noteName];
            exportedNoteURL = [NSURL fileURLWithPath:notePath isDirectory:NO];

		} else {
			
			// we already have a valid URL for the file
			noteName = [[noteURL path] lastPathComponent];
			exportedNoteURL = noteURL;
			
		}

        
//		BOOL isDirectory = NO;
//
//		if ([fileManager fileExistsAtPath:[noteURL path] isDirectory:&isDirectory] && isDirectory) {
//            
//			// get a name for the file
//			noteName = note.noteTitle;
//			if (ext) {
//				// add the extension if we got one
//				noteName = [noteName stringByAppendingPathExtension:ext];
//			}
//
//            // get an unique name for the file
//            noteName = [fileManager uniqueFileName:noteName forPath:[noteURL path]];
//			
//			// build an URL for the file
//            NSString *notePath = [noteURL.path stringByAppendingPathComponent:noteName];
//            exportedNoteURL = [NSURL fileURLWithPath:notePath isDirectory:NO];
//            
//		} else {
//			
//			// we already have a valid URL for the file
//			noteName = [[noteURL path] lastPathComponent];
//			exportedNoteURL = noteURL;
//			
//		}
		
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
    
    // be sure to commit editing here
    [[self mainWindowController] endEditing];

	if ([notesToExport count] > 15) {
		// use a progress panel thread if exporting more than 15 notes
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		// work with security scoped bookmark instead of plain URL
        NSError __autoreleasing *error;
        NSData *bookmarkData = [noteURL bookmarkDataWithOptions:NSURLBookmarkCreationWithSecurityScope
                            includingResourceValuesForKeys:nil
                                             relativeToURL:nil
                                                          error:&error];
        
        if (error) {
            NSLog(@"%@", error.localizedDescription);
        }
        
		NSDictionary *userDictionary = @{@"notesToExport": notesToExport,
                                         @"bookmarkData": bookmarkData};
//                                         @"noteURL": noteURL};

        // removed support for exportedFileNames because we will perform export in a thread and by the time the array is filled this method has already returned to the caller with an empty array. We could cheat here passing just note names that could however be incorrect at the end of the actual export operation.
//		if (exportedFilesNames) {
//			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, exportedFilesNames, nil]
//														 forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", @"exportedFilesNames", nil]];
//		} else {
//			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, nil]
//                                                         forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", nil]];
//		}
		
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
    NSData *bookmarkData = exportDictionary[@"bookmarkData"];
    
    // work with security scoped bookmarks instead of plain URL
    NSError __autoreleasing *error;
    NSURL *noteURL = [NSURL URLByResolvingBookmarkData:bookmarkData
                                               options:NSURLBookmarkResolutionWithSecurityScope
                                         relativeToURL:nil
                                   bookmarkDataIsStale:nil
                                                 error:&error];
    
    if (error) {
        NSLog(@"%@", error.localizedDescription);
        [progressPanel endProgress];
        return;
    }
    
    if (![noteURL startAccessingSecurityScopedResource]) {
        NSLog(@"bookmark access denied");
        [progressPanel endProgress];
        return;
    }
    
//	NSURL *noteURL = exportDictionary[@"noteURL"];  // [exportDictionary objectForKey:@"noteURL"];
    
    // removed support for exportedFileNames because we will perform export in a thread and caller needing this info has already returned
//	NSMutableArray *exportedFilesNames = exportDictionary[@"exportedFilesNames"];
	
	// call the designated method
	[self exportNotes:notesToExport
				toURL:noteURL
   exportedFilesNames:nil
	withProgressPanel:progressPanel];
    
    [noteURL stopAccessingSecurityScopedResource];
	
}

- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel
{
    
	if (progressPanel) {
		// we have a progress panel to handle
        dispatch_async(dispatch_get_main_queue(), ^{
            [progressPanel setWindowTitle:NSLocalizedString(@"Export", @"Export Window Title")];
            [progressPanel setMessage:NSLocalizedString(@"Exporting to file:", @"Exporting to File Message")];
        });
	}
	
	// vars needed to handle the progress panel
	NSUInteger notesCount = [notesToExport count];
	__block NSUInteger count = 1;
	
	for (NPNote *note in notesToExport) {
		
		// call the designated method that will return the name of exported file if successful
		NSString *noteName = [self exportNote:note
                                        toURL:noteURL
                                       asType:self.formatForExport];
		
		if (noteName) {
			// export succeeded
			if (progressPanel) {
				// handle the progress panel
                dispatch_async(dispatch_get_main_queue(), ^{
                    double delta = (count++*100)/notesCount;
                    if (delta > [progressPanel progressBarValue]) {
                        // progress bar needs update
                        [progressPanel setProgressBarValue:delta];
                    }
                    [progressPanel setDetails:noteName];
                });
                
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
		[savePanel setTitle:NSLocalizedString(@"Export Note", @"Export Note Panel Title")];
		[savePanel setNameFieldLabel:NSLocalizedString(@"Save as:", @"Save as")];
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
                              
                              if (result == NSModalResponseOK) {
                                  
                                  // the user confirmed single note export, we got note ID in the context info
                                  
                                  // be sure to commit editing here
                                  [[self mainWindowController] endEditing];

                                  [self exportNote:note
                                             toURL:[savePanel URL]
                                            asType:self.formatForExport];
                                  
                              }
                              
                              // reset props that may have been changed in the save panel to default
                              self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
                              self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];

                          }
         
         ];
		
	} else if ([notesToExport count] > 1) {
		// multiple notes export
		NSOpenPanel *saveDirectoryPanel = [NSOpenPanel openPanel];
		[saveDirectoryPanel setCanChooseFiles:NO];
		[saveDirectoryPanel setCanChooseDirectories:YES];
		[saveDirectoryPanel setCanCreateDirectories:YES];
		[saveDirectoryPanel setPrompt:NSLocalizedString(@"Export", "Export Folder Button")];
		[saveDirectoryPanel setMessage:NSLocalizedString(@"Choose a folder destination for the exported notes.", @"Choose a folder destination for the exported notes")];
		
		[saveDirectoryPanel setAccessoryView:[NPSavePanelController saveAccessoryView:self.formatForExport
                                                                      preferredFormat:nil
                                                                               target:self
                                                                 formatsPopupSelector:@selector(formatsPopupChanged:)
                                                               encodingsPopupSelector:@selector(encodingsPopupChanged:)]];
		
        [saveDirectoryPanel beginSheetModalForWindow:[self windowForSheet]
                                   completionHandler:^(NSInteger result) {
                                       
                                       [saveDirectoryPanel orderOut:nil];
                                       
                                       if (result == NSModalResponseOK) {
                                           // the user confirmed multiple notes export, we got notes array in the context info
                                           [self exportNotes:notesToExport
                                                       toURL:[[saveDirectoryPanel URLs] objectAtIndex:0]
                                          exportedFilesNames:nil];
                                           
                                       } else {
                                           // reset props that may have been changed in the save panel to default
                                           self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
                                           self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
                                           
                                       }
                                       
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

#pragma mark - Windows handling

// public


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

- (BOOL)hasWindowForNote:(NPNote *)note
{
    
    return [self noteWindowControllerForNote:note] != nil;
    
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

// private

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

// carefully override in NSPersistentDocument since it's used by framework for the window title menu!
- (NSWindow *)windowForSheet
{
	
    if (self.sheetForPrinting) {
        // show print sheets on the key window
        return [self keyWindow];
    }
    
	// call super implementation
	return [super windowForSheet];
	
}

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

#pragma mark - Text handling

- (NSDictionary *)defaultStringAttributes
{
    
    return [self documentController].defaultStringAttributes;
    
}

#pragma mark - Zoom handling

//- (CGFloat)normalizedFactor:(CGFloat)factor quantum:(CGFloat)quantum
//{
//    NSInteger intFactor = (NSInteger)(factor * 100);
//    NSInteger intQuantum = (NSInteger)(quantum * 100);
//    NSInteger remainder = intFactor % intQuantum;
//    if (remainder > 0) {
//        return (CGFloat)(intFactor - remainder) / 100.0;
//    }
//    return factor;
//}
//
//- (void)zoomToFactor:(CGFloat)factor
//{
//    self.zoomFactor = factor;
//    for (id<NPNoteDataProvider> provider in self.windowControllers) {
//        NPTextView *textView = provider.noteTextView;
//        [textView zoomToFactor:factor];
//    }
//}
//
//- (void)magnifyTextView:(NSNotification *)notification
//{
//    CGFloat factor = [[(NSDictionary *)notification.object valueForKey:@"zoomFactor"] floatValue];
//    [self zoomToFactor:factor];
//}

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

- (void)runModalPrintOperation:(NSPrintOperation *)printOperation delegate:(id)delegate didRunSelector:(SEL)didRunSelector contextInfo:(void *)contextInfo
{
    
    // set the printing flag
    self.sheetForPrinting = YES;
    
    [super runModalPrintOperation:printOperation
                         delegate:delegate
                   didRunSelector:didRunSelector
                      contextInfo:contextInfo];
    
    // clear the printing flag
    self.sheetForPrinting = NO;
    
}

- (NSView *)printableViewForPrintInfo:(NSPrintInfo *)printInfo
{
    
    // get the printable view from the controller of the frontmost window
    id<NPNoteDataProvider> controller = (id<NPNoteDataProvider>)[self keyWindowController];
    
    return [controller printView];
    
}

- (NSPrintOperation *)printOperationWithSettings:(NSDictionary *)printSettings error:(NSError **)outError
{
	
	// get a custom print info
	NSPrintInfo *printInfo = [self printInfo];
	// Get the margins from prefs
	double x = [[NSUserDefaults standardUserDefaults] doubleForKey:kLeftRightPrintMargins];
	[printInfo setLeftMargin:x];   //72.0];
	[printInfo setRightMargin:x]; //72.0];
	x = [[NSUserDefaults standardUserDefaults] doubleForKey:kTopBottomPrintMargins];
	[printInfo setTopMargin:x];   //72.0];
	[printInfo setBottomMargin:x];  //72.0];
                                        // get the page numbering prefs
    BOOL numberPages = [[NSUserDefaults standardUserDefaults] boolForKey:kNumberPagesWhenPrinting];
    if ([printSettings count] || numberPages) {
		// we got entries in printsettings that need to be added to the print info
		[[printInfo dictionary] addEntriesFromDictionary:printSettings];
		if (numberPages) {
			[[printInfo dictionary] setValue:[NSNumber numberWithBool:YES] forKey:NSPrintHeaderAndFooter];
		}
    }
	
	// get a view suitable for print
	NSView *printableView = [self printableViewForPrintInfo:printInfo];
	// use it to set up a print operation
	NSPrintOperation *op = [NSPrintOperation printOperationWithView:printableView printInfo:printInfo];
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

// override the document printInfo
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

// public

- (id)categoriesController
{
    // the delegate for the category tags token field is the Main window's categories controller
    return [[self mainWindowController] categoriesController];
    
}

- (id)delegateForHistoryMenu;
{
    
    // the delegate for the history menu is the Main window controller
    return [self mainWindowController];
    
}

//- (id)delegateForShareMenu;
//{
//    
//    // the delegate for the history menu is the Main window controller
//    return [self mainWindowController];
//    
//}

- (NSMenu *)historyMenu
{

    // the History menu of the application's main menu
    return [[self documentController] historyMenu];
    
}

- (void)noteDataProviderDidBecomeMain:(id <NPNoteDataProvider>)provider
{
    
    // a new provider has got the user attention
    
    // update the shared info panel
    [self updateSelectionForProvider:provider];
    
    // tell it to everybody (the Document controller will notice)
    [self postNotification:NPDocumentActivateNotification];
    
}

- (void)noteDataProviderDidResignMain:(id <NPNoteDataProvider>)provider
{
    
    // a provider has lost the user attention

    // tell it to everybody (the Document controller will notice)
    [self postNotification:NPDocumentDeactivateNotification];
    
}

- (id<NPNoteDataProvider>)noteDataProviderMatchingProvider:(id<NPNoteDataProvider>)aProvider
{
    
    // get all providers managing the same noteItem as the passed provider
    NSArray *providers = [self providersForNote:aProvider.noteItem];
    
    for (id<NPNoteDataProvider> provider in providers) {
        if (provider != aProvider) {
            // the provider is not the one passed as parameter, so return it as the matching one
            return provider;
        }
    }
    
    // none found
    return nil;
    
}

- (void)updateNoteInfo
{
	
	// helper method, will get the current data provider and call the designated method
	
	id <NPNoteDataProvider> noteDataProvider = (id <NPNoteDataProvider>)[self keyWindowController];
	
	// call the designated method
	[self updateSelectionForProvider:noteDataProvider];
	
}

- (void)updateSelectionForProvider:(id <NPNoteDataProvider>)noteDataProvider
{
    
    // init a note item
    NPNote *noteItem = nil;
    
    // get the provider's selection
    NSArray *notes = noteDataProvider.selectedNotes;
    
    // count the selected notes
	NSUInteger selectionCount = notes.count;
    
    if (selectionCount == 1) {
        // only 1 note selected, set it as our note item
        noteItem = notes[0];
    }
    
    // make sure we're observing the correct note item (nil for multiple or no selection)
    [self updateObservedNote:noteItem];
    
	if ([self noteInfoNeeded]) {
		// perform check at this designated method level so all callers can rely on it
		[self updateInfoForNotes:notes];
	}
    
//    @try {
//        
//        if (selectionCount == 0) {
//            // no selection makes up for an empty info
//            NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
//            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
//            NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"no note selected", @"No Note Selected Message"), selectionCount];
//            NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
//                                                                           attributes:attributes];
//            self.noteInfo = @{@"headInfo": headInfo};
//            
//        } else if (selectionCount > 1) {
//            // more than 1 note selected, generic info needed
//            NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
//            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
//            NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"%d notes selected", @"multiple notes selected"), selectionCount];
//            NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
//                                                                           attributes:attributes];
//            
//            self.noteInfo = @{@"noteIcon": [NSImage imageNamed:@"MultiNotes"],
//                              @"headInfo" : headInfo};
//            
//        } else {
//            // 1 note selected, full info needed
//            
//            // init a label string and a size to use for calculate tab indent
//            NSString *label = nil;
//            NSSize labelSize;
//            CGFloat labelOffset = 0.0;
//            
//            NSFont *infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
//            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
//            
//            // create the attributed string for description
//            // set up a date formatter
//            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//            [dateFormatter setDateStyle:NSDateFormatterFullStyle];
//            [dateFormatter setTimeStyle:NSDateFormatterNoStyle];
//            [dateFormatter setDoesRelativeDateFormatting:YES];
//            
//            // create the info
//            label = NSLocalizedString(@"Created:", @"Created Label");
//            labelSize = [label sizeWithAttributes:attributes]; // calculate the width of the label
//            labelOffset = labelSize.width; // store it into labelOffset, it will then be used as right tab stop
//            NSMutableString *infoString = [NSMutableString stringWithFormat:@"\t%@", label];
//            [infoString appendFormat:@"\t%@\n", [dateFormatter stringFromDate:noteItem.noteCreated]];
//            
//            label = NSLocalizedString(@"Modified:", @"Modified Label");
//            labelSize = [label sizeWithAttributes:attributes];
//            labelOffset = fmax(labelOffset, labelSize.width); // make sure we use the maximum label width for labelOffset
//            [infoString appendFormat:@"\t%@", label];
//            [infoString appendFormat:@"\t%@", [dateFormatter stringFromDate:noteItem.noteModified]];
//            
//            // init an empty statistics string
//            NSMutableString *statisticsString = [NSMutableString string];
//            
//            // init insert indexes
//            NSUInteger statisticsInsertIndex = 0;
//            NSUInteger averagesInsertIndex = 0;
//            
//#ifdef REG_REQUIRED
//            if (self.isCool) {
//#endif
//                
//                // get the text storage
//                NSTextStorage *noteTextStorage = [noteDataProvider.noteTextView textStorage];
//                
//                statisticsInsertIndex = statisticsString.length;
//                
//                // count characters
//                label = NSLocalizedString(@"Characters:", @"Characters Label");
//                labelSize = [label sizeWithAttributes:attributes];
//                labelOffset = fmax(labelOffset, labelSize.width);
//                [statisticsString appendFormat:@"\t%@", label];
//                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)noteTextStorage.length];
//                
//                // count words
//                label = NSLocalizedString(@"Words:", @"Words Label");
//                labelSize = [label sizeWithAttributes:attributes];
//                labelOffset = fmax(labelOffset, labelSize.width);
//                [statisticsString appendFormat:@"\t%@", label];
//                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)noteTextStorage.words.count];
//                
//                // count paragraphs
//                NSArray *paragraphs = noteTextStorage.paragraphs;
//                label = NSLocalizedString(@"Paragraphs:", @"Paragraphs Label");
//                labelSize = [label sizeWithAttributes:attributes];
//                labelOffset = fmax(labelOffset, labelSize.width);
//                [statisticsString appendFormat:@"\t%@", label];
//                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)paragraphs.count];
//                
//                // average paragraphs
//                averagesInsertIndex = statisticsString.length;
//                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
//                formatter.numberStyle = NSNumberFormatterDecimalStyle;
//                formatter.minimumFractionDigits = 0;
//                formatter.maximumFractionDigits = 2;
//                // characters
//                double average = [[paragraphs valueForKeyPath:@"@avg.length"] doubleValue];
//                label = NSLocalizedString(@"Characters:", @"Characters Label");
//                labelSize = [label sizeWithAttributes:attributes];
//                labelOffset = fmax(labelOffset, labelSize.width);
//                [statisticsString appendFormat:@"\t%@", label];
//                [statisticsString appendFormat:@"\t%@\n", [formatter stringFromNumber:@(average)]];
//                
//                // words
//                average = [[paragraphs valueForKeyPath:@"@avg.words.@count"] doubleValue];
//                label = NSLocalizedString(@"Words:", @"Words Label");
//                labelSize = [label sizeWithAttributes:attributes];
//                labelOffset = fmax(labelOffset, labelSize.width);
//                [statisticsString appendFormat:@"\t%@", label];
//                [statisticsString appendFormat:@"\t%@\n", [formatter stringFromNumber:@(average)]];
//                
//#ifdef REG_REQUIRED
//            }
//#endif
//            
//            CGFloat firstTabLocation = labelOffset; // will be used for a right tab stop
//            CGFloat secondTabLocation = firstTabLocation + [@" " sizeWithAttributes:attributes].width; // will be used for a left tab stop
//            
//            // init a paragraph object
//            NSMutableParagraphStyle *infoParagraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
//            // insert appropriate tab stops
//            NSArray *tabStops = @[[[NSTextTab alloc] initWithType:NSRightTabStopType
//                                                         location:firstTabLocation],
//                                  [[NSTextTab alloc] initWithType:NSLeftTabStopType
//                                                         location:secondTabLocation]];
//            [infoParagraphStyle setTabStops:tabStops];
//            // start at 0 left
//            [infoParagraphStyle setFirstLineHeadIndent:0.00];
//            // make sure wrapping lines indent correctly
//            [infoParagraphStyle setHeadIndent:secondTabLocation];
//            
//            // set attributes for the info text
//            attributes = @{NSFontAttributeName: infoFont,
//                           NSForegroundColorAttributeName : [NSColor whiteColor],
//                           NSParagraphStyleAttributeName : infoParagraphStyle};
//            
//            // create the attributed string for the info
//            NSMutableAttributedString *info = [[NSMutableAttributedString alloc] initWithString:infoString attributes:attributes];
//            
//            // create the attributed string for the statistics
//            NSMutableAttributedString *statistics = [[NSMutableAttributedString alloc] initWithString:statisticsString attributes:attributes];
//            
//#ifdef REG_REQUIRED
//            if (self.isCool) {
//#endif
//                
//                // init a paragraph object
//                NSMutableParagraphStyle *titleParagraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
//                titleParagraphStyle.alignment = NSTextAlignmentCenter;
//                
//                // set attributes for the info text
//                attributes = @{NSFontAttributeName: infoFont,
//                               NSForegroundColorAttributeName: [NSColor lightGrayColor],
//                               NSParagraphStyleAttributeName: titleParagraphStyle,
//                               NSBaselineOffsetAttributeName: @(5)};
//                
//                // create the attributed string for the info
//                NSMutableAttributedString *statisticsTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\n",
//                                                                                                                NSLocalizedString(@"Statistics", @"Statistics")]
//                                                                                                    attributes:attributes];
//                
//                // insert a title for statistics
//                [statistics insertAttributedString:statisticsTitle atIndex:statisticsInsertIndex];
//                
//                // create the attributed string for the info
//                NSMutableAttributedString *infoTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n",
//                                                                                                          NSLocalizedString(@"Averages per Paragraph", @"Averages per Paragraph")]
//                                                                                              attributes:attributes];
//                
//                // insert a title for averages
//                [statistics insertAttributedString:infoTitle atIndex:averagesInsertIndex + statisticsTitle.length];
//                
//#ifdef REG_REQUIRED
//            } else {
//                
//                // display dates info instead of statistics
//                statistics = info;
//                
//            }
//#endif
//            
//            // now create the info header
//            
//            // set up the font
//            infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
//            attributes = @{NSFontAttributeName: infoFont};
//            
//            // set up the note title
//            NSString *noteName = noteItem.noteTitle;
//            if (!noteName) {
//                // if name not yet assigned use a placeholder
//                noteName = NSLocalizedString(@"<New note>", @"New Note Placeholder");
//            }
//            
//            // create the attributed string for info header
//            NSMutableAttributedString *headInfo = [[NSMutableAttributedString alloc] initWithString:noteName
//                                                                                         attributes:attributes];
//            
//            // get the linked Categories as a string
//            NSString *categoriesString = [noteItem categoryNamesSeparatedBy:@"; "];
//            if (categoriesString) {
//                // got some linked categories, set a smaller font with a grey color
//                infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
//                attributes = @{NSFontAttributeName: infoFont,
//                               NSForegroundColorAttributeName: [NSColor lightGrayColor]};
//                // add this info to the header
//                [headInfo appendAttributedString:[[NSAttributedString alloc]
//                                                  initWithString:[NSString stringWithFormat:@"\n%@", categoriesString]
//                                                  attributes:attributes]];
//            }
//            
//            dispatch_async(dispatch_get_main_queue(), ^{
//                // set up the note info dictionary, will be used by bindings in the Info pane
//                self.noteInfo = @{@"noteIcon": [NSImage imageNamed:@"Note"],
//                                  @"headInfo": headInfo,
//                                  @"statistics": statistics,
//                                  @"info": info};
//            });
//            
//        }
//
//    } @catch (NSException *exception) {
//        
//        return;
//        
//    }
    
}

- (void)updateInfoForNotes:(NSArray *)notes
{
    
    NSUInteger selectionCount = notes.count;
    
    @try {
        
        if (selectionCount == 0) {
            // no selection makes up for an empty info
            NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
            NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"no note selected", @"No Note Selected Message"), selectionCount];
            NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
                                                                           attributes:attributes];
            self.noteInfo = @{@"headInfo": headInfo};
            
        } else if (selectionCount > 1) {
            // more than 1 note selected, generic info needed
            NSFont *infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
            NSString *noteName = [NSString stringWithFormat:NSLocalizedString(@"%lu notes selected", @"multiple notes selected"), (unsigned long)selectionCount];
            NSAttributedString *headInfo = [[NSAttributedString alloc] initWithString:noteName
                                                                           attributes:attributes];
            
            self.noteInfo = @{@"noteIcon": [NSImage imageNamed:@"MultiNotes"],
                              @"headInfo" : headInfo};
            
        } else {
            // 1 note selected, full info needed
            NPNote *noteItem = notes.firstObject;
            
            // init a label string and a size to use for calculate tab indent
            NSString *label = nil;
            NSSize labelSize;
            CGFloat labelOffset = 0.0;
            
            NSFont *infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
            NSDictionary *attributes = [NSDictionary dictionaryWithObject:infoFont forKey:NSFontAttributeName];
            
            // create the attributed string for description
            // set up a date formatter
            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
            [dateFormatter setDateStyle:NSDateFormatterFullStyle];
            [dateFormatter setTimeStyle:NSDateFormatterNoStyle];
            [dateFormatter setDoesRelativeDateFormatting:YES];
            
            // create the info
            label = NSLocalizedString(@"Created:", @"Created Label");
            labelSize = [label sizeWithAttributes:attributes]; // calculate the width of the label
            labelOffset = labelSize.width; // store it into labelOffset, it will then be used as right tab stop
            NSMutableString *infoString = [NSMutableString stringWithFormat:@"\t%@", label];
            [infoString appendFormat:@"\t%@\n", [dateFormatter stringFromDate:noteItem.noteCreated]];
            
            label = NSLocalizedString(@"Modified:", @"Modified Label");
            labelSize = [label sizeWithAttributes:attributes];
            labelOffset = fmax(labelOffset, labelSize.width); // make sure we use the maximum label width for labelOffset
            [infoString appendFormat:@"\t%@", label];
            [infoString appendFormat:@"\t%@", [dateFormatter stringFromDate:noteItem.noteModified]];
            
            // init an empty statistics string
            NSMutableString *statisticsString = [NSMutableString string];
            
            // init insert indexes
            NSUInteger statisticsInsertIndex = 0;
            NSUInteger averagesInsertIndex = 0;
            
#ifdef REG_REQUIRED
            if (self.isCool) {
#endif
                
                // get the text storage
                NSTextStorage *noteTextStorage = noteItem.textStorage;
                
                statisticsInsertIndex = statisticsString.length;
                
                // count characters
                label = NSLocalizedString(@"Characters:", @"Characters Label");
                labelSize = [label sizeWithAttributes:attributes];
                labelOffset = fmax(labelOffset, labelSize.width);
                [statisticsString appendFormat:@"\t%@", label];
                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)noteTextStorage.length];
                
                // count words
                label = NSLocalizedString(@"Words:", @"Words Label");
                labelSize = [label sizeWithAttributes:attributes];
                labelOffset = fmax(labelOffset, labelSize.width);
                [statisticsString appendFormat:@"\t%@", label];
                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)noteTextStorage.words.count];
                
                // count paragraphs
                NSArray *paragraphs = noteTextStorage.paragraphs;
                label = NSLocalizedString(@"Paragraphs:", @"Paragraphs Label");
                labelSize = [label sizeWithAttributes:attributes];
                labelOffset = fmax(labelOffset, labelSize.width);
                [statisticsString appendFormat:@"\t%@", label];
                [statisticsString appendFormat:@"\t%ld\n", (unsigned long)paragraphs.count];
                
                // average paragraphs
                averagesInsertIndex = statisticsString.length;
                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
                formatter.numberStyle = NSNumberFormatterDecimalStyle;
                formatter.minimumFractionDigits = 0;
                formatter.maximumFractionDigits = 2;
                // characters
                double average = [[paragraphs valueForKeyPath:@"@avg.length"] doubleValue];
                label = NSLocalizedString(@"Characters:", @"Characters Label");
                labelSize = [label sizeWithAttributes:attributes];
                labelOffset = fmax(labelOffset, labelSize.width);
                [statisticsString appendFormat:@"\t%@", label];
                [statisticsString appendFormat:@"\t%@\n", [formatter stringFromNumber:@(average)]];
                
                // words
                average = [[paragraphs valueForKeyPath:@"@avg.words.@count"] doubleValue];
                label = NSLocalizedString(@"Words:", @"Words Label");
                labelSize = [label sizeWithAttributes:attributes];
                labelOffset = fmax(labelOffset, labelSize.width);
                [statisticsString appendFormat:@"\t%@", label];
                [statisticsString appendFormat:@"\t%@\n", [formatter stringFromNumber:@(average)]];
                
#ifdef REG_REQUIRED
            }
#endif
            
            CGFloat firstTabLocation = labelOffset; // will be used for a right tab stop
            CGFloat secondTabLocation = firstTabLocation + [@" " sizeWithAttributes:attributes].width; // will be used for a left tab stop
            
            // init a paragraph object
            NSMutableParagraphStyle *infoParagraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
            // insert appropriate tab stops
            NSArray *tabStops = @[[[NSTextTab alloc] initWithType:NSRightTabStopType
                                                         location:firstTabLocation],
                                  [[NSTextTab alloc] initWithType:NSLeftTabStopType
                                                         location:secondTabLocation]];
            [infoParagraphStyle setTabStops:tabStops];
            // start at 0 left
            [infoParagraphStyle setFirstLineHeadIndent:0.00];
            // make sure wrapping lines indent correctly
            [infoParagraphStyle setHeadIndent:secondTabLocation];
            
            // set attributes for the info text
            attributes = @{NSFontAttributeName: infoFont,
                           NSForegroundColorAttributeName : [NSColor whiteColor],
                           NSParagraphStyleAttributeName : infoParagraphStyle};
            
            // create the attributed string for the info
            NSMutableAttributedString *info = [[NSMutableAttributedString alloc] initWithString:infoString attributes:attributes];
            
            // create the attributed string for the statistics
            NSMutableAttributedString *statistics = [[NSMutableAttributedString alloc] initWithString:statisticsString attributes:attributes];
            
#ifdef REG_REQUIRED
            if (self.isCool) {
#endif
                
                // init a paragraph object
                NSMutableParagraphStyle *titleParagraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
                titleParagraphStyle.alignment = NSTextAlignmentCenter;
                
                // set attributes for the info text
                attributes = @{NSFontAttributeName: infoFont,
                               NSForegroundColorAttributeName: [NSColor lightGrayColor],
                               NSParagraphStyleAttributeName: titleParagraphStyle,
                               NSBaselineOffsetAttributeName: @(5)};
                
                // create the attributed string for the info
                NSMutableAttributedString *statisticsTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\n",
                                                                                                                NSLocalizedString(@"Statistics", @"Statistics")]
                                                                                                    attributes:attributes];
                
                // insert a title for statistics
                [statistics insertAttributedString:statisticsTitle atIndex:statisticsInsertIndex];
                
                // create the attributed string for the info
                NSMutableAttributedString *infoTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n",
                                                                                                          NSLocalizedString(@"Averages per Paragraph", @"Averages per Paragraph")]
                                                                                              attributes:attributes];
                
                // insert a title for averages
                [statistics insertAttributedString:infoTitle atIndex:averagesInsertIndex + statisticsTitle.length];
                
#ifdef REG_REQUIRED
            } else {
                
                // display dates info instead of statistics
                statistics = info;
                
            }
#endif
            
            // now create the info header
            
            // set up the font
            infoFont = [NSFont boldSystemFontOfSize:[NSFont systemFontSize]];
            attributes = @{NSFontAttributeName: infoFont};
            
            // set up the note title
            NSString *noteName = noteItem.noteTitle;
            if (!noteName) {
                // if name not yet assigned use a placeholder
                noteName = NSLocalizedString(@"<New note>", @"New Note Placeholder");
            }
            
            // create the attributed string for info header
            NSMutableAttributedString *headInfo = [[NSMutableAttributedString alloc] initWithString:noteName
                                                                                         attributes:attributes];
            
            // get the linked Categories as a string
            NSString *categoriesString = [noteItem categoryNamesSeparatedBy:@"; "];
            if (categoriesString) {
                // got some linked categories, set a smaller font with a grey color
                infoFont = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
                attributes = @{NSFontAttributeName: infoFont,
                               NSForegroundColorAttributeName: [NSColor lightGrayColor]};
                // add this info to the header
                [headInfo appendAttributedString:[[NSAttributedString alloc]
                                                  initWithString:[NSString stringWithFormat:@"\n%@", categoriesString]
                                                  attributes:attributes]];
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                // set up the note info dictionary, will be used by bindings in the Info pane
                self.noteInfo = @{@"noteIcon": [NSImage imageNamed:@"Note"],
                                  @"headInfo": headInfo,
                                  @"statistics": statistics,
                                  @"info": info};
            });
            
        }
        
    } @catch (NSException *exception) {
        
        return;
        
    }

}

- (BOOL)isSearchScopeBarVisible
{
    
    return ![[self mainWindowController] isSearchScopeBarHidden];
    
}

//- (void)insertCoolToolbarItems
//{
//    
//    [[self mainWindowController] insertCoolToolbarItems];
//    
//}
//
//- (void)removeCoolToolbarItems
//{
//    
//    [[self mainWindowController] removeCoolToolbarItems];
//    
//}
//
//- (void)removeLockToolbarItem
//{
//    
//    [[self mainWindowController] removeLockToolbarItem];
//    
//}
//
//- (void)removeEditImageToolbarItem
//{
//    
//    [[self mainWindowController] removeEditImageToolbarItem];
//    
//}
//
//- (void)removeTagToolbarItem;
//{
//    
//    [[self mainWindowController] removeEditImageToolbarItem];
//    
//}

//- (void)setOpenInSeparateWindowMenuHidden:(BOOL)hidden
//{
//    
//    [[self mainWindowController] setOpenInSeparateWindowMenuHidden:hidden];
//    
//}

- (BOOL)isCool
{
    
#ifdef USE_PADDLE

    return true;

#else
    
    return self.documentController.isCool;
    
#endif
    
}


- (NSPredicate *)tagsPredicate
{
    
    return [NSPredicate predicateWithFormat:@"isPlainCategory = TRUE"];
    
}

// private

- (BOOL)noteInfoNeeded
{

    return [[[NPInfoPanelController sharedInfoPanelController] window] isVisible];
    
}

- (void)postNotification:(NSString *)notificationName
{
    
    NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
    
    [notificationCenter postNotificationName:notificationName object:self];
    
}

#pragma mark menu validation
- (BOOL)validateMenuItem:(NSMenuItem *)anItem
{

    if ([anItem action] == @selector(toggleLock:)) {
        // Toggle info menu needs title update
        [anItem setTitle:(self.requirePassword ?
                          NSLocalizedString(@"Remove Password", @"Remove Password Menu Title") :
                          NSLocalizedString(@"Require Password…", @"Require Password Menu Title"))];
    } else if ([anItem action] == @selector(toggleInfoPanel:)) {
        // Toggle info menu needs title update
        [anItem setTitle:(self.noteInfoNeeded ?
                          NSLocalizedString(@"Hide Info", @"Hide Info Menu Title") :
                          NSLocalizedString(@"Show Info", @"Show Info Menu Title"))];
    }
    
//    if ([anItem action] == @selector(increaseZoom:)) {
//        // get current zoom
//        CGFloat zoomFactor = self.zoomFactor;
//        // enable increase zoom menu if not max already
//        return zoomFactor < 4.0;
//    }
//    
//    if ([anItem action] == @selector(decreaseZoom:)) {
//        // get current zoom
//        CGFloat zoomFactor = self.zoomFactor;
//        // enable decrease zoom menu if not min already
//        return zoomFactor > 0.25;
//    }
//    
//    if ([anItem action] == @selector(resetZoom:)) {
//        // get current zoom
//        CGFloat zoomFactor = self.zoomFactor;
//        // enable reset zoom menu if not actual size already
//        return zoomFactor != 1.0;
//    }
   
	return [super validateMenuItem:anItem];
	
}

#pragma mark - Password Controller delegate

- (void)passwordSet:(NSString *)password
{
    
    // if no password is passed then it's not required
    BOOL requirePassword = (password ? YES : NO);
    
    [self setRequirePassword:requirePassword
                withPassword:password];
    
    // let go the password controller
    self.passwordController = nil;
    
}

#pragma mark - Actions

- (IBAction)toggleInfoPanel:(id)sender
{
	
    // get the shared info panel instance and toggle its visible state
    [[NPInfoPanelController sharedInfoPanelController] toggleInfoPanel];
    if ([self noteInfoNeeded]) {
        [self updateNoteInfo];
    }
	
}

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
    // allow multiple file selection
	[openPanel setAllowsMultipleSelection:YES];
	[openPanel setCanChooseFiles:YES];
    // allow the selection of folders, all contained text files will be imported
	[openPanel setCanChooseDirectories:YES];
    // we're importing, no folder creation required
	[openPanel setCanCreateDirectories:NO];
	[openPanel setPrompt:NSLocalizedString(@"Import", "Import button")];
	[openPanel setMessage:NSLocalizedString(@"Select files and folders to import.", @"Import Prompt")];
	
    [openPanel beginSheetModalForWindow:[self mainWindow]
                      completionHandler:^(NSInteger result) {
                          
                          if (result == NSModalResponseOK) {
                              
                              // user selected something to import
                              [self importNotesAtURLs:[openPanel URLs]
                                       intoCategories:[[self mainWindowController] selectedPlainCategories]
                                    completionHandler:NULL];
                              
                          }
                          
                      }
     ];
    
}

- (IBAction)selectTag:(id)sender
{
    
    // assume the sender represents a Category object
    NPCategory *category = [sender representedObject];
    
    if (category) {

        [[self mainWindowController] selectCategories:@[category] scrollingToSelection:YES];

    }     
    
}

- (IBAction)editTag:(id)sender
{
    
//    NPCategory *category = [sender representedObject];
    
    [[self mainWindowController] renameCategory:sender];
    
}

//- (IBAction)decreaseZoom:(id)sender
//{
//    if (self.zoomFactor > 0.25) {
//        [self zoomToFactor:fmax([self normalizedFactor:self.zoomFactor quantum:0.25] - 0.25, 0.25)];
//    }
//}
//
//- (IBAction)increaseZoom:(id)sender
//{
//    if (self.zoomFactor < 4.0) {
//        [self zoomToFactor:fmin([self normalizedFactor:self.zoomFactor quantum:0.25] + 0.25, 4.0)];
//    }
//}
//
//- (IBAction)resetZoom:(id)sender
//{
//    [self zoomToFactor:1.0];
//}

- (IBAction)saveDocument:(id)sender
{
    
    // make sure to trigger the end editing mechanism
    [[self mainWindowController] endEditing];
    [super saveDocument:sender];
    
}



@end
