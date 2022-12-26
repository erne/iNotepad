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

- (void)dealloc
{
    
    // let go the editing object
    self.editingObject = nil;
    
}

- (void)flagsChanged:(NSEvent *)theEvent
{
	
    // call super implementation
    [super flagsChanged:theEvent];
	
	// monitor the option key stuatus
	
    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = (flags & NSEventModifierFlagOption) == NSEventModifierFlagOption;
	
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
        // we are the to be set as first responder
        
        if (self.editingObject) {
            // got an object being edited, we want to restore focus on it
            
            // store it in a temporary variable
            NSResponder *editingObject = self.editingObject;
            
            // clear our property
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
            
            // schedule the call to restore focus on the object being edited
            double delayInSeconds = .1;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                
                if ([self isVisible]) {
                    // we're still on screen, restore focus on the editing object
                    [self makeFirstResponder:editingObject];
                    
//                    if (textView) {
//                        [textView resetSelection];
//                    }

                }
                
            });

            
        }
        
    } else if (self.editingObject) {
        // we are not bound to be set first responder but have an editing object set
        
        // clear our editing object property
        self.editingObject = nil;
        
    }
    
    // let super do its job
    return [super makeFirstResponder:aResponder];
    
}

@end
