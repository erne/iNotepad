//
//  NSArray+Utilities.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSArray class extension with some useful functions.
 */
@interface NSArray (Utilities)

- (BOOL)indexValid:(NSInteger)index;
- (BOOL)containsObjects:(NSArray *)objects;
- (BOOL)containsAnyObjectInArray:(NSArray *)objects;

@end
