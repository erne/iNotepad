//
//  NSDocumentController+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSDocumentController+Additions.h"

@implementation NSDocumentController (Additions)

- (void)forgetRecentDocumentURL:(NSURL*)URL
{
    if (URL) {
        // store the recent documents list into an arry
        NSArray* recentDocumentURLs = [self recentDocumentURLs];
        // empty the recent documents list
        [self clearRecentDocuments:self] ;
        // Because noteNewRecentDocumentURL: adds to the top
        // of the list, I need a reverse enumeration to avoid
        // reversing the order of the remaining recent documents
        NSEnumerator* e = [recentDocumentURLs reverseObjectEnumerator] ;
        for (NSURL* aURL in e) {
            if (![aURL isEqual:URL]) {
                [self noteNewRecentDocumentURL:aURL] ;
            }
        }
    }
}

@end
