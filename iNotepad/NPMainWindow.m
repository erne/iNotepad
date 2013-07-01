//
//  NPMainWindow.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindow.h"

@implementation NPMainWindow

//- (void)selectNextKeyView:(id)sender
//{
//    
//    NSLog(@"selectNextKeyView called by %@", sender);
//    
//    [super selectNextKeyView:sender];
//    
//}
//
//- (void)selectKeyViewFollowingView:(NSView *)referenceView
//{
//    
//    NSLog(@"selectKeyViewFollowingView called for %@", referenceView);
//    
//    [super selectKeyViewFollowingView:referenceView];
//    
//    
//}

- (BOOL)makeFirstResponder:(NSResponder *)aResponder
{
    
    if ([aResponder isEqualTo:self]) {
        if (self.editingTableView) {
            return [super makeFirstResponder:self.editingTableView];
        }
    } else {
        self.editingTableView = nil;
    }
    
    return [super makeFirstResponder:aResponder];
    
}

@end
