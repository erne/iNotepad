//
//  NPNoteWindow.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteWindow.h"

@implementation NPNoteWindow

- (void)dealloc
{
    
    self.noteText = nil;
    
}

- (BOOL)makeFirstResponder:(NSResponder *)aResponder
{
    
    if ([aResponder isEqualTo:self]) {
        
        double delayInSeconds = .1;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [self makeFirstResponder:self.noteText];
        });
        
    }
    
    return [super makeFirstResponder:aResponder];
    
}



@end
