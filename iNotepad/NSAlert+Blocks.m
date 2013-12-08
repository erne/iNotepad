
#import "NSAlert+Blocks.h"

static DismissBlock _dismissBlock;
static CancelBlock _cancelBlock;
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
	
	_cancelBlock  = [cancelled copy];
	_dismissBlock  = [dismissed copy];
	
	NSAlert *alert = [[NSAlert alloc] init];
    if (message) {
        [alert setMessageText:message];
    }
    if (text) {
        [alert setInformativeText:text];
    }
	[alert setAlertStyle:style];
	
	for(NSString *buttonTitle in otherButtons)
		[alert addButtonWithTitle:buttonTitle];
	
	if (cancelButtonTitle) {
		_hasCancelButton = YES;
		[alert addButtonWithTitle:cancelButtonTitle];
	}
	else
		_hasCancelButton = NO;
	
    if (suppressionButton) {
        [alert setShowsSuppressionButton:YES];
        [[alert suppressionButton] setTitle:suppressionButton];
    }
    
	[alert beginSheetModalForWindow:window modalDelegate:self didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:) contextInfo:nil];
	
//	return alert;
}

+ (void)alertDidEnd:(NSAlert *)alert returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo {
	NSInteger count = [[alert buttons] count];
	NSInteger buttonIndex = returnCode-1000;
    BOOL suppress = [alert.suppressionButton.objectValue boolValue];
	
	 // cancel button is last button added
	if(_hasCancelButton && buttonIndex == count-1)
	{
        if (_cancelBlock) {
            _cancelBlock();
        }
	}
	else
	{
        if (_dismissBlock) {
            _dismissBlock(buttonIndex, suppress);
        }
	}
    
    // free memory
    _cancelBlock = nil;
    _dismissBlock = nil;
    
}


@end