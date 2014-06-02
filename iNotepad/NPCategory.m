//
//  NPCategory.m
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPCategory.h"
#import "NPNote.h"


@implementation NPCategory

@dynamic categoryID;
@dynamic categoryName;
@dynamic position;
@dynamic notes;

- (void)refresh
{
    
    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        return;
    }
    
    // avoid recursive refresh calls
    if (!_refreshing) {
        // set the signal flag
        _refreshing = YES;
        // tell the context to do the refresh
        [self.managedObjectContext refreshObject:self mergeChanges:YES];
        // clear the signal flag
        _refreshing = NO;
    }
    
}

- (BOOL)isRefreshing
{
    
    return _refreshing;
    
}

@end
