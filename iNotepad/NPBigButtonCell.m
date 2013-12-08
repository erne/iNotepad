//
//  NPBigButtonCell.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPBigButtonCell.h"

@implementation NPBigButtonCell

- (NSRect)drawingRectForBounds:(NSRect)theRect
{
	
	// we only want to apply the custom inset to our button
	return NSRectFromCGRect(CGRectInset(NSRectToCGRect(theRect), self.inset, 0.0));
	
}

@end
