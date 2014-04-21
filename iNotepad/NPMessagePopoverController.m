//
//  NPMessagePopoverController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 09-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPMessagePopoverController.h"

@interface NPMessagePopoverController ()

@end

@implementation NPMessagePopoverController

- (NSString *)nibName
{
    
    return @"NPMessagePopover";
    
}

- (void)showMessage:(NSString *)message
           fromView:(NSView *)view
            inFrame:(NSRect)frame
{
    
    if (self.view) {
        // make sure the view is loaded
        
        // set the message text
        [self.messageView setStringValue:message];
        
        // get the size of the message text in the current font
        NSSize size = [message sizeWithAttributes:@{NSFontAttributeName: self.messageView.font}];
        if (size.width > 300) {
            // we don't want popover wider than 300 pixels
            NSInteger lines = size.width / 300;
            // calculate how many lines are needed to display the message in 300 pixels wide box
            size.width = 300;
            // calculate the size height
            size.height = size.height * lines;
        }
        
        // get the frame of the message text view
        NSRect frame = self.messageView.frame;
        // set its size to the calculated one
        frame.size = size;
        // set the new frame
        self.messageView.frame = frame;
        
        // create the popover
        NSPopover *popover = [[NSPopover alloc] init];
        popover.contentViewController = self;
        popover.behavior = NSPopoverBehaviorTransient;
        
        // show it
        [popover showRelativeToRect:frame ofView:view preferredEdge:NSMaxYEdge];

    }
    
}

@end
