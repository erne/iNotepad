#import <Foundation/Foundation.h>

/*!
 The signature of the code block to be executed when the user dismisses the alert, this will be passed the index of the pressed button and a bool to determine if user wants to suppress this dialog.
 */
typedef void (^DismissBlock)(NSInteger buttonIndex, BOOL suppress);
/*!
 The signature of the code block to be executed when the user cancels the alert.
 */
typedef void (^CancelBlock)(void);

/*!
 NSAlert class extension to handle the dialog results with blocks.
 */
@interface NSAlert (Blocks)

/*!
 Display a sheet alert with the passed info responding to the user input with the passed blocks.
 @param window
 The window that will spawn the alert sheet.
 @param message
 The message of the alert.
 @param text
 The informative text of the alert.
 @param style
 The style of the alert.
 @param cancelButtonTitle
 The title for the Cancel button.
 @param otherButtons
 An array of titles to be applied to other buttons in the alert, a button will be created for each title in the array.
 @param suppressionButton
 The title for the suppress this dialog button, if we want one.
 @param dismissed
 The code block to be executed when the user dismisses the alert, this will be passed the index of the pressed button and a bool to determine if user wants to suppress this dialog.
 @param cancelled
 The code block to be executed when the user cancels the alert.
 
 */
+ (void)showSheetModalForWindow:(NSWindow *)window
                        message:(NSString *)message
                informativeText:(NSString *)text
                     alertStyle:(NSAlertStyle)style
              cancelButtonTitle:(NSString *)cancelButtonTitle
              otherButtonTitles:(NSArray *)otherButtons
         suppressionButtonTitle:(NSString *)suppressionButton
                      onDismiss:(DismissBlock)dismissed
                       onCancel:(CancelBlock)cancelled;

@end
