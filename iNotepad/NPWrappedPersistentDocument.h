//
//  NPWrappedPersistentDocument.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPWrappedPersistentDocument : NSPersistentDocument

- (NSURL *)storeURLFromPath:(NSString *)filePath;
- (BOOL)readFromFileWrapper:(NSFileWrapper *)fileWrapper atPath:(NSString *)path error:(NSError **)error;
//- (BOOL)updateFileWrapper:(NSFileWrapper*)fileWrapper atPath:(NSString *)path error:(NSError **)error;
- (BOOL)updateFileWrapper:(NSFileWrapper*)fileWrapper atURL:(NSURL *)url error:(NSError **)error;

@end
