//
//  NPPasswordController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 27-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPasswordController.h"

@interface NPPasswordController ()

/*!
 Enum type to determine the kind of task the class will perform.
 */
enum passMode {
    askPassword = 0, // will ask the user to enter a password that matches with the one stored in our property
    setPassword = 1 // will ask the user to set a password
};

/*!
 Private method called to verify if the password entered by the user matches the one stored in our property.
 */
- (void)verifyPassword;

/*!
 Private method called to accept the password set by the user.
 */
- (void)acceptPassword;

/*!
 Private method that animates the lock icon to give visual feedback when the user has entered incorrect data.
 */
- (void)vibrate;

/*!
 Private method called by the sheet when dismissed.
 */
- (void)passwordSheetDidEnd:(NSWindow *)sheet returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo;

/*!
 Private property where the string that must match is stored.
 */
@property (strong, nonatomic) NSString *password;

/*!
 Private property that will determine the class task.
 */
@property (readwrite, nonatomic) enum passMode mode;  // 0 = ask; 1 = set

/*!
 Private property where we store the number of attempts made by user to enter a correct password, only 3 attempts will be allowed.
 */
@property (readwrite, nonatomic) NSInteger attempts;

/*!
 Since we accept to set a password in 2 steps we use this private property to store which we're in.
 */
@property (readwrite, nonatomic) NSInteger step;

@end

@implementation NPPasswordController

- (NSString *)windowNibName
{
    
    return @"NPPasswordWindow";

}

- (void)passwordSheetDidEnd:(NSWindow *)sheet returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo
{
	
    // make sure we close our stuff
	[self close];
	   
    // perform the action on the delegate (passing nil if no success)
    [self.delegate passwordSet:self.password];
	
}

#pragma mark - public methods

- (BOOL)askPassword:(NSString *)password
{
    
	// reset props
	self.attempts = 0;
	
	self.password = password;
	
	self.mode = askPassword;
    
//    [self lockIcon:YES];
	
	// when asking for password use a modal window
    NSModalResponse response = [NSApp runModalForWindow:[self window]];
	return response == NSModalResponseOK;
	
}

- (void)setPasswordForWindow:(NSWindow *)aWindow withDelegate:(id<NPPasswordControllerDelegate>)aDelegate
{
    
	// be sure we got a window
	if (![self isWindowLoaded]) {
		[self window];
	}
    
	// reset props
	self.step = 0;
	
	self.mode = setPassword;
	
	// start with an open lock icon and an empty pass field
    [self lockIcon:NO];
//    [self.lockIconView setImage:[NSImage imageNamed:@"OpenedPadlockIcon"]];
	[self.passwordCaption setStringValue:NSLocalizedString(@"Please enter the new password:", @"Enter New Password Caption")];
	[self.passwordField setStringValue:@""];
	
    // set our delegate
	self.delegate = aDelegate;
    
	// set password with a modal sheet
    [aWindow beginSheet:[self window] completionHandler:^(NSModalResponse returnCode) {
        [self passwordSheetDidEnd:[self window] returnCode:returnCode contextInfo:nil];
    }];
//	[NSApp beginSheet:[self window]
//	   modalForWindow:aWindow
//		modalDelegate:self
//	   didEndSelector:@selector(passwordSheetDidEnd:returnCode:contextInfo:)
//		  contextInfo:nil];
	
}

#pragma mark - private methods

- (void)lockIcon:(BOOL)value
{
    if (value) {
        self.lockIconView.image = [NSImage imageNamed:NSImageNameLockLockedTemplate];
    } else {
        self.lockIconView.image = [NSImage imageNamed:NSImageNameLockUnlockedTemplate];
    }
}

