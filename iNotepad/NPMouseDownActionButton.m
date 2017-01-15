//
//  NPMouseDownActionButton.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-06-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPMouseDownActionButton.h"

@implementation NPMouseDownActionButton

//- (id)initWithCoder:(NSCoder *)aDecoder
//{
//    self = [super initWithCoder:aDecoder];
//    if (self) {
//        // Initialization code here.
////        [self sendActionOn:NSLeftMouseDown];
//    }
//    return self;
//}
//
//- (id)initWithFrame:(NSRect)frame
//{
//    self = [super initWithFrame:frame];
//    if (self) {
//        // Initialization code here.
//        [self sendActionOn:NSLeftMouseDown];
//    }
//    return self;
//}

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    [self sendActionOn:NSEventMaskLeftMouseDown];
    
}

@end
