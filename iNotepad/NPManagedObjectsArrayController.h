//
//  NPManagedObjectsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSArrayController subclass managing an array of NSManagedObject objects.
 */
@interface NPManagedObjectsArrayController : NSArrayController

/*!
 Returns YES if the passed index is within the range of our managed array elements count.
 */
- (BOOL)indexValid:(NSInteger)rowIndex;

/*!
 Return YES if elements can be removed from our managed array.
 */
- (BOOL)canDelete;

/*!
 Returns an array of NSManagedObjectID objects representing the NSManagedObject objects in our managed array.
 */
- (NSArray *)selectedObjectsIDs;

/*!
 Returns an array of NSURL objects representing the NSManagedObject objects in our managed array.
 */
- (NSArray *)selectedObjectsIDURIRepresentations;

/*!
 Returns YES if more than an object is selected and the selection is contiguous
 */
- (BOOL)selectionIsContiguous;

/*!
 Quick method to remove all objects from our managed array.
 */
- (void)deleteArrangedObjects;

@end
