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
	
	NSSegmentedControl *control = (NSSegmentedControl *)[self view];
	if ([[control target] respondsToSelector:@selector(validateToolbarItem:)]) {
		BOOL enabled = [[control target] validateToolbarItem:self];
		//NSLog(@"item %@ enabled: %d", [self itemIdentifier], enabled);
		[self setEnabled:enabled];
	}
	
}

@end
