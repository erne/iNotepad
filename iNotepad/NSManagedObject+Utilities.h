//
//  NSManagedObject+Utilities.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 22-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <CoreData/CoreData.h>

/*!
 NSManagedObject class extension with some useful functions.
 */
@interface NSManagedObject (Utilities)

/*!
 Query the object if it is available in a context and not marked for deletion.
 */
- (BOOL)objectAvailable;

@end
