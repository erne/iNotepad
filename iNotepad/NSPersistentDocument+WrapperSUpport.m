//
//  NSPersistentDocument+WrapperSUpport.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSPersistentDocument+WrapperSUpport.h"

@implementation NSPersistentDocument (WrapperSUpport)

// Forwards the message to NSDocument's setFileURL: (skips NSPersistentDocument's implementation).
- (void)simpleSetFileURL:(NSURL *)fileURL {
    [super setFileURL:fileURL];
}

@end
