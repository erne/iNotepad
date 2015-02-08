//
//  NPMessagePopoverController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 09-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

/*!
 NSViewController subclass to display messages in a popover.
 */
@interface NPMessagePopoverController : NSViewController

/*!
 Hook to the message text view.
 */
@property (weak) IBOutlet NSTextField *messageView;

/*!
 Method to display the popover.
 @param message
 The message to be displayed.
 @param view
 The view spawning the popover.
 @param frame
 The rect in the view from where the popover will appear.
*/
- (void)showMessage:(NSString *)message
           fromView:(NSView *)view
            inFrame:(NSRect)frame;

- (void)closePopover;

@end
