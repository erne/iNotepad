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

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)showMessage:(NSString *)message
           fromView:(NSView *)view
            inFrame:(NSRect)frame
{
    
    if (self.view) {
        
        [self.messageView setStringValue:message];
        
        NSSize size = [message sizeWithAttributes:@{NSFontAttributeName: self.messageView.font}];
        if (size.width > 300) {
            NSInteger lines = size.width / 300;
            size.width = 300;
            size.height = size.height * lines;
        }
        
        NSRect frame = self.messageView.frame;
        frame.size = size;
        self.messageView.frame = frame;
        
        NSPopover *popover = [[NSPopover alloc] init];
        popover.contentViewController = self;
        popover.behavior = NSPopoverBehaviorTransient;
        
        [popover showRelativeToRect:frame ofView:view preferredEdge:NSMaxYEdge];

    }
    
}

@end
