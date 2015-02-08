//
//  NSView+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 21-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSView+Additions.h"

@implementation NSView (Additions)

- (BOOL)isFirstResponder
{

    return (self.window.firstResponder == self);
    
}

- (instancetype)insertVibrancyViewBlendingMode:(NSVisualEffectBlendingMode)mode
{
    Class vibrantClass = NSClassFromString(@"NSVisualEffectView");
    if (vibrantClass)
    {
        NSVisualEffectView *vibrant = [[vibrantClass alloc] initWithFrame:self.bounds];
        [vibrant setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
        [vibrant setBlendingMode:mode];
        [self addSubview:vibrant positioned:NSWindowBelow relativeTo:nil];
        
        return vibrant;
    }
    
    return nil;
}

@end
