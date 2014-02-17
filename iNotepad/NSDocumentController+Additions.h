//
//  NSDocumentController+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NSDocumentController (Additions)

- (void)forgetRecentDocumentURL:(NSURL*)URL;

@end
