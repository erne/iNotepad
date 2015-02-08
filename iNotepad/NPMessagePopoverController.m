//
//  NPMessagePopoverController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 09-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPMessagePopoverController.h"

@interface NPMessagePopoverController ()

@property (strong, nonatomic) NSPopover *popover;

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
    
//    [self closePopover];
    
    if (self.view) {
        // make sure the view is loaded
        
        // compute layout based metrics
        static NSLayoutConstraint *topConstraint;
        
        if (!topConstraint) {
            // get layout top constraint to define a margin for the message view
            NSArray *constraints = self.view.constraints;
            for (NSLayoutConstraint *constraint in constraints) {
                if ([constraint.firstItem isEqualTo:self.messageView]) {
                    NSLayoutAttribute attribute = constraint.firstAttribute;
                    if (attribute == NSLayoutAttributeTop) {
                        topConstraint = constraint;
                        break;
                    }
                }
            }
        }
        
        NSUInteger margin = topConstraint.constant;
        
        [self.messageView setPreferredMaxLayoutWidth:200.00];
        
        // set the message text
        [self.messageView setStringValue:message];
       
        // get the size of the message text in the current font
        NSSize size = [message sizeWithAttributes:@{NSFontAttributeName: self.messageView.font}];
        if (size.width > 300) {
            // we don't want popover wider than 300 pixels
            size.width = 300;
        }
        
        // add the margin to the size
        NSRect viewFrame = self.view.frame;
        viewFrame.size.width = size.width + (margin * 2);
        self.view.frame = viewFrame;
        
        if (!self.popover) {
            // create the popover
            self.popover = [[NSPopover alloc] init];
            self.popover.contentViewController = self;
            self.popover.behavior = NSPopoverBehaviorTransient;
        } else {
            
//            [self.popover setContentSize:viewFrame.size];
        }
        
        if (![self.popover isShown]) {
            
            // show it
            [self.popover showRelativeToRect:frame ofView:view preferredEdge:NSMaxYEdge];

        }

    }
    
}

- (void)closePopover
{
    if (self.popover) {
        // a popover already exists
        if ([self.popover isShown]) {
            // close it if open
            [self.popover close];
        }
    }
}

@end
