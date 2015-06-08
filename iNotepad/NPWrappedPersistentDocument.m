//
//  NPWrappedPersistentDocument.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWrappedPersistentDocument.h"
#import "NSPersistentDocument+WrapperSUpport.h"

@interface NPWrappedPersistentDocument ()

- (NSURL *)storeURLFromDocumentURL:(NSURL *)fileURL;
- (NSURL *)documentURLFromStoreURL:(NSURL *)fileURL;
- (void)setBundleBitForDirectoryAtURL:(NSURL *)url;
- (NSFileWrapper *)createContentFolderAtURL:(NSURL *)inAbsoluteURL
                          ofType:(NSString *)inTypeName
                           error:(NSError **)outError;

//@property (strong, nonatomic) NSPersistentStore *persistentStore;

@end

/*
 This is the name of the Core Data store file contained within the document package.
 You can change this whatever you want -- the user will not see this file.
 */
static NSString *storeContentName = @"StoreContent";
static NSString *persistentStoreName = @"persistentStore";

@implementation NPWrappedPersistentDocument

//- (id)initWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError *__autoreleasing *)outError
//{
//    
//    NSURL *storeURL = [self storeURLFromDocumentURL:url]; //[self storeURLFromPath:url.path];
//    self = [super initWithContentsOfURL:storeURL ofType:typeName error:outError];
//    
//    return self;
//    
//}

#pragma mark - URL management

/*
 Sets the on-disk location.  NSPersistentDocument's implementation is bypassed using the FileWrapperSupport category.  The persistent store coordinator is directed to use an internal URL rather than NSPersistentDocument's default (the main file URL).
 */
- (void)setFileURL:(NSURL *)fileURL {
	
    NSURL *originalFileURL = [self storeURLFromPath:[[self fileURL] path]];
    if (originalFileURL != nil) {
        NSPersistentStoreCoordinator *psc = [[self managedObjectContext] persistentStoreCoordinator];
        id store = [psc persistentStoreForURL:originalFileURL];
        if (store != nil) {
            // Switch the coordinator to an internal URL.
            [psc setURL:[self storeURLFromPath:[fileURL path]] forPersistentStore:store];
        }
    }
    [self simpleSetFileURL:fileURL];
}


/*
 Returns the URL for the wrapped Core Data store file. This appends the StoreFileName to the document's path.
 */
- (NSURL *)storeURLFromPath:(NSString *)filePath {
    filePath = [[filePath stringByAppendingPathComponent:storeContentName] stringByAppendingPathComponent:persistentStoreName];
    if (filePath != nil) {
        return [NSURL fileURLWithPath:filePath];
    }
    return nil;
}

- (NSURL *)storeURLFromDocumentURL:(NSURL *)fileURL
{
    
    fileURL = [fileURL URLByAppendingPathComponent:storeContentName];
    fileURL = [fileURL URLByAppendingPathComponent:persistentStoreName];
    return fileURL;
    
}

- (NSURL *)documentURLFromStoreURL:(NSURL *)fileURL
{
    
    fileURL = [fileURL URLByDeletingLastPathComponent];
    fileURL = [fileURL URLByDeletingLastPathComponent];
    return fileURL;
    
}

#pragma mark - Reading (Opening)

/*
 This is a utility method called by readFromURL:ofType:error: (when the document is opened).
 All non-Core Data content is read from disk here.
 */
- (BOOL)readFromFileWrapper:(NSFileWrapper *)fileWrapper atPath:(NSString *)path error:(NSError **)error {
    
	/*
	 In general, you should perform error checking throughout and if there is a problem return in &error a new NSError object that describes the issue.
	 */
    
	// Create a file wrapper for each object saved to a separate file.
//    NSFileWrapper *imageFile = [[fileWrapper fileWrappers] objectForKey:ImageFileNameKey];
//	
//    if (imageFile) {
//		// Restore the picture from the file wrapper's data.
//		// Disable undo registration so that this is not registered with the undo manager -- see the implementation of setPicture:.
//		[[self undoManager] disableUndoRegistration];
//		[self setPicture:[imageFile regularFileContents]];
//		[[self undoManager] enableUndoRegistration];
//    }
	
    return YES;
}

