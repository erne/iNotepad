//
//  NSPersistentDocument+WrapperSUpport.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NSPersistentDocument (WrapperSUpport)

/*
 We need to bypass what NSPersistentDocument does in setFileURL:, but we do want to use the functionality provided by NSDocument's implementation of that method. To achieve this, we create a simple category on NSPersistentDocument with methods that will call the NSDocument version of the method. Then, our subclass will call the category method where it would normally simply call the super implementation.
 */
- (void)simpleSetFileURL:(NSURL *)fileURL;

@end
