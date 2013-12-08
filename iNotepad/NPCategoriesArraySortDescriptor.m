//
//  NPCategoriesArraySortDescriptor.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArraySortDescriptor.h"
#import "NPCategory+Additions.h"
//#import "CalculatedCategory.h"

@implementation NPCategoriesArraySortDescriptor

- (NSComparisonResult)compareObject:(id)object1 toObject:(id)object2
{
    
//	NSLog(@"custom sort called");
	
	// cast proper objects
	NPCategory *categoryItem1 = object1;
	NPCategory *categoryItem2 = object2;
    
    // All notes Category always on top
//    if ([categoryItem1.identifier isEqualToString:kAllNotesCategoryIdentifier]) {
    if ([categoryItem1.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
		// represents all notes, always first item
		return NSOrderedAscending;
    }
//    if ([categoryItem2.identifier isEqualToString:kAllNotesCategoryIdentifier]) {
    if ([categoryItem2.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
		// represents all notes, always first item
		return NSOrderedDescending;
    }
    
    // Fixed categories always before custom ones
//    if ([categoryItem1.identifier isEqualToString:kRecentNotesCategoryIdentifier]) {
    if ([categoryItem1.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        // Recent notes on top
        return NSOrderedAscending;
    }
//    if ([categoryItem2.identifier isEqualToString:kRecentNotesCategoryIdentifier]) {
    if ([categoryItem2.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        // Recent notes on top
        return NSOrderedDescending;
    }
    
    // Fixed categories always before custom ones
//    if ([categoryItem1.identifier isEqualToString:kNoCategoryIdentifier]) {
    if ([categoryItem1.categoryID isEqualToString:kNoCategoryIdentifier]) {
        // no category notes on top
        return NSOrderedAscending;
    }
//    if ([categoryItem2.identifier isEqualToString:kNoCategoryIdentifier]) {
    if ([categoryItem2.categoryID isEqualToString:kNoCategoryIdentifier]) {
        // no category notes on top
        return NSOrderedDescending;
    }
   
   
//	NSNumber *categoryPos1 = categoryItem1.position;  // [categoryItem1 valueForKey:@"categoryID"];
//	NSNumber *categoryPos2 = categoryItem2.position;  // [categoryItem2 valueForKey:@"categoryID"];
//	
//	if ([categoryPos1 integerValue] == -1) {
//		// represents all notes, always first item
//		return NSOrderedAscending;
//	}
//	
//	if ([categoryPos2 integerValue] == -1) {
//		// represents all notes, always first item
//		return NSOrderedDescending;
//	}
//	
//	if ([categoryPos1 integerValue] < -1) {
//		// some fixed category
//		if ([categoryPos2 integerValue] < -1) {
//			// another fixed category
//			categoryPos1 = [NSNumber numberWithInteger:ABS([categoryPos1 integerValue])];
//			categoryPos2 = [NSNumber numberWithInteger:ABS([categoryPos2 integerValue])];
//			return [categoryPos1 compare:categoryPos2];
//		} else {
//			// a fixed category is always before a custom one
//			return NSOrderedAscending;
//		}
//	}
//	
//	if ([categoryPos2 integerValue] < 0) {
//		// some fixed category
//		// and since categoryID1 is not < 0
//		// a fixed category is always before a custom one
//		return NSOrderedDescending;
//	}
	
	// Perform default comparison
	NSComparisonResult result = [super compareObject:object1 toObject:object2];
    
//    if (result == NSOrderedSame) {
//        result = [super compareObject:categoryItem1.categoryName toObject:categoryItem2.categoryName];
//    }
	
    return  result;
    
}

@end
