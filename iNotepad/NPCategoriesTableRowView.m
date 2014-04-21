//
//  NPCategoriesTableRowView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 28-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesTableRowView.h"

@implementation NPCategoriesTableRowView

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
        // observe our own hilite property
        [self addObserver:self
               forKeyPath:@"hilite"
                  options:NSKeyValueObservingOptionNew
                  context:NULL];
    }
    
    return self;
}

- (void)dealloc
{
    
    // remove observation
    [self removeObserver:self
              forKeyPath:@"hilite"];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if ([keyPath isEqualToString:@"hilite"]) {
        // hilite has been changed, trigger drawRect
        self.needsDisplay = YES;
    } else {
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
    
}

- (void)drawRect:(NSRect)dirtyRect
{
    // Drawing code here.
    
    // let super do its job
    [super drawRect:dirtyRect];
    
    if (self.hilite) {
        // wants hilight, build a rounded rectangle bezier path inset 3 pixels in widht and 1 pixel in height
        NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:NSInsetRect(self.bounds, 3.0, 1.0) xRadius:7.5 yRadius:7.5];
        // draw the path 2 pixels wide colored like selected text
        path.lineWidth = 2.0;
        [[NSColor selectedTextBackgroundColor] set];
        [path stroke];
    }
    
//    if (self.ghostSelect) {
//        NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:7.5 yRadius:7.5];
//        path.lineWidth = 4.0;
//        [[NSColor secondarySelectedControlColor] set];
//        [path stroke];
//    }
    
}

@end
