//
//  NPDocument.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWrappedPersistentDocument.h"
#import "NPNoteDataProvider.h"
#import "NPPasswordController.h"

@class NPNote;
@class NPMainWindowController;

/*!
 A public constant name for the document activate notification.
 */
extern NSString * const NPDocumentActivateNotification;

/*!
 A public constant name for the document deactivate notification.
 */
extern NSString * const NPDocumentDeactivateNotification;

/*!
 NPWrappedPersistentDocument subclass managing an iNotepad document.
 */
@interface NPDocument : NPWrappedPersistentDocument <NPPasswordControllerDelegate>

// Registration
@property (readonly) BOOL isCool;

// Document handling
/*!
 A separate managed object context to handle the document specific preferences and state persistence, it has no undo manager.
 */
@property (strong, nonatomic) NSManagedObjectContext *prefsContext;

/*!
 BOOL flag observed by providers to update interface when an undo is being performed on the core data store.
*/
//@property BOOL undoingNoteChanges;

// Security handling
/*!
 Bool controlling if a password is required to access the document.
 */
@property (readwrite) BOOL requirePassword;

//@property (readwrite) BOOL checkMenu; don't remember what it's for, just remove it

// export handling
/*!
 A string holding the preferred format for export.
 */
@property (strong, nonatomic) NSString *formatForExport;

/*!
 The preferred encoding for export.
 */
@property NSStringEncoding encodingForExport;

//@property (readwrite) CGFloat zoomFactor;

/*!
 Method to check and, if needed, add default categories for new documents
 */
- (void)addDefaultCategories;

/*!
 Method to check and if we reached the note adding limit for unregistered apps
*/
- (BOOL)checkAddNoteRegistrationLimit:(NSInteger)notesToAdd showWarning:(BOOL)showWarning;

/*!
 Method to check and if we reached the category adding limit for unregistered apps
 */
- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning;

/*!
 Public method to export an array of Note objects into separate files on disk. It will display a Save panel allowing the user to choose the format, encoding and location on disk of the exported the files.
 */
- (void)exportNotes:(NSArray *)notesToExport;

/*!
 Public method to export an array of Note objects into separate files into the passed location on disk.
 
 @param notesToExport
 An array containing the Note objects to be exported.

 @param noteURL
 The URL where the exported files must be written, it must be a folder URL.

 @param exportedFilesNames
 An empty array to be filled with the names of the exported files.
 
 */
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

/*!
 Public method used to export notes in a thread, called by the progress panel.
 
 @param exportDictionary
 A dictionary with 2 keys: "notesToExport" which holds the array containing the Note objects to be exported and "noteURL" which holds the URL where the exported files must be written, it must be a folder URL.
 
 */
- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

// import handling
/*!
 Public method to import files located at the passed URLs into separate notes assigned to the passed categories.
 
 @param URLs
 An array containing the URLs where the files to be imported are located.
 
 @param categories
 The Category objects to be related with the imported notes.
 
 @param completionHandler
 A block to be executed once the import has been completed.
 
 */
- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// Data handling

/*!
 Public method that will return an array of valid managed objects retrieved in the document's managed object context by their URI representation.
*/ 
- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray;

/*!
 Public method to clean up the database removing its empty notes, currently not used.
 */
- (void)cleanNotesDatabase;

/*!
 Public method to delete the passed notes from the core data store.
 */
- (void)deleteNotes:(NSArray *)notesToDelete;

/*!
 Public method to add the passed notes to the core data store and relate them to the passed category objects.
 
 @param notesToAdd
 The Note objects to be added to the store.

 @param categories
 The Category objects to be related with the imported notes.
 
 @param completionHandler
 A block to be executed once the adding has been completed.

 */
- (void)addNotes:(NSArray *)notesToAdd
  intoCategories:(NSArray *)categories
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;

// Notes handling
/*!
 Returns the Note object currently selected, this implementation will query the Main window controller.
 */
- (NPNote *)selectedNote;

/*!
 Public method to select the passed array of Note objects in the Main window notes list, this implementation defers the action to the Main window controller.
 */
- (void)showNotesInMainWindowList:(NSArray *)notes;

// KVO access to info
/*!
 A properly formatted dictionary holding info about the Note objects selection, it contains 3 key/data pairs: "noteIcon" refers to an NSImage, "headInfo" and "info" both referring to NSAttributedString objects. It will be used by bindings in the Info panel.
 */
