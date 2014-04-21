//
//  NPFetchedNotesCategory.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "NPCategory.h"

/*!
 @class NPFetchedNotesCategory

 NPFetchedNotesCategory is a subclass of the NPCategory managed object class
 fetches the related notes using the predicate (transformable) attribute
 and stores them in the (transient undefined) fetchedNotes attribute
*/
@interface NPFetchedNotesCategory : NPCategory

/*!
 @var predicate
 
 The predicate property is used to set up the request that will fetch the wanted notes.
 It is stored as a tranformable attribute in the core data model.
 */
@property (nonatomic, retain) NSPredicate *predicate;

/*!
 @var fetchedNotes
 
 The fetchedNotes property is used to retrieve the related notes using the predicate attribute.
 It is stored as a undefined transient attribute in the core data model.
 */
@property (readonly, nonatomic) NSArray *fetchedNotes;

@end
