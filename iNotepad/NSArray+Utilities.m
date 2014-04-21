//
//  NSArray+Utilities.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSArray+Utilities.h"

@implementation NSArray (Utilities)

- (BOOL)indexValid:(NSInteger)index
{
    
    // return YES if index is within its bounds
    return (index >= 0) && (index < [self count]);
    
}

- (BOOL)containsObjects:(NSArray *)objects
{

    // objects must not be empty
    if (objects.count == 0) {
        return NO;
    }
    
    BOOL objectsAvailable = YES;
    
    for (id object in objects) {
        if (![self containsObject:object]) {
            objectsAvailable = NO;
            break;
        }
    }
    
    return objectsAvailable;

}

- (BOOL)containsAnyObjectInArray:(NSArray *)objects
{
    
    BOOL objectAvailable = NO;
    
    for (id object in objects) {
        if ([self containsObject:object]) {
            objectAvailable = YES;
            break;
        }
    }
    
    return objectAvailable;
    
}

@end
