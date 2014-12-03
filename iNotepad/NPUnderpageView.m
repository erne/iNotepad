//
//  NPUnderpageView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPUnderpageView.h"
#import "NSView+Additions.h"

@interface NPUnderpageView ()

@property BOOL useVibrancy;

@end

@implementation NPUnderpageView

//- (id)initWithFrame:(NSRect)frame
//{
//    self = [super initWithFrame:frame];
//    if (self) {
//        // Initialization code here.
//    }
//    
//    return self;
//}

- (void)awakeFromNib
{
    
    if ([self insertVibrancyViewBlendingMode:NSVisualEffectBlendingModeBehindWindow]) {
        self.useVibrancy = YES;
    }
    
}

- (void)drawRect:(NSRect)dirtyRect
{
    // Drawing code here.
    if (!self.useVibrancy) {
    
        [[NSColor underPageBackgroundColor] setFill];
        
        NSRectFill(dirtyRect);

    }
    
}

@end
