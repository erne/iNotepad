//
//  NPNoteWindow.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteWindow.h"
#import "NPTextView.h"

@implementation NPNoteWindow

- (void)dealloc
{
    
    self.noteTextView = nil;
    
}

//- (BOOL)makeFirstResponder:(NSResponder *)aResponder
//{
//    
//    if ([aResponder isEqualTo:self]) {
//        
////        aResponder = self.noteText;
//
////        NSRange range = self.noteText.selectedRange;
////        NSClipView *clipView = (NSClipView *)self.noteText.superview;
////        NSRect documentRect = [clipView documentVisibleRect];
////        NSPoint scrollPosition = documentRect.origin;
//        
//        double delayInSeconds = .1;
//        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//            if ([self isVisible]) {
//                
//                [self makeFirstResponder:self.noteText];
//                [self.noteText resetSelection];
//                //            [self.noteText setSelectedRange:range];
//                //            [self.noteText scrollPoint:scrollPosition];
//
//            }
//        });
//        
//    }
//    
//    return [super makeFirstResponder:aResponder];
//    
//}

@end
