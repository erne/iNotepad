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

@end