- (void)vibrate
{
    
    // set the starting frame
    NSRect startFrame = [self.lockIconView frame];
    // set left frame
    NSRect leftFrame = startFrame;
    leftFrame.origin.x -= 10;
    // set right frame
    NSRect rightFrame = startFrame;
    rightFrame.origin.x += 10;
    
    // build vibrate animations dictionaries
    NSDictionary *leftAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                    NSViewAnimationStartFrameKey : [NSValue valueWithRect:startFrame],
                                    NSViewAnimationEndFrameKey : [NSValue valueWithRect:leftFrame]};
    NSDictionary *rightAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                     NSViewAnimationStartFrameKey : [NSValue valueWithRect:leftFrame],
                                     NSViewAnimationEndFrameKey : [NSValue valueWithRect:rightFrame]};
    NSDictionary *endAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                   NSViewAnimationStartFrameKey : [NSValue valueWithRect:rightFrame],
                                   NSViewAnimationEndFrameKey : [NSValue valueWithRect:startFrame]};
    
    // group them in the animation array
    NSArray *animations = @[leftAnimation, rightAnimation, endAnimation];
    
    // create the animation
    NSViewAnimation *animation = [[NSViewAnimation alloc] initWithViewAnimations:animations];
    
    // set the animation behavior
    animation.duration = 0.25;
    animation.animationCurve = NSAnimationEaseInOut;
    animation.frameRate = 25;
    
    animation.animationBlockingMode = NSAnimationNonblockingThreaded;
    
    // let's run
    dispatch_async(dispatch_get_main_queue(), ^{
        [animation startAnimation];
    });
    
}

- (void)acceptPassword
{
	
	if (self.step == 0) {
        // first step completed, user entered a new password
        
        // increment the step prop
		self.step = 1;
        
		// store password enterd by user in a var
		self.password = [self.passwordField stringValue];
		
        // clear the password field
		[self.passwordField setStringValue:@""];
        
		// show a closed lock icon
        [self lockIcon:YES];
//        [self.lockIconView setImage:[NSImage imageNamed:@"ClosedPadlockIcon"]];
        
		// ask again for password confirmation
		[self.passwordCaption setStringValue:NSLocalizedString(@"Please re-enter the password:", @"Re-enter Password Caption")];
        
	} else {
        // second step completed, user entered again the password for confirmation
        
		if ([self.password isEqualToString:[self.passwordField stringValue]]) {
			// the entered passwords do match, time to dismiss the sheet
            [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseOK];
//			[NSApp endSheet:[self window] returnCode:NSModalResponseOK];
            
		} else {
			// the entered passwords do not match, keep asking
			NSBeep();
            
            // animate the lock icon
//            [self vibrate];
            
            // clear the password field
			[self.passwordField setStringValue:@""];
            
		}
	}
    
}

- (void)verifyPassword
{
	
	if ([self.password isEqualToString:self.passwordField.stringValue]) {
		// user entered correct password, end the modal session with OK code
        [self lockIcon:NO];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if ([[self window] sheetParent]) {
                [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseOK];
            } else {
                [self close];
                [NSApp stopModalWithCode:NSModalResponseOK];
            }
        });
        
	} else {
        // user entered incorrect password, end the modal session with Cancel code
		if (self.attempts == 3) {
            // 3 attempts is the max allowed
			//[self incorrectAlert];  // disabled alert, the caller will take responsability to warn the user
            // time to close
//            [self close];
            // stop the  modal session
            if ([[self window] sheetParent]) {
                [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
            } else {
                [self close];
                [NSApp stopModalWithCode:NSModalResponseCancel];
            }
            
		} else {
            // increment the attempts count
			self.attempts++;
			
            // complain aurally
			NSBeep();
            // complain visually
//            [self vibrate];
            
		}
	}
    
}

- (IBAction)cancelPressed:(id)sender {
	
    // clear var
    self.password = nil;
    
    if ([[self window] sheetParent]) {
        [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
    } else {
        [self close];
        [NSApp stopModalWithCode:NSModalResponseCancel];
    }

//    if (self.mode == askPassword) {
//        // stop verifing password for access
//        if ([[self window] sheetParent]) {
//            [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
//        } else {
//            [self close];
//            [NSApp stopModalWithCode:NSModalResponseCancel];
//        }
////        [self close];
////        [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
////        [NSApp stopModalWithCode:NSModalResponseCancel];
//    } else {
//        // cancel password setup
//        if ([[self window] sheetParent]) {
//            [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
//        } else {
//            [self close];
//            [NSApp stopModalWithCode:NSModalResponseCancel];
//        }
////        [[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
////        [NSApp endSheet:[self window] returnCode:NSModalResponseCancel];
//    }
	
}

- (IBAction)okPressed:(id)sender {
    
	if (self.mode == askPassword) {
		// verify password for access
		[self verifyPassword];
	} else {
		// accept password set
		[self acceptPassword];
	}
	
}
@end
