//
//  NSFileManager+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 07-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NSFileManager+Additions.h"

@implementation NSFileManager (Additions)

- (NSString *)uniqueFileName:(NSString *)proposedName forPath:(NSString *)path
{
    
    NSString *pathToCheck = [[path stringByAppendingPathComponent:proposedName] stringByExpandingTildeInPath];
    if (![self fileExistsAtPath:pathToCheck]) {
        // file does not exist
        return proposedName;
    }
    
    // fie exists, must figure out an unique name
    
    // get a name stripped of the extension
    NSString *newName = [proposedName stringByDeletingPathExtension];
    
    // get the extension
    NSString *ext = [proposedName pathExtension];
    if (ext.length == 0) {
        // no extension, nil it
        ext = nil;
    }
    
    // create a temporary name
    NSString *tempName;
    NSInteger i = 0;
    do {
        // increment number while the file exists
        i++;
        // add an number to the file name
        tempName = [NSString stringWithFormat:@"%@ %ld", newName, (long)i];
        pathToCheck = [[path stringByAppendingPathComponent:(ext ?
                                                            [tempName stringByAppendingPathExtension:ext]
                                                             : tempName)] stringByExpandingTildeInPath];
    } while ([self fileExistsAtPath:pathToCheck]);
    
    newName = tempName;
    
    if (ext) {
        // add the extension if we got one
        newName = [newName stringByAppendingPathExtension:ext];
    }
    
    return newName;
    
}


@end