/*
Overridden NSDocument/NSPersistentDocument method to open existing documents.
*/
- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)error {
	
    BOOL success = NO;
    // Create a file wrapper for the document package.
    NSFileWrapper *directoryFileWrapper = [[NSFileWrapper alloc] initWithURL:absoluteURL
                                                                     options:NSFileWrapperReadingImmediate
                                                                       error:error];
//    NSFileWrapper *directoryFileWrapper = [[NSFileWrapper alloc] initWithPath:[absoluteURL path]];
    // File wrapper for the Core Data container within the document package.
    NSFileWrapper *storeContent = [[directoryFileWrapper fileWrappers] objectForKey:storeContentName];
    // File wrapper for the Core Data store within the document package.
    NSFileWrapper *persistentStore = [[storeContent fileWrappers] objectForKey:persistentStoreName];
	
    if (persistentStore) {
        NSString *path = [[[absoluteURL path] stringByAppendingPathComponent:[storeContent filename]] stringByAppendingPathComponent:[persistentStore filename]];
        NSURL *storeURL = [NSURL fileURLWithPath:path];
        NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
        if (coordinator) {
            // a revert affair, remove old store and read it again
            NSPersistentStore *store = [coordinator persistentStoreForURL:storeURL];
            if (store) {
                [coordinator removePersistentStore:store error:error];
            }
        }
        // Set the document persistent store coordinator to use the internal Core Data store.
        success = [self configurePersistentStoreCoordinatorForURL:storeURL
                                                           ofType:typeName
                                               modelConfiguration:nil
                                                     storeOptions:@{NSMigratePersistentStoresAutomaticallyOption: @(YES),
                                                                    NSInferMappingModelAutomaticallyOption: @(YES)}
                                                            error:error];
    }
	
    // Don't read anything else if reading the main store failed.
    if (success == YES) {
        // Read the other contents of the document.
        success = [self readFromFileWrapper:directoryFileWrapper atPath:[absoluteURL path] error:error];
    }
	
    return success;
}

#pragma mark - Writing (Saving)

/*
 This is a utility method called from writeSafelyToURL:ofType:forSaveOperation:error: (when the document is saved).  This is where you prepare the non-Core Data content to be written to disk.  You create a new file wrapper for each piece of data that is to be saved to its own file (this sample has only the picture object).
 */
//- (BOOL)updateFileWrapper:(NSFileWrapper *)documentFileWrapper atPath:(NSString *)path error:(NSError **)error {
- (BOOL)updateFileWrapper:(NSFileWrapper *)documentFileWrapper atURL:(NSURL *)url error:(NSError **)error {

	/*
	 In general, you should perform error checking throughout and if there is a problem return in &error a new NSError object that describes the issue.
     */
	
//    // First, remove any previous existing wrappers for the custom content.
//    NSFileWrapper *imageFileWrapper = [[documentFileWrapper fileWrappers] objectForKey:ImageFileNameKey];
//    if (imageFileWrapper != nil) {
//        [documentFileWrapper removeFileWrapper:imageFileWrapper];
//    }
//	
//    // Create a new wrapper for each piece of data, set its name, and add it to the document file wrapper.
//    imageFileWrapper = [[NSFileWrapper alloc] initRegularFileWithContents:picture];
//    [imageFileWrapper setPreferredFilename:@"MyImage"];
//    NSURL *imageURL = [url URLByAppendingPathComponent:@"MyImage"];
//    [imageFileWrapper writeToURL:imageURL
//                         options:0
//             originalContentsURL:nil
//                           error:error];
//    [documentFileWrapper addFileWrapper:imageFileWrapper];
	
    return YES;
}

/*
 Overridden NSDocument/NSPersistentDocument method to save documents.
 */

