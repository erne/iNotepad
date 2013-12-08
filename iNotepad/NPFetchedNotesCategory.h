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
//#import "NPCalculatedCategory.h"


@interface NPFetchedNotesCategory : NPCategory //NPCalculatedCategory

@property (nonatomic, retain) NSPredicate *predicate;
@property (nonatomic, retain) NSArray *fetchedNotes;

@end
