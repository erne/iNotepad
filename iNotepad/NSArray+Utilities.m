//
//  NSArray+Utilities.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSArray+Utilities.h"

@implementation NSArray (Utilities)

- (BOOL)containsObjects:(NSArray *)objects
{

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
