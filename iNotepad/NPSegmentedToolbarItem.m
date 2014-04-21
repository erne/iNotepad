//
//  NPSegmentedToolbarItem.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSegmentedToolbarItem.h"

@implementation NPSegmentedToolbarItem

- (void)validate
{
	
	if ([[self target] respondsToSelector:@selector(validateToolbarItem:)]) {
        // if our target implements the validateToolbarItem method
        // call it ourselves since it is called automatically by toolbar only for image items
		[self setEnabled:[[self target] validateToolbarItem:self]];
	}
	
}

@end
