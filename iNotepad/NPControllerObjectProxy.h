//
//  NPControllerObjectProxy.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NPControllerObjectProxy : NSObject //NSProxy

- (id)initWithManagedObject:(NSManagedObject *)object;

@property (strong, nonatomic) NSManagedObject *managedObject;

@end
