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
    
    // get the screen that displays the window
	NSScreen *screen = [self screen];
	if (!screen) {
        // no screen is displaying the window, center it on current screen
		[self center];
	} else {
        // get the window frame
		NSRect windowFrame = [self frame];
        // get the screen frame
		NSRect screenFrame = [screen visibleFrame];
        // make sure the window title is on screen so that it can be moved
		if (windowFrame.origin.y + windowFrame.size.height > screenFrame.origin.y + screenFrame.size.height) {
			[self center];
		}
	}
	
}

@end
