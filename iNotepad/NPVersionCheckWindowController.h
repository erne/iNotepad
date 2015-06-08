//
//  NPVersionCheckWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

/*!
 Protocol for a NPVersionCheckWindowController delegate.
 */
@protocol NPVersionCheckWindowControllerDelegate <NPWindowControllerDelegate>

/*!
 Required method to tell the delegate that update download has been requested by the user.
 */
- (void)downloadUpdate;

/*!
 Required method to tell the delegate that the user wants to disable automatic version check.
 */
- (void)disableVersionCheck;

/*!
 Required method to tell which version update the user wants to skip.
 */
- (NSString *)lastVersion;

@end


@interface NPVersionCheckWindowController : NSWindowController

@property (weak) IBOutlet NSTextField *messageTextField;
//@property (weak) IBOutlet NSTextField *titleLabel;
//@property (weak) IBOutlet NSTextField *detailsLabel;
@property (weak) IBOutlet NSButton *checkButton;

/*!
 An object conforming to the NPVersionCheckWindowControllerDelegate protocol.
 */
@property (weak) IBOutlet id<NPVersionCheckWindowControllerDelegate> delegate;

- (IBAction)toggleVersionCheck:(id)sender;
- (IBAction)skipThisVersionAction:(id)sender;
- (IBAction)laterAction:(id)sender;
- (IBAction)downloadAction:(id)sender;


@end
