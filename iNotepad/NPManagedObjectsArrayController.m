//
//  NPManagedObjectsArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPManagedObjectsArrayController.h"

@implementation NPManagedObjectsArrayController

- (BOOL)indexValid:(NSInteger)rowIndex
{
	
    // call generic global check
	return [self.arrangedObjects indexValid:rowIndex];
	
}

- (BOOL)canDelete
{
    
    // call super implementation
    return [super canRemove];
    
}

- (NSArray *)selectedObjectsIDs
{
    
    // get the selected objects array
    NSArray *selectedObjects = self.selectedObjects;
    // init an array to hold the NSManagedObjectID objects
    NSMutableArray *IDs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
        // add the ID
        [IDs addObject:obj.objectID];
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDs];
    
}

- (NSArray *)selectedObjectsIDURIRepresentations
{
    
    // get the selected objects array
    NSArray *selectedObjects = self.selectedObjects;
    // init an array to hold the NSURL objects
    NSMutableArray *IDURIs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
        // add the URL
        [IDURIs addObject:obj.objectID.URIRepresentation];
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDURIs];    
    
}

- (BOOL)selectionIsContiguous
{
    // get the selection indexes
    NSIndexSet *selectionIndexes = self.selectionIndexes;
    // count them
    NSUInteger count = selectionIndexes.count;
    if (count > 1) {
        // to be contiguous there must be at least 1 index
        return ([selectionIndexes countOfIndexesInRange:NSMakeRange(selectionIndexes.firstIndex, count)] == count);
    }
    
    return NO;
    
}

- (void)deleteArrangedObjects
{

    // ask super to remove the objects
    [self removeObjects:self.arrangedObjects];
    
}

@end
