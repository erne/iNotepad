
#import "NSAlert+Blocks.h"

/*!
 Static ivar to store the block to be executed when the user dismisses the alert.
 */
static DismissBlock _dismissBlock;
/*!
 Static ivar to store the block to be executed when the user cancels the alert.
 */
static CancelBlock _cancelBlock;
/*!
 Static ivar to store a flag to signal that the alert has a Cancel button.
 */
static BOOL _hasCancelButton;

@implementation NSAlert (Blocks)

+ (void)showSheetModalForWindow:(NSWindow *)window
                        message:(NSString *)message
                informativeText:(NSString *)text
                     alertStyle:(NSAlertStyle)style
              cancelButtonTitle:(NSString *)cancelButtonTitle
              otherButtonTitles:(NSArray *)otherButtons
         suppressionButtonTitle:(NSString *)suppressionButton
                      onDismiss:(DismissBlock)dismissed
                       onCancel:(CancelBlock)cancelled {
	
    // store a copy of the passed cancel and dismiss blocks
	_cancelBlock  = [cancelled copy];
	_dismissBlock  = [dismissed copy];
	
    // init an alert instance
	NSAlert *alert = [[NSAlert alloc] init];
    
    if (message) {
        // got a message to display in the alert
        [alert setMessageText:message];
    }
    if (text) {
        // got an info to display in the alert
        [alert setInformativeText:text];
    }
    
    // set the alert style
	[alert setAlertStyle:style];
	
	for(NSString *buttonTitle in otherButtons)
        // add a button for each title in the array
		[alert addButtonWithTitle:buttonTitle];
	
	if (cancelButtonTitle) {
        // set the flag telling the alert has a Cancel button
		_hasCancelButton = YES;
        // add the Cancel button
		[alert addButtonWithTitle:cancelButtonTitle];
	}
	else
        // clear the flag telling the alert has a Cancel button
		_hasCancelButton = NO;
	
    if (suppressionButton) {
        // show the suppression check box
        [alert setShowsSuppressionButton:YES];
        // set its title
        [[alert suppressionButton] setTitle:suppressionButton];
    }
    
    if (window) {
        
        
        // display the sheet in the passed window
        
        if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_8) {
            [alert beginSheetModalForWindow:window completionHandler:^(NSModalResponse returnCode) {
                [self.class alertDidEnd:alert returnCode:returnCode contextInfo:nil];
            }];
//            [alert beginSheetModalForWindow:window
//                              modalDelegate:self
//                             didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:)
//                                contextInfo:nil];

        } else {
            // method for 10.9
            [alert beginSheetModalForWindow:window
                          completionHandler:^(NSModalResponse returnCode) {
                              
                              [self alertDidEnd:alert
                                     returnCode:returnCode
                                    contextInfo:NULL];
                              
                          }];
   
        }


    } else {
        
        NSInteger returnCode = [alert runModal];
        
        [self alertDidEnd:alert
               returnCode:returnCode
              contextInfo:NULL];
        
    }
    
}

+ (void)alertDidEnd:(NSAlert *)alert returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo {
	NSInteger count = [[alert buttons] count];
	NSInteger buttonIndex = returnCode-1000;
    BOOL suppress = [alert.suppressionButton.objectValue boolValue];
	
	 // cancel button is last button added
	if(_hasCancelButton && buttonIndex == count-1)
	{
        if (_cancelBlock) {
            // call the cancel block, if any
            _cancelBlock();
        }
	}
	else
	{
        if (_dismissBlock) {
            // call the dismiss block, if any
            _dismissBlock(buttonIndex, suppress);
        }
	}
    
    // free memory
    _cancelBlock = nil;
    _dismissBlock = nil;
    
}


@end