//- (BOOL)writeToURL:(NSURL *)absoluteURL
//            ofType:(NSString *)typeName
//  forSaveOperation:(NSSaveOperationType)saveOperation
//originalContentsURL:(NSURL *)absoluteOriginalContentsURL
//             error:(NSError *__autoreleasing *)error
//{
//    
//    BOOL result = NO;
//    
//    if (!absoluteOriginalContentsURL) {
//        NSDictionary *attributes = [self fileAttributesToWriteToURL:absoluteURL
//                                                             ofType:typeName
//                                                   forSaveOperation:saveOperation
//                                                originalContentsURL:absoluteOriginalContentsURL
//                                                              error:error];
//        
//        if (!attributes) return NO;
//        
//        result = [[NSFileManager defaultManager] createDirectoryAtPath:[absoluteURL path]
//                                           withIntermediateDirectories:NO
//                                                            attributes:attributes
//                                                                 error:error];
//        
//        if (result)
//        {
//            // Create store content folder too
//            NSURL *storeContentURL = [absoluteURL URLByAppendingPathComponent:storeContentName];
//            
//            result = [[NSFileManager defaultManager] createDirectoryAtPath:[storeContentURL path]
//                                               withIntermediateDirectories:NO
//                                                                attributes:attributes
//                                                                     error:error];
//        }
//        
//        // Set the bundle bit for good measure, so that docs won't appear as folders on Macs without your app installed. Don't care if it fails
//        if (result) {
//            [self setBundleBitForDirectoryAtURL:absoluteURL];
//            absoluteURL = [self storeURLFromDocumentURL:absoluteURL];
//        } else {
//            return NO;
//        }
//    
//    }
//    
//    result = [super writeToURL:absoluteURL
//                        ofType:typeName
//              forSaveOperation:saveOperation
//           originalContentsURL:absoluteOriginalContentsURL
//                         error:error];
//    
//    return result;
//    
//}

- (void)setBundleBitForDirectoryAtURL:(NSURL *)url;
{
#if (defined MAC_OS_X_VERSION_10_8) && MAC_OS_X_VERSION_MIN_REQUIRED >= MAC_OS_X_VERSION_10_8   // have to check as NSURLIsPackageKey only became writable in 10.8
    NSError * __autoreleasing error;
    if (![url setResourceValue:@YES forKey:NSURLIsPackageKey error:&error])
    {
        NSLog(@"Error marking document as a package: %@", error);
    }
#else
    FSRef fileRef;
    if (CFURLGetFSRef((CFURLRef)url, &fileRef))
    {
        FSCatalogInfo fileInfo;
        OSErr error = FSGetCatalogInfo(&fileRef, kFSCatInfoFinderInfo, &fileInfo, NULL, NULL, NULL);
        
        if (!error)
        {
            FolderInfo *finderInfo = (FolderInfo *)fileInfo.finderInfo;
            finderInfo->finderFlags |= kHasBundle;
            
            error = FSSetCatalogInfo(&fileRef, kFSCatInfoFinderInfo, &fileInfo);
        }
        
        if (error) NSLog(@"OSError %i setting bundle bit for %@", error, [url path]);
    }
#endif
}

