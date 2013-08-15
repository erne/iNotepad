//
//  NSArray+Utilities.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSArray (Utilities)

- (BOOL)containsObjects:(NSArray *)objects;
- (BOOL)containsAnyObjectInArray:(NSArray *)objects;

@end
