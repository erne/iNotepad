//
//  NPMainWindow.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 @protocol NPMainWindowDelegate
 
 A protocol extending the NSWindow delegation protocol to handle specific NPMainWindow requirements.
 */
@protocol NPMainWindowDelegate <NSWindowDelegate>

@optional
/*!
 Optional NPMainWindow delegation prorocol method. Called by NPMainWindow whenever the user presses or releases the option key while it is the active window.
 
 @param pressed
 YES if the option key is being pressed, NO otherwise.
 */
- (void)optionKeyChanged:(BOOL)pressed;

@end

/*!
 NSWindow subclass to handle our Main window requirements.
 */
@interface NPMainWindow : NSWindow {
    
    BOOL _optionKeyPressed;
    
}

/*!
 A delegate object conforming to the NPMainWindowDelegate protocol.
 */
@property (weak) id<NPMainWindowDelegate> delegate;

/*!
 A property holding the object currently being edited.
 */
@property (unsafe_unretained, nonatomic) NSResponder *editingObject;

@end
