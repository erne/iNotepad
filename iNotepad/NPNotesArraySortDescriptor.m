//
//  NPNotesArraySortDescriptor.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesArraySortDescriptor.h"

@implementation NPNotesArraySortDescriptor

//- (NSComparisonResult)compareObject:(id)object1 toObject:(id)object2
//{
//	
//	// cast proper objects
//	NSMutableDictionary *noteItem;
//	NSNumber *noteID;
//	
//	noteItem = object1;
//	noteID = [noteItem valueForKey:@"noteID"];
//	
//	if ([noteID intValue] == 0) {
//		// represents empty note, always at bottom
//		return NSOrderedDescending;
//	}
//	
//	noteItem = object2;
//	noteID = [noteItem valueForKey:@"noteID"];
//	
//	if ([noteID intValue] == 0) {
//		// represents empty note, always at bottom
//		return NSOrderedAscending;
//	}
//	
//	// Perform default comparison
//	return [super compareObject:object1 toObject:object2];
//	
//}

@end