@property (readonly) NSDictionary *noteInfo;

// Text style properties
/*!
 Returns the default string attributes to be used in notes, it is an application wide setting and this implementation will retrieve it from the document controller.
 */
- (NSDictionary *)defaultStringAttributes;

// Categories handling
/*!
 Returns the categories controller for this document.
 */
- (id)categoriesController;

/*!
 Returns the Category object currently selected, this implementation will query the Main window controller.
 */
- (NSArray *)selectedCategories;

// Windows handling
/*!
 Returns the Main window for this document, that is the one controlled by the Main window controller.
 */
- (NSWindow *)mainWindow;

/*!
 Returns the key window for this document, that is the one responding to keyboard.
 */
- (NSWindow *)keyWindow;

/*!
 Opens a separate Note window for each of Note object in the passed array.
 */
- (void)openNoteWindowsForNotes:(NSArray *)notes;

- (BOOL)hasWindowForNote:(NPNote *)note;

/*!
 Closes all separate Note window currently opened for the document.
 */
- (void)closeAllNoteWindows;

// interface handling

/*!
 Returns a delegate for the History menu of this document.
 */
- (id)delegateForHistoryMenu;

///*!
// Returns a delegate for the History menu of this document.
// */
//- (id)delegateForShareMenu;

/*!
 Returns the History menu of the application's main menu.
 */
- (NSMenu *)historyMenu;

/*!
 Event signaling that a Note data provider has got the user's attention.
 */
- (void)noteDataProviderDidBecomeMain:(id <NPNoteDataProvider>)provider;

/*!
 Event signaling that a Note data provider has lost the user's attention.
 */
- (void)noteDataProviderDidResignMain:(id <NPNoteDataProvider>)provider;

/*!
 Returns a Data provider whose noteItem object is equal to the one managed by the one passed with the aProvider parameter.
 
 @param aProvider
 The Data provider whose noteItem object must be compared to that in other providers.
 
 @result
 The Data provider whose noteItem object is equal to the one managed by aProvider or nil if none is found.
 */
- (id<NPNoteDataProvider>)noteDataProviderMatchingProvider:(id<NPNoteDataProvider>)aProvider;

/*!
 Will update the note info for the current selection in the frontmost window.
 */
- (void)updateNoteInfo;

/*!
 Will update the info for the notes selected in the passed data provider.
 
 @param noteDataProvider
 The data provider for which the info update is requested
 */
- (void)updateSelectionForProvider:(id <NPNoteDataProvider>)noteDataProvider;

/*!
 Returns YES if the search scope bar is visible, this implementation will get the info from the Main window controller. Useful for menu bindings.
 */
- (BOOL)isSearchScopeBarVisible;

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
// Removes the image edit item from the toolbar interface.
// */
//- (void)removeEditImageToolbarItem;
//
///*!
// Removes the tag item from the toolbar interface.
// */
//- (void)removeTagToolbarItem;

/*!
 Returns YES if the app had been registered, useful for handling the toolbar interface.
 */
//- (BOOL)isCool;

/*!
 The predicate used to filter the notes categories to be shown as tags which should be not fetched categories. Useful for bindings.
 */
- (NSPredicate *)tagsPredicate;

/*!
 Zoom to the passed factor.
 */
//- (void)zoomToFactor:(CGFloat)factor;

// actions

/*!
 Shows or hides the Note Info panel.
 */
- (IBAction)toggleInfoPanel:(id)sender;

/*!
 Enable or disable a password for opening this document.
 */
- (IBAction)toggleLock:(id)sender;

/*!
 Shows an open file panel to choose text files to be imported as notes.
 */
- (IBAction)importNotes:(id)sender;

/*!
 Selects in the Category list the category represented by a tag which is the represented object of the sender.
 */
- (IBAction)selectTag:(id)sender;

/*!
 Edit in the Category list the category represented by a tag which is the represented object of the sender.
 */
- (IBAction)editTag:(id)sender;
//
///*!
// Decrease the zoom factor by 0.25.
// */
//- (IBAction)decreaseZoom:(id)sender;
//
///*!
// Increase the zoom factor by 0.25.
// */
//- (IBAction)increaseZoom:(id)sender;
//
///*!
// Reset the zoom factor to 1.0.
// */
//- (IBAction)resetZoom:(id)sender;

@end
