//
//  NPCategoriesArraySortDescriptor.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArraySortDescriptor.h"
#import "NPCategory+Additions.h"

@implementation NPCategoriesArraySortDescriptor

- (NSComparisonResult)compareObject:(id)object1 toObject:(id)object2
{
	
	// cast proper objects
	NPCategory *categoryItem1 = object1;
	NPCategory *categoryItem2 = object2;
    
    // All notes Category always on top
    if ([categoryItem1.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
		// represents all notes, always first item
		return NSOrderedAscending;
    }

    if ([categoryItem2.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
		// represents all notes, always first item
		return NSOrderedDescending;
    }
    
    // default Recent Notes category always before others
    if ([categoryItem1.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        // Recent notes on top
        return NSOrderedAscending;
    }
    if ([categoryItem2.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        // Recent notes on top
        return NSOrderedDescending;
    }
    
    // default NO Category category always before custom ones
    if ([categoryItem1.categoryID isEqualToString:kNoCategoryIdentifier]) {
        // no category notes on top
        return NSOrderedAscending;
    }

    if ([categoryItem2.categoryID isEqualToString:kNoCategoryIdentifier]) {
        // no category notes on top
        return NSOrderedDescending;
    }
	
	// Perform default comparison
	NSComparisonResult result = [super compareObject:object1 toObject:object2];
	
    return  result;
    
}

@end
