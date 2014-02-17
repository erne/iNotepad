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
        [self addObserver:self
               forKeyPath:@"hilite"
                  options:NSKeyValueObservingOptionNew
                  context:NULL];
    }
    
    return self;
}

- (void)dealloc
{
    
    [self removeObserver:self
              forKeyPath:@"hilite"];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if ([keyPath isEqualToString:@"hilite"]) {
        self.needsDisplay = YES;
    } else {
        // we didn't handle it so maybe super will do
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
    
}

- (void)drawRect:(NSRect)dirtyRect
{
    // Drawing code here.
    
    [super drawRect:dirtyRect];
    
    if (self.hilite) {
        NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:7.5 yRadius:7.5];
        path.lineWidth = 4.0;
        [[NSColor selectedTextBackgroundColor] set];
        [path stroke];
//        NSFrameRectWithWidth(self.bounds, 2.0);
    }
    
    if (self.ghostSelect) {
        NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:7.5 yRadius:7.5];
        path.lineWidth = 4.0;
        [[NSColor secondarySelectedControlColor] set];
        [path stroke];
        //        NSFrameRectWithWidth(self.bounds, 2.0);
    }
    
}

@end
