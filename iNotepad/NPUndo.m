//
//  NPUndo.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPUndo.h"

@implementation NPUndo

- (void)registerUndoWithTarget:(id)target selector:(SEL)selector object:(id)anObject
{
    
//    NSString *selectorString = NSStringFromSelector(selector);
//    NSArray *ghostSelectors = @[@"_clearChangedThisTransaction:", @"_noop:"];
//    if ([ghostSelectors containsObject:selectorString]) {
//        // !! COREDATA BUG !! these selectors will spawn ghost undo actions
//        return;
//    }
    
    [super registerUndoWithTarget:target selector:selector object:anObject];
    
}

- (id)prepareWithInvocationTarget:(id)target
{
    
    return [super prepareWithInvocationTarget:target];
    
}

- (void)undo
{

    [super undo];
    
}

@end
