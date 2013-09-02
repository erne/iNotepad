//
//  NPMainWindow.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindow.h"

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

- (void)flagsChanged:(NSEvent *)theEvent
{
	
	// monitor the option key stuatus
	
	NSUInteger flags = [theEvent modifierFlags];
	
	if (!_optionKeyPressed && (flags & NSAlternateKeyMask)) {
		_optionKeyPressed = YES;
		if ([[self delegate] respondsToSelector:@selector(optionKeyChanged:)]) {
			[[self delegate] optionKeyChanged:YES];
		}
	} else if (_optionKeyPressed && !(flags & NSAlternateKeyMask)) {
		_optionKeyPressed = NO;
		if ([[self delegate] respondsToSelector:@selector(optionKeyChanged:)]) {
			[[self delegate] optionKeyChanged:NO];
		}
		
	}
	
}

- (BOOL)makeFirstResponder:(NSResponder *)aResponder
{
    
    if ([aResponder isEqualTo:self]) {
        if (self.editingTableView) {
//            // try tell it to the document
//            [[self.windowController document] objectDidEndEditing:self.editingTableView];

            aResponder = self.editingTableView;
            self.editingTableView = nil;
//            return [super makeFirstResponder:self.editingTableView];
        }
    } else if (self.editingTableView) {
        
        self.editingTableView = nil;
        
    }
    
    return [super makeFirstResponder:aResponder];
    
}

@end
