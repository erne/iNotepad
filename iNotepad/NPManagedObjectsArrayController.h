//
//  NPManagedObjectsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPManagedObjectsArrayController : NSArrayController

- (NSArray *)selectedObjectsIDs;
- (NSArray *)selectedObjectsIDURIRepresentations;

@end
