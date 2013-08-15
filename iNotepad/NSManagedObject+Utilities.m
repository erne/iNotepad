//
//  NSManagedObject+Utilities.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 22-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSManagedObject+Utilities.h"

@implementation NSManagedObject (Utilities)

- (BOOL)objectAvailable
{
    
    NSManagedObjectContext *context = self.managedObjectContext;
    
    if (!context) {
        return NO;
    }
    
    if (self.isDeleted) {
        return NO;
    }
    
    return YES;
    
}

@end
