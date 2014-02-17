//
//  NPWrappedPersistentDocument.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

/*!
 @category NPWrappedPersistentDocument
 
 A subclass of NSPersistentDocument that allow the core data store to be nested into a bundled package.
 */
@interface NPWrappedPersistentDocument : NSPersistentDocument

/*
 Returns the URL of the store nested into the file path bundle.
 */
- (NSURL *)storeURLFromPath:(NSString *)filePath;
/*
 Reads the document core data nested into the file wrapper.
 @result
 Returns YES on success, on failure returns NO and an appropriate error will be set into the error parameter if not NULL
 */
- (BOOL)readFromFileWrapper:(NSFileWrapper *)fileWrapper atPath:(NSString *)path error:(NSError **)error;
//- (BOOL)updateFileWrapper:(NSFileWrapper*)fileWrapper atPath:(NSString *)path error:(NSError **)error;
/*
 Writes the document core data nested into the file wrapper.
 @result
 Returns YES on success, on failure returns NO and an appropriate error will be set into the error parameter if not NULL
 */
- (BOOL)updateFileWrapper:(NSFileWrapper*)fileWrapper atURL:(NSURL *)url error:(NSError **)error;

@end
