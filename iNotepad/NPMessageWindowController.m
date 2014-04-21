//
//  NPMessageWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-12-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMessageWindowController.h"

@interface NPMessageWindowController ()

@end

@implementation NPMessageWindowController

- (id)initWithMessageURL:(NSURL *)URL
{
	
    self = [self init];
	if (self) {
		
		// message URL referenced by bindings in the nib
		[self setMessageURL:URL];
		
	}
	
	return self;
	
}

- (NSString *)windowNibName
{
    
    return @"NPMessageWindow";
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // center the window
	[[self window] center];

}

#pragma mark Window delegate
- (void)windowWillClose:(NSNotification *)notification
{
    
    // tell the delegate our window is about to close
    [self.delegate controllerWillCloseWindow:self];
	
}

@end
