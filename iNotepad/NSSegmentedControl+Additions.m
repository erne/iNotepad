//
//  NSSegmentedControl+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NSSegmentedControl+Additions.h"

@implementation NSSegmentedControl (Additions)

- (NSInteger)tag
{

    return [self.cell tagForSegment:self.selectedSegment];
    
}

@end
