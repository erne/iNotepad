//
//  NPRolloverButton.m
//  iNotepad
//
//  Created by Erne on 06-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPRolloverButton.h"

@interface NPRolloverButton ()

@property (strong, nonatomic) NSTrackingArea *trackingArea;

@end

@implementation NPRolloverButton

- (void)updateTrackingAreas
{
    
    if (self.trackingArea) {
        [self removeTrackingArea:self.trackingArea];
    }
    
    NSTrackingAreaOptions options = (NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways);
    self.trackingArea = [[NSTrackingArea alloc] initWithRect:self.bounds
                                                     options:options
                                                       owner:self
                                                    userInfo:nil];
    
    [self addTrackingArea:self.trackingArea];
    
}

- (void)mouseEntered:(NSEvent *)theEvent
{
    
    [self.delegate mouseEnteredInButton:self];
    
}

- (void)mouseExited:(NSEvent *)theEvent
{
    
    [self.delegate mouseExitedFromButton:self];
    
}

@end
