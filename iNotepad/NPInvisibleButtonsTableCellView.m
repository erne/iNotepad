//
//  NPInvisibleButtonsTableCellView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 07-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPInvisibleButtonsTableCellView.h"

@interface NPInvisibleButtonsTableCellView ()

/*!
 A set holding the buttons to be shown on mouse over.
 */
@property NSSet *invisibleButtons;

/*!
 The tracking area used to track the mouse.
 */
@property NSTrackingArea *trackingArea;

/*!
 A flag to signal if mouse is hovering inside the tracking area.
 */
@property BOOL mouseInside;

@end

@implementation NPInvisibleButtonsTableCellView

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    // init the invisible buttons set
    NSMutableSet *invisibles = [[NSMutableSet alloc] initWithCapacity:1];
    
    // get all our subviews
    NSArray *subViews = self.subviews;
    
    for (NSView *view in subViews) {
        if (view.isHidden && [view isKindOfClass:[NSButton class]]) {
            // find hidden button subviews and add them to the set
            [invisibles addObject:view];
        }
    }
    
    // store them as an immutable set
    self.invisibleButtons = [NSSet setWithSet:invisibles];
    
    // create the area that will track mouse
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds
                                                       options:(NSTrackingMouseEnteredAndExited | NSTrackingInVisibleRect | NSTrackingActiveInKeyWindow)
                                                         owner:self
                                                      userInfo:@{@"invisibleButtonsTrackingArea": @(YES)}]];
    
}

- (void)updateTrackingAreas
{
    
    // make sure super does its job
    [super updateTrackingAreas];
    
    // remove all tracking areas we may have created
    for (NSTrackingArea *trackingArea in self.trackingAreas) {
        BOOL myTrackingArea = [trackingArea.userInfo[@"invisibleButtonsTrackingArea"] boolValue];
        if (myTrackingArea) {
            [self removeTrackingArea:trackingArea];
            // we know we may have created just one tracking area, so no need to go on
            break;
        }
    }

    // remove live scrolling support because it's weird to the eye, especially for bouncing scrolls
//    BOOL mouseInside = NO;
//    NSPoint mouseLocationInWindow = [NSEvent mouseLocation];
//    mouseLocationInWindow = [self.window convertRectFromScreen:NSMakeRect(mouseLocationInWindow.x, mouseLocationInWindow.y, 1, 1)].origin;
//    if (NSMouseInRect(mouseLocationInWindow, [self convertRect:self.frame toView:nil], self.isFlipped)) {
//        mouseInside = YES;
//    }
//    
//    if (self.mouseInside != mouseInside) {
//        if (mouseInside) {
//            [self mouseEntered:nil];
//        } else {
//            [self mouseExited:nil];
//        }
//    }
    
    // set the tracking options
    NSTrackingAreaOptions options = (NSTrackingMouseEnteredAndExited | NSTrackingInVisibleRect | NSTrackingActiveInKeyWindow);
    if (self.mouseInside) {
        // we know mouse is already inside, add this info to the options
        options = (options | NSTrackingAssumeInside);
    }
    
    // add the new tracking area
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds
                                                       options:options
                                                         owner:self
                                                      userInfo:@{@"invisibleButtonsTrackingArea": @(YES)}]];
    
}

- (void)mouseEntered:(NSEvent *)theEvent
{
    
    // set the inside flag
    self.mouseInside = YES;
    
    for (NSButton *button in self.invisibleButtons) {
        // show our buttons
        [button setHidden:NO];
    }
    
    // pass event to super
    [super mouseEntered:theEvent];
    
}

- (void)mouseExited:(NSEvent *)theEvent
{
    
    // clear the inside flag
    self.mouseInside = NO;

    for (NSButton *button in self.invisibleButtons) {
        // hide our buttons
        [button setHidden:YES];
    }
    
    // pass event to super
    [super mouseExited:theEvent];
    
}

@end
