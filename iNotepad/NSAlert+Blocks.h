#import <Foundation/Foundation.h>

typedef void (^DismissBlock)(NSInteger buttonIndex, BOOL suppress);
typedef void (^CancelBlock)();

@interface NSAlert (Blocks)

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