//
//  NPFadingCap.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFadingCap.h"

@implementation NPFadingCap

- (void)drawRect:(NSRect)dirtyRect
{
	[super drawRect:dirtyRect];
	
    // Drawing code here.
	[NSGraphicsContext saveGraphicsState];
	
    // build the gradient 
    NSColor *backgroundColor = [NSColor textBackgroundColor];
//    if (@available(macOS 10.13, *)) {
//        backgroundColor = [NSColor colorNamed:@"FadingCapGradientStartingColor"];
//    }
    NSGradient *capGradient = [[NSGradient alloc] initWithStartingColor:[backgroundColor colorWithAlphaComponent:(self.bottomCap ? 1.0 : 0.0)]
                                                            endingColor:[backgroundColor colorWithAlphaComponent:(self.bottomCap ? 0.0 : 1.0)]];
    // apply it to the view
    [capGradient drawInRect:[self bounds] angle:90.0];

	[NSGraphicsContext restoreGraphicsState];
	
}

@end