- (NSFileWrapper *)createContentFolderAtURL:(NSURL *)inAbsoluteURL
                          ofType:(NSString *)inTypeName
                           error:(NSError **)outError
{
    
    NSURL *originalURL = [self fileURL];  // this will be nil for new documents and even for duplicated ones
    NSString *filePath = [inAbsoluteURL path];
    
    // Create the content folder
    NSFileWrapper *contentWrapper = [[NSFileWrapper alloc] initDirectoryWithFileWrappers:nil];
    // Create the document bundle containing the content folder, same as UIManagedDocument in iOS
    NSFileWrapper *filewrapper = [[NSFileWrapper alloc] initDirectoryWithFileWrappers:@{storeContentName: contentWrapper}];
    
    // delete bundle if it exists (Filewrapper recommended method WriteToURL will not overwrite)
    if ([[NSFileManager defaultManager] fileExistsAtPath:inAbsoluteURL.path]) {
        if (![[NSFileManager defaultManager] removeItemAtURL:inAbsoluteURL error:outError]) {
            NSLog(@"unable to remove wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
            return NO;
        }
    }
    
    // Create bundle hierarchy on disk
    if (![filewrapper writeToURL:inAbsoluteURL
                         options:0
             originalContentsURL:nil
                           error:outError]) {
        NSLog(@"unable to write %@. error: %@", filePath, [*outError localizedDescription]);
        return NO;
    }
    
    // Now, the Core Data store...
    NSURL *storeURL = [self storeURLFromDocumentURL:inAbsoluteURL]; //[self storeURLFromPath:filePath];
    NSPersistentStoreCoordinator *coordinator = [[self managedObjectContext] persistentStoreCoordinator];
    id originalStore = nil;
    if (originalURL) {
        NSURL *originalStoreURL = [self storeURLFromPath:[originalURL path]];
        originalStore = [coordinator persistentStoreForURL:originalStoreURL];
    } else {
        // never saved yet, but still could be some autosave content on disk that coordinator reads from
        // so attempt to retrieve a store from context
        NSArray *persistentStores = [coordinator persistentStores];
        if (persistentStores.count > 0) {
            originalStore = persistentStores[0];
        }
    }
    
    if (originalStore != nil) {
        // This is a "Save As", so migrate the store to the new URL.
        if (![coordinator migratePersistentStore:originalStore
                                           toURL:storeURL
                                         options:nil
                                        withType:[self persistentStoreTypeForFileType:inTypeName]
                                           error:outError]) {
            return nil;
        }
    }
    else {
        // This is the first Save of a new document, so configure the store.
        if (![self configurePersistentStoreCoordinatorForURL:storeURL
                                                      ofType:inTypeName
                                          modelConfiguration:nil
                                                storeOptions:nil
                                                       error:nil]) {
            return nil;
        }
    }
    
    // create a filewrapper for the persistent store
    NSFileWrapper *persistentStoreWrapper = [[NSFileWrapper alloc] initWithURL:storeURL options:0 error:outError];
    if (!persistentStoreWrapper) {
        NSLog(@"unable to create wrapper for %@. error: %@", storeURL.path, [*outError localizedDescription]);
        return nil;
    }
    
    // add it to bundle wrapper hierarchy
    [contentWrapper addFileWrapper:persistentStoreWrapper];
    
    return filewrapper;
    
}

- (void)autosaveWithImplicitCancellability:(BOOL)autosavingIsImplicitlyCancellable completionHandler:(void (^)(NSError *))completionHandler
{
    
    [super autosaveWithImplicitCancellability:autosavingIsImplicitlyCancellable completionHandler:completionHandler];
    
}

- (BOOL)writeSafelyToURL:(NSURL *)inAbsoluteURL ofType:(NSString *)inTypeName forSaveOperation:(NSSaveOperationType)inSaveOperation error:(NSError **)outError {
	
    
    BOOL success = YES;
    NSFileWrapper *filewrapper = nil;
    NSURL *originalURL = [self fileURL];  // this will be nil for new documents and even for duplicated ones
//    NSString *filePath = [inAbsoluteURL path];
	
    // Depending on the type of save operation:
    if (inSaveOperation == NSSaveAsOperation ||
        inSaveOperation == NSAutosaveAsOperation) {
		
        // Nothing exists at the URL: set up the directory and migrate the Core Data store.
        // Create the content folder
        filewrapper = [self createContentFolderAtURL:inAbsoluteURL
                                          ofType:inTypeName
                                           error:outError];
        
        success = (filewrapper != nil);

//        NSFileWrapper *contentWrapper = [[NSFileWrapper alloc] initDirectoryWithFileWrappers:nil];
//        // Create the document bundle containing the content folder, same as UIManagedDocument in iOS
//       filewrapper = [[NSFileWrapper alloc] initDirectoryWithFileWrappers:@{storeContentName: contentWrapper}];
// 
//        // delete bundle if it exists (Filewrapper recommended method WriteToURL will not overwrite)
//        if ([[NSFileManager defaultManager] fileExistsAtPath:inAbsoluteURL.path]) {
//            success = [[NSFileManager defaultManager] removeItemAtURL:inAbsoluteURL error:outError];
//            if (!success) {
//                NSLog(@"unable to remove wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
//                return NO;
//            }
//        }
//        
//        // Create bundle hierarchy on disk
//        if (![filewrapper writeToURL:inAbsoluteURL
//                             options:0
//                 originalContentsURL:nil
//                               error:outError]) {
//            NSLog(@"unable to write %@. error: %@", filePath, [*outError localizedDescription]);
//            return NO;
//        }
//
//        // deprecated method (it did overwrite happily however)
////        [filewrapper writeToFile:filePath atomically:NO updateFilenames:NO];
//        
//        // Now, the Core Data store...
//        NSURL *storeURL = [self storeURLFromDocumentURL:inAbsoluteURL]; //[self storeURLFromPath:filePath];
//        NSPersistentStoreCoordinator *coordinator = [[self managedObjectContext] persistentStoreCoordinator];
//        id originalStore = nil;
//        if (originalURL) {
//            NSURL *originalStoreURL = [self storeURLFromPath:[originalURL path]];
//            originalStore = [coordinator persistentStoreForURL:originalStoreURL];
//        } else {
//            // never saved yet, but still could be some autosave content on disk that coordinator reads from
//            // so attempt to retrieve a store from context
//            NSArray *persistentStores = [coordinator persistentStores];
//            if (persistentStores.count > 0) {
//                originalStore = persistentStores[0];
//            }
//        }
//		
//        if (originalStore != nil) {
//            // This is a "Save As", so migrate the store to the new URL.
//            success = ([coordinator migratePersistentStore:originalStore
//                                                     toURL:storeURL
//                                                   options:nil
//                                                  withType:[self persistentStoreTypeForFileType:inTypeName]
//                                                     error:outError] != nil);
//        }
//		else {
//            // This is the first Save of a new document, so configure the store.
//            success = [self configurePersistentStoreCoordinatorForURL:storeURL ofType:inTypeName modelConfiguration:nil storeOptions:nil error:nil];
//        }
//        
//        // create a filewrapper for the persistent store
//        NSFileWrapper *persistentStoreWrapper = [[NSFileWrapper alloc] initWithURL:storeURL options:0 error:outError];
//        if (!persistentStoreWrapper) {
//            NSLog(@"unable to create wrapper for %@. error: %@", storeURL.path, [*outError localizedDescription]);
//            return NO;
//        }
//        
//        // add it to bundle wrapper hierarchy
//        [contentWrapper addFileWrapper:persistentStoreWrapper];
        
    } else if (inSaveOperation == NSAutosaveElsewhereOperation) {
        
        if (originalURL) {
            // This is a "Duplicate", so make a copy of the store to the new URL.
            filewrapper = [[NSFileWrapper alloc] initWithURL:originalURL options:NSFileWrapperReadingImmediate error:outError];
            if (!filewrapper) {
                NSLog(@"unable to create wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
                return NO;
            }
            
            // delete bundle if it exists at destination (Filewrapper recommended method WriteToURL will not overwrite)
            if ([[NSFileManager defaultManager] fileExistsAtPath:inAbsoluteURL.path]) {
                success = [[NSFileManager defaultManager] removeItemAtURL:inAbsoluteURL error:outError];
                if (!success) {
                    NSLog(@"unable to remove wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
                    return NO;
                }
            }
            
            // write the copy
            success = [filewrapper writeToURL:inAbsoluteURL
                                      options:NSFileWrapperWritingWithNameUpdating
                          originalContentsURL:nil
                                        error:outError];
            
        } else {
            
            NSPersistentStoreCoordinator *coordinator = [[self managedObjectContext] persistentStoreCoordinator];
            // never saved yet, but still could be some autosave content on disk that coordinator reads from
            // so attempt to retrieve a store from context
            NSArray *persistentStores = [coordinator persistentStores];
            if (persistentStores.count == 0) {
                // Create the content folder
                filewrapper = [self createContentFolderAtURL:inAbsoluteURL
                                                      ofType:inTypeName
                                                       error:outError];
                
                success = (filewrapper != nil);
                
            } else {
                
                // Just create a file wrapper pointing to the existing URL.
                filewrapper = [[NSFileWrapper alloc] initWithURL:inAbsoluteURL
                                                         options:NSFileWrapperReadingImmediate
                                                           error:outError];
                if (!filewrapper) {
                    NSLog(@"unable to create wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
                    return NO;
                }

            }

//            NSLog(@"NSAutosaveElsewhereOperation not handled");
//            return NO;
        }
        
    } else { // This is not a Save-As operation.
           // Just create a file wrapper pointing to the existing URL.
        filewrapper = [[NSFileWrapper alloc] initWithURL:inAbsoluteURL
                                                 options:NSFileWrapperReadingImmediate
                                                   error:outError];
        if (!filewrapper) {
            NSLog(@"unable to create wrapper for %@. error: %@", inAbsoluteURL.path, [*outError localizedDescription]);
            return NO;
        }
    }
        
    /*
     * Important *
     Atomicity during write is a problem that is not addressed in this sample.
     See the ReadMe for discussion.
     */
    
    if (success == YES) {
        // Update the file wrapper: this writes the non-Core Data portions of the document.
        success = [self updateFileWrapper:filewrapper atURL:inAbsoluteURL error:outError];
    }
    
    if (success == YES) {
        // Save the Core Data portion of the document.
        success = [[self managedObjectContext] save:outError];
    }
    
    if (success == YES) {
        // Set the appropriate file attributes (such as "Hide File Extension")
        NSMutableDictionary *fileAttributes = [[self fileAttributesToWriteToURL:inAbsoluteURL ofType:inTypeName forSaveOperation:inSaveOperation originalContentsURL:originalURL error:outError] mutableCopy];
        fileAttributes[NSFileModificationDate] = [NSDate date];
        [[NSFileManager defaultManager] setAttributes:fileAttributes ofItemAtPath:[inAbsoluteURL path] error:nil];
        //        [[NSFileManager defaultManager] changeFileAttributes:fileAttributes atPath:[inAbsoluteURL path]];
    }
	
    return success;
    
}

- (void)moveToURL:(NSURL *)url completionHandler:(void (^)(NSError *))completionHandler
{
 
    // wrap all file access asynchronously
    [self performAsynchronousFileAccessUsingBlock:^(void (^fileAccessCompletionHandler)(void)){

        NSPersistentStoreCoordinator *coordinator = [[self managedObjectContext] persistentStoreCoordinator];
        
        NSError * __autoreleasing error = nil;
        NSURL *originalURL = self.fileURL;
        NSPersistentStore *originalStore = nil;
        if (originalURL) {
            NSURL *originalStoreURL = [self storeURLFromDocumentURL:originalURL];
            originalStore = [coordinator persistentStoreForURL:originalStoreURL];
        } else {
            // never saved yet, but still could be some autosave content on disk that coordinator reads from
            // so attempt to retrieve a store from context
            NSArray *persistentStores = [coordinator persistentStores];
            if (persistentStores.count > 0) {
                originalStore = persistentStores[0];
                originalURL = [self documentURLFromStoreURL:originalStore.URL];
            }
        }

        // extend the completion handler to setup our Persistent Store Coordinator
        void (^newCompletionHandler)(NSError *) = ^(NSError *error) {
            
//            NSLog(@"File URL before move: %@", self.fileURL);
            
            if (!error) {
                NSURL *newStoreURL = [self storeURLFromDocumentURL:url];
                if (originalStore) {
                    // point the coordinator to new URL
                    [coordinator setURL:newStoreURL forPersistentStore:originalStore];
                    
                    if (self.isDraft) {
                        // user moved the draft so expressing an interest in the document
                        // so cancel its draft status
                        [self setDraft:NO];
                        // and give it the proper URL
                        [self setFileURL:url];
                    }
                    
                } else {
                    // no place on disk yet, configure this one
                    [self saveToURL:url
                             ofType:self.fileType //@"com.apimac.inotepad.inotepadfile"
                   forSaveOperation:NSSaveAsOperation
                  completionHandler:^(NSError *errorOrNil) {
                      if (errorOrNil) {
                          NSLog(@"Error moving url %@, %@",newStoreURL, errorOrNil.localizedDescription);
                      };
                  }];

                    //                    [self writeSafelyToURL:newStoreURL
//                                    ofType:NSSQLiteStoreType
//                          forSaveOperation:NSSaveAsOperation
//                                     error:&error];

//                    [self configurePersistentStoreCoordinatorForURL:newStoreURL
//                                                             ofType:NSSQLiteStoreType
//                                                 modelConfiguration:nil
//                                                       storeOptions:nil
//                                                              error:&error];
                }
            }
            
            if (fileAccessCompletionHandler) fileAccessCompletionHandler();
                
            if (completionHandler) completionHandler(error);
            
//            NSLog(@"File URL after move: %@", self.fileURL);
            
        };
    
        if (originalURL) {
            
            if (![[NSFileManager defaultManager] moveItemAtURL:originalURL
                                                         toURL:url
                                                         error:&error]) {
                NSLog(@"Failed to move %@ to %@ with error: %@", originalURL, url, error.localizedDescription);
            }
        
        };
        
        newCompletionHandler(error);
        
    }];
    
}

@end
