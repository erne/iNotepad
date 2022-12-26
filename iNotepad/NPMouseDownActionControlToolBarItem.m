//
//  NPMouseDownActionControlToolBarItem.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-06-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPMouseDownActionControlToolBarItem.h"

@implementation NPMouseDownActionControlToolBarItem

- (void)awakeFromNib
{

    [super awakeFromNib];
    
    NSControl *control = (NSControl *)self.view;
    [control sendActionOn:NSEventMaskLeftMouseDown];
    
}

@end
