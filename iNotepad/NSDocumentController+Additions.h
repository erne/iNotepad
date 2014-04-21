//
//  NSDocumentController+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSDocumentController class extension with some useful functions.
 */
@interface NSDocumentController (Additions)

/*!
 Method to remove the passed URL from the recent documents list.
 */
- (void)forgetRecentDocumentURL:(NSURL*)URL;

@end
