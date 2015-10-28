//
//  NPImageViewController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Quartz/Quartz.h>

@class NPImageViewController;

/*!
 Delegate protocol for the NPImageViewController class.
 */
@protocol NPImageViewControllerDelegate <NSObject>

@optional
/*!
 Optional method to inform the delegate that the image has been edited.
 */
- (void)imageViewController:(NPImageViewController *)controller
                editedImage:(NSImage *)image
                contextInfo:(NSDictionary *)contextInfo;

/*!
 Optional method to inform the delegate that the popover has been closed.
 */
- (void)imageViewControllerDidClose:(NPImageViewController *)controller;

@end

/*!
 NSViewController subclass to handle the editing of an image in a popover.
 */
@interface NPImageViewController : NSViewController <NSPopoverDelegate, NSWindowDelegate>

/*!
 Hook to the image edit view.
 */
@property (weak) IBOutlet IKImageView *imageView;

/*!
 Hook to the slider used to set the image size.
 */
@property (weak) IBOutlet NSSlider *sizeSlider;

/*!
 Hook to the button used to confirm the changes.
 */
@property (weak) IBOutlet NSButton *okButton;

///*!
// Hook to the button used to display the action menu.
// */
//@property (weak) IBOutlet NSButton *actionButton;
//
///*!
// Hook to the action menu itself.
// */
//@property (strong) IBOutlet NSMenu *actionMenu;

/*!
 A delegate object conforming to the NPImageViewControllerDelegate protocol.
 */
@property (unsafe_unretained) id <NPImageViewControllerDelegate> delegate;

/*!
 The method that will display the edit image popover.
 @param image
 The image we want to edit.
 @param view
 The view spawning the popover.
 @param frame
 The rect in the view from where the popover will appear.
 @param contextInfo
 A dictionary that will be passed back to delegate method.
 */
- (void)editImage:(NSImage *)image
         fromView:(NSView *)view
          inFrame:(NSRect)frame
      contextInfo:(NSDictionary *)contextInfo;

/*!
 Method that will abort any editing and close the popover.
 */
- (void)cancelEdit;

/*!
 Returns YES if the image edit popover is being shown.
 */
- (BOOL)popoverVisible;

/*!
 The method handling action on the size slider. Currently not used, the slider control is bound to the zoomFactor keypath of the image editor view.
 */
- (IBAction)sizeSliderAction:(id)sender;

/*!
 Action method to confirm the changes and dismiss the popover.
 */
- (IBAction)okAction:(id)sender;

/*!
 Action method to cancel the changes and dismiss the popover.
 */
- (IBAction)cancelAction:(id)sender;

/*!
 Action method to display the action menu beside the action button.
 */
- (IBAction)actionClicked:(id)sender;

/*!
 Action method to crop the image selection. Currently not used, the crop action is called directly on the image editor.
 */
- (IBAction)cropAction:(id)sender;

@end
