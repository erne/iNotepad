//
//  NSFileManager+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 07-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSFileManager class extension with some useful functions.
 */
@interface NSFileManager (Additions)

/*!
 Returns an unique file name in the passed path, this implementation will add a number at the end of the proposed name to ensure its uniqueness.
 @param fileName
 The proposed name for the file.
 @param
 The path to a folder into which the file name must be unique.
 */
- (NSString *)uniqueFileName:(NSString *)proposedName forPath:(NSString *)path;

@end
