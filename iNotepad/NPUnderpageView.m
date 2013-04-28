//
//  NPUnderpageView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPUnderpageView.h"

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

- (void)drawRect:(NSRect)dirtyRect
{
    // Drawing code here.
    [[NSColor underPageBackgroundColor] setFill];
    
    NSRectFill(dirtyRect);
    
}

@end
