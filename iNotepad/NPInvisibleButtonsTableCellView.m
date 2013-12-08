//
//  NPInvisibleButtonsTableCellView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 07-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPInvisibleButtonsTableCellView.h"

@interface NPInvisibleButtonsTableCellView ()

@property NSSet *invisibleButtons;
@property NSTrackingArea *trackingArea;
@property BOOL mouseInside;

@end

@implementation NPInvisibleButtonsTableCellView

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    NSMutableSet *invisibles = [[NSMutableSet alloc] initWithCapacity:1];
    
    NSArray *subViews = self.subviews;
    
    for (NSView *view in subViews) {
        if (view.isHidden && [view isKindOfClass:[NSButton class]]) {
            [invisibles addObject:view];
        }
    }
    
    self.invisibleButtons = [NSSet setWithSet:invisibles];
    
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds
                                                       options:(NSTrackingMouseEnteredAndExited | NSTrackingInVisibleRect | NSTrackingActiveInKeyWindow)
                                                         owner:self
                                                      userInfo:@{@"invisibleButtonsTrackingArea": @(YES)}]];
    
}

- (void)updateTrackingAreas
{
    
    [super updateTrackingAreas];
    
    for (NSTrackingArea *trackingArea in self.trackingAreas) {
        BOOL myTrackingArea = [trackingArea.userInfo[@"invisibleButtonsTrackingArea"] boolValue];
        if (myTrackingArea) {
            [self removeTrackingArea:trackingArea];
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
    
    NSTrackingAreaOptions options = (NSTrackingMouseEnteredAndExited | NSTrackingInVisibleRect | NSTrackingActiveInKeyWindow);
    if (self.mouseInside) {
        options = (options | NSTrackingAssumeInside);
    }
    
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds
                                                       options:options
                                                         owner:self
                                                      userInfo:@{@"invisibleButtonsTrackingArea": @(YES)}]];
    
}

- (void)mouseEntered:(NSEvent *)theEvent
{
    
    self.mouseInside = YES;
    
    for (NSButton *button in self.invisibleButtons) {
        [button setHidden:NO];
    }
    
    [super mouseEntered:theEvent];
    
}

- (void)mouseExited:(NSEvent *)theEvent
{
    
    self.mouseInside = NO;

    for (NSButton *button in self.invisibleButtons) {
        [button setHidden:YES];
    }
    
    [super mouseExited:theEvent];
    
}

@end
