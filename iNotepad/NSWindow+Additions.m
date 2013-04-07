//
//  NSWindow+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSWindow+Additions.h"

@implementation NSWindow (Additions)

- (void)restoreStateWithCoder:(NSCoder *)coder
{
	
	//NSLog(@"Don't do that");
	
}

- (void)validateWindowPosition
{
    
	NSScreen *screen = [self screen];
	if (!screen) {
		[self center];
	} else {
		NSRect windowFrame = [self frame];
		NSRect screenFrame = [screen visibleFrame];
		if (windowFrame.origin.y + windowFrame.size.height > screenFrame.origin.y + screenFrame.size.height) {
			[self center];
		}
	}
	
}

@end
