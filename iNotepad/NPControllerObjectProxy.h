//
//  NPControllerObjectProxy.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSObject subclass to act as proxy for a core data array controller selection, for some unclear reason NSProxy class can't fit the task.
 */
@interface NPControllerObjectProxy : NSObject //NSProxy

- (id)initWithManagedObject:(NSManagedObject *)object;

/*!
 The represented managed object.
 */
@property (strong, nonatomic) NSManagedObject *managedObject;

@end
