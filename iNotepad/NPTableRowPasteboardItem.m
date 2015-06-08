//
//  NPTableRowPasteboardItem.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 26-05-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPTableRowPasteboardItem.h"

@implementation NPTableRowPasteboardItem

- (instancetype)initWithRowIndex:(NSUInteger)index
{
    
    if (self = [super init]) {
        self.rowIndex = index;
    }
    
    return self;
    
}

- (NSString *)path
{
    
    NSLog(@"path called");
    
    return nil;
    
}

@end
