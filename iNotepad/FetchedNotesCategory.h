//
//  FetchedNotesCategory.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "CalculatedCategory.h"


@interface FetchedNotesCategory : CalculatedCategory

@property (nonatomic, retain) NSPredicate *predicate;
@property (nonatomic, retain) NSArray *fetchedNotes;

@end
