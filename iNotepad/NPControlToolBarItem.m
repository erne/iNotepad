//
//  NPControlToolBarItem.m
//  iNotepad
//
//  Created by Erne on 26-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPControlToolBarItem.h"

@implementation NPControlToolBarItem

- (void)validate
{
	
	if ([[self target] respondsToSelector:@selector(validateToolbarItem:)]) {
        // if our target implements the validateToolbarItem method
        // call it ourselves since it is called automatically by toolbar only for image items
		[self setEnabled:[[self target] validateToolbarItem:self]];
	}
	
}

@end
