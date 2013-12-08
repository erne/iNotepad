//
//  NPManagedObjectsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPManagedObjectsArrayController : NSArrayController

- (BOOL)indexValid:(NSInteger)rowIndex;
- (BOOL)canDelete;

- (NSArray *)selectedObjectsIDs;
- (NSArray *)selectedObjectsIDURIRepresentations;

- (void)deleteArrangedObjects;

@end
