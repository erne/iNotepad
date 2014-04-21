//
//  NPNotesArraySortDescriptor.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesArraySortDescriptor.h"
#import "NPNote+Additions.h"

@implementation NPNotesArraySortDescriptor

- (NSComparisonResult)compareObject:(id)object1 toObject:(id)object2
{
	
	// cast proper objects
	NPNote *noteItem1 = object1;
	NPNote *noteItem2 = object2;
	
	if (noteItem1.trashFlag.boolValue) {
		// represents empty note, always at bottom
		return NSOrderedDescending;
	}
	
	if (noteItem2.trashFlag.boolValue) {
		// represents empty note, always at bottom
		return NSOrderedAscending;
	}
	
	// Perform default comparison
	return [super compareObject:object1 toObject:object2];
	
}

@end
