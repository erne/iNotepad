//
//  NPMainWindow.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindow.h"
#import "NPTextView.h"

@implementation NPMainWindow

@dynamic delegate;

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

- (void)dealloc
{
    
    self.editingObject = nil;
    
}

- (void)flagsChanged:(NSEvent *)theEvent
{
	
	// monitor the option key stuatus
	
    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = (flags == NSAlternateKeyMask);
	
	if (!_optionKeyPressed && optionPressed) {
		_optionKeyPressed = YES;
		if ([[self delegate] respondsToSelector:@selector(optionKeyChanged:)]) {
			[[self delegate] optionKeyChanged:YES];
		}
	} else if (_optionKeyPressed && !optionPressed) {
		_optionKeyPressed = NO;
		if ([[self delegate] respondsToSelector:@selector(optionKeyChanged:)]) {
			[[self delegate] optionKeyChanged:NO];
		}
		
	}
	
}

- (BOOL)makeFirstResponder:(NSResponder *)aResponder
{
    
    // weird tricks to handle data committing by binding mechanism.
    // it looks like to make for a generic way to trigger the core data bindings saving mechanism the framework will remove the first responder status of an editor making the window the first responder; this will remove the focus from the view being edited and it is not what I as the user would like to see.
    // this override, coupled with the edited object registering itself as the focused object when start editing, will try to ensure that the focus remains on the object being edited.
    
    if ([aResponder isEqualTo:self]) {
        
        if (self.editingObject) {
            
            NSResponder *editingObject = self.editingObject;
            self.editingObject = nil;
            
            // removed text view restoring logic since we removed bindings for our note text
//            NPTextView *textView = nil;
//            NSRange range;
//            NSPoint scrollPosition;
            
//            if ([self.editingObject isKindOfClass:[NPTextView class]]) {
//                textView = (NPTextView *)self.editingObject;
//            }
            
//            if (textView) {
//                
//                range = textView.selectedRange;
//                NSClipView *clipView = (NSClipView *)textView.superview;
//                NSRect documentRect = [clipView documentVisibleRect];
//                scrollPosition = documentRect.origin;
//
//            }
            
            double delayInSeconds = .1;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                
                if ([self isVisible]) {
                    
                    [self makeFirstResponder:editingObject];
                    
//                    if (textView) {
//                        [textView resetSelection];
//                        //                    [textView setSelectedRange:range];
//                        //                    [textView scrollPoint:scrollPosition];
//                    }

                }
                
            });

            
        }
        
    } else if (self.editingObject) {
        
        self.editingObject = nil;
        
    }
    
    return [super makeFirstResponder:aResponder];
    
}

@end
