//
//  NPRoundedView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPRoundedView.h"

@implementation NPRoundedView

- (void)drawRect:(NSRect)dirtyRect
{
	[super drawRect:dirtyRect];
	
    // Drawing code here.
    
    [[NSColor windowBackgroundColor] set];
            
    // draw the entire view frame
    NSBezierPath *roundedFrame = [NSBezierPath bezierPathWithRoundedRect:self.bounds
                                                                 xRadius:10.0
                                                                 yRadius:10.0];
    
    [roundedFrame fill];
        
    // make the header gradient
    NSBezierPath *headerPath = [NSBezierPath bezierPath];
    [headerPath moveToPoint:NSMakePoint(0, NSHeight(self.bounds) - 10)];
    [headerPath relativeLineToPoint:NSMakePoint(0, 5)];
    [headerPath relativeCurveToPoint:NSMakePoint(10, 5) controlPoint1:NSMakePoint(0, 0) controlPoint2:NSMakePoint(10, 5)];
    [headerPath relativeLineToPoint:NSMakePoint(NSWidth(self.bounds) - 15, 0)];
    [headerPath relativeCurveToPoint:NSMakePoint(5, -5) controlPoint1:NSMakePoint(0, 0) controlPoint2:NSMakePoint(5, -5)];
    [headerPath relativeLineToPoint:NSMakePoint(0, -5)];
    [headerPath closePath];
    
    [[NSColor colorWithCalibratedWhite:0.97 alpha:1] set];
    [headerPath fill];
		
    // draw the top and bottom frame lines
    [[NSColor darkGrayColor] set];
    [NSBezierPath strokeLineFromPoint:NSMakePoint(0, 20) toPoint:NSMakePoint(NSWidth(self.bounds), 20)];
    [NSBezierPath strokeLineFromPoint:NSMakePoint(0, NSHeight(dirtyRect) - 20) toPoint:NSMakePoint(NSWidth(dirtyRect), NSHeight(dirtyRect) - 20)];
    
    // draw the borderline
    [roundedFrame stroke];

}

@end
