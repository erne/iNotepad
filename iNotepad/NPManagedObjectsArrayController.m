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
	
	return [NPGlobalConstants indexValid:rowIndex inArray:[self arrangedObjects]];
	
}

- (BOOL)canDelete
{
    
    return [super canRemove];
    
}

- (NSArray *)selectedObjectsIDs
{
    
    NSArray *selectedObjects = self.selectedObjects;
    NSMutableArray *IDs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
        [IDs addObject:obj.objectID];
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDs];
    
}

- (NSArray *)selectedObjectsIDURIRepresentations
{
    
    NSArray *selectedObjects = self.selectedObjects;
    NSMutableArray *IDURIs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
//        [IDURIs addObject:[obj identifier]];
        [IDURIs addObject:obj.objectID.URIRepresentation];
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDURIs];    
    
}

- (void)deleteArrangedObjects
{

    [self removeObjects:self.arrangedObjects];
    
}

//- (void)rearrangeObjects
//{
//
//    [super rearrangeObjects];
//
////    [[NSNotificationCenter defaultCenter] postNotificationName:@"objectsRearranged" object:self];
//    
//}

@end
