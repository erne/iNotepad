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

@class Note;

@interface NPDocument : NPWrappedPersistentDocument

// export handling
@property (strong, nonatomic) NSString *formatForExport;
@property NSStringEncoding encodingForExport;

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;
- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary;

// import handling
- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
        completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// Data handling
- (NSArray *)managedObjectsFromIDURIArray:(NSArray *)IDArray;
- (void)cleanNotesDatabase;
- (void)deleteNotes:(NSArray *)notesToDelete;

// Notes handling
- (Note *)selectedNote;
- (void)showNoteInMainWindow:(Note *)note;

// Windows handling
- (NSWindow *)mainWindow;
- (NSWindow *)keyWindow;
- (void)openNoteWindowsForNotes:(NSArray *)notes;
- (void)closeAllNoteWindows;

- (id<NPNoteDataProvider>)noteDataProviderMatchingProvider:(id<NPNoteDataProvider>)callerProvider;

// Text handling
//- (NSTextStorage *)noteTextStorageForProvider:(id<NPNoteDataProvider>)provider;

@end
