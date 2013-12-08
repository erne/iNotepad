//
//  NPImageViewController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <Quartz/Quartz.h>

@class NPImageViewController;

@protocol NPImageViewControllerDelegate <NSObject>

@optional
- (void)imageViewController:(NPImageViewController *)controller
                editedImage:(NSImage *)image
                contextInfo:(NSDictionary *)contextInfo;
- (void)imageViewControllerDidClose:(NPImageViewController *)controller;

@end

@interface NPImageViewController : NSViewController <NSPopoverDelegate>

@property (weak) IBOutlet IKImageView *imageView;
@property (weak) IBOutlet NSSlider *zoomSlider;
@property (weak) IBOutlet NSButton *okButton;
@property (weak) IBOutlet NSButton *actionButton;
@property (strong) IBOutlet NSMenu *actionMenu;

// we want to use a textview as delegate
@property (unsafe_unretained) id <NPImageViewControllerDelegate> delegate;

- (void)editImage:(NSImage *)image
         fromView:(NSView *)view
          inFrame:(NSRect)frame
      contextInfo:(NSDictionary *)contextInfo;
- (void)cancelEdit;
- (BOOL)popoverVisible;

- (IBAction)sizeSliderAction:(id)sender;
- (IBAction)okAction:(id)sender;
- (IBAction)cancelAction:(id)sender;
- (IBAction)actionClicked:(id)sender;
- (IBAction)cropAction:(id)sender;

@end
