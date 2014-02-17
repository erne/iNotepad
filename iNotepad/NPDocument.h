//
//  NPDocument.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWrappedPersistentDocument.h"
#import "NPNoteDataProvider.h"
#import "NPPasswordController.h"

@class NPNote;
@class NPMainWindowController;

extern NSString * const NPDocumentActivateNotification;
extern NSString * const NPDocumentDeactivateNotification;

@interface NPDocument : NPWrappedPersistentDocument <NPPasswordControllerDelegate>

// Document handling
@property (strong, nonatomic) NSManagedObjectContext *prefsContext;

// Security handling
@property (readwrite) BOOL requirePassword;

@property (readwrite) BOOL checkMenu;

// export handling
@property (strong, nonatomic) NSString *formatForExport;
@property NSStringEncoding encodingForExport;

- (void)exportNotes:(NSArray *)notesToExport;
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;
- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

// import handling
- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler;
- (void)importCategoriesAtURLs:(NSArray *)URLs
             completionHandler:(void (^)(NSArray *))completionHandler;

// Data handling
- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray;
- (void)cleanNotesDatabase;
- (void)deleteNotes:(NSArray *)notesToDelete;
- (void)addNotes:(NSArray *)notesToAdd
  intoCategories:(NSArray *)categories
completionHandler:(void (^)(NSArray *addedNotes))completionHandler;

// Notes handling
//- (BOOL)isNoteClicked;
//- (BOOL)hasAvailableNotes;
//- (BOOL)isNoteSelected;
- (NPNote *)selectedNote;
@property (readwrite, nonatomic) NPNote *observedNote;
- (void)showNoteInMainWindowList:(NPNote *)note;

// KVO access to info
@property (readonly) NSDictionary *noteInfo;
@property (readonly) NPMainWindowController *mainWindowController;

// Text style properties
- (NSDictionary *)defaultStringAttributes;
//@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

// Windows handling
- (NSWindow *)mainWindow;
- (NSWindow *)keyWindow;
- (void)openNoteWindowsForNotes:(NSArray *)notes;
- (void)closeAllNoteWindows;
- (void)noteDataProviderDidBecomeMain:(id <NPNoteDataProvider>)provider;
- (void)noteDataProviderDidResignMain:(id <NPNoteDataProvider>)provider;

- (id<NPNoteDataProvider>)noteDataProviderMatchingProvider:(id<NPNoteDataProvider>)callerProvider;

// Interface handling
- (void)updateNoteInfo;
- (void)updateNoteInfoForNotes:(NSArray *)notes
                  withProvider:(id <NPNoteDataProvider>)noteDataProvider;
- (BOOL)isSearchScopeBarVisible;

// Text handling
//- (NSTextStorage *)noteTextStorageForProvider:(id<NPNoteDataProvider>)provider;

- (IBAction)toggleLock:(id)sender;
- (IBAction)importNotes:(id)sender;

@end
