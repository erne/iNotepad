//
//  NPPasswordController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 27-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 Delegate protocol for the NPPasswordController class.
 */
@protocol NPPasswordControllerDelegate <NSObject>

/*!
 Required method to let the delegate handle the password setting.
 */
- (void)passwordSet:(NSString *)password;

@end

/*!
 NSWindowController subclass to set or ask for a password for accessing the document.
 */
@interface NPPasswordController : NSWindowController

/*!
 Hook to the image view used to display the lock icon.
 */
@property (weak) IBOutlet NSImageView *lockIconView;

/*!
 Hook to the text field used to display the caption of the screen.
 */
@property (weak) IBOutlet NSTextField *passwordCaption;

/*!
 Hook to the secure text field used to enter the password.
 */
@property (weak) IBOutlet NSSecureTextField *passwordField;

/*!
 A delegate object conforming to the NPPasswordControllerDelegate protocol.
 */
@property (weak, nonatomic) id<NPPasswordControllerDelegate> delegate;

// public methods
/*!
 The method that will ask the user to type the password that must match the passed string.
 @param password
 The password string that must match.
 @result
 YES if user enterd the correct password, NO otherwise.
 */
- (BOOL)askPassword:(NSString *)password;

/*!
 The method that will ask the user to set the password that will be then passed to the specified delegate.
 @param aWindow
 The window that will spawn the modal sheet where the user will be asked to set the password.
 @param aDelegate
 The delegate object that will be notified when the password has been set.
 */
- (void)setPasswordForWindow:(NSWindow *)aWindow withDelegate:(id<NPPasswordControllerDelegate>)aDelegate;

/*!
 Action method to close the window without confirming.
 */
- (IBAction)cancelPressed:(id)sender;

/*!
 Action method to confirm the user input.
 */
- (IBAction)okPressed:(id)sender;

@end
