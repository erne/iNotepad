//
//  NPInvisibleButtonsView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 07-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPInvisibleButtonsView.h"

@interface NPInvisibleButtonsView ()

@property NSSet *invisibleButtons;

@end

@implementation NPInvisibleButtonsView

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
    
}

- (void)mouseEntered:(NSEvent *)theEvent
{
    
    for (NSButton *button in self.invisibleButtons) {
        [button setHidden:NO];
    }
    
}

- (void)mouseExited:(NSEvent *)theEvent
{
    
    for (NSButton *button in self.invisibleButtons) {
        [button setHidden:YES];
    }
    
}

@end
