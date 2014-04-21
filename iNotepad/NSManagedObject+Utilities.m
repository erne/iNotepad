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
    
    // get the object context
    NSManagedObjectContext *context = self.managedObjectContext;
    
    if (!context) {
        // no context, return NO
        return NO;
    }
    
    if (self.isDeleted) {
        // marked for deletion, return NO
        return NO;
    }
    
    return YES;
    
}

@end
