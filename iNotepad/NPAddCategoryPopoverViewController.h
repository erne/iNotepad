//
//  NPAddCategoryPopoverViewController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class NPAddCategoryPopoverViewController;

/*!
 Delegate protocol for the NPImageViewController class.
 */
@protocol NPAddCategoryPopoverViewControllerDelegate <NSObject>

@optional
/*!
 Optional method to inform the delegate that the image has been edited.
 */
- (void)addCategoryPopoverViewController:(NPAddCategoryPopoverViewController *)controller
               addCategoryWithDictionary:(NSDictionary *)categoryDictionary
                             contextInfo:(NSDictionary *)contextInfo;

/*!
 Optional method to inform the delegate that the popover has been closed.
 */
- (void)addCategoryPopoverViewControllerDidClose:(NPAddCategoryPopoverViewController *)controller
                                     contextInfo:(NSDictionary *)contextInfo;

@end

@interface NPAddCategoryPopoverViewController : NSViewController <NSPopoverDelegate>

@property (weak) IBOutlet NSTextField *messageTextField;

/*!
 A delegate object conforming to the NPAddCategoryPopoverViewControllerDelegate protocol.
 */
@property (weak) IBOutlet id <NPAddCategoryPopoverViewControllerDelegate> delegate;

@property (strong, nonatomic) NSDictionary *categoryDictionary;
@property BOOL canceled;

/*!
 Returns YES if the image edit popover is being shown.
 */
- (BOOL)popoverVisible;

- (void)setLabelText:(NSString *)labelText;
- (void)showPopoverForCategoryDictionary:(NSDictionary *)dictionary
                                fromView:(NSView *)view
                                 inFrame:(NSRect)frame
                             contextInfo:(NSDictionary *)contextInfo;

- (IBAction)cancelAction:(id)sender;
- (IBAction)okAction:(id)sender;

@end
