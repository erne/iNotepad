//
//  NPPasswordController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 27-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPasswordController.h"

@interface NPPasswordController ()

enum passMode {
    askPassword = 0,
    setPassword = 1
};

- (void)verifyPassword;
- (void)acceptPassword;
- (void)vibrate;

@property (strong, nonatomic) NSString *password;

@property (readwrite, nonatomic) enum passMode mode;  // 0 = ask; 1 = set
@property (readwrite, nonatomic) NSInteger attempts;
@property (readwrite, nonatomic) NSInteger step;

@end

@implementation NPPasswordController

- (NSString *)windowNibName
{
    
    return @"NPPasswordWindow";

}

//- (id)initWithWindow:(NSWindow *)window
//{
//    self = [super initWithWindow:window];
//    if (self) {
//        // Initialization code here.
//    }
//    return self;
//}
//
//- (void)windowDidLoad
//{
//    [super windowDidLoad];
//    
//    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
//}

- (void)passwordSheetDidEnd:(NSWindow *)sheet returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo
{
	
	[self close];
	
//	if (returnCode == NSOKButton) {
    
    // perform the action on the delegate (passing nil if no success)
    [self.delegate passwordSet:self.password];
//	}
	
}

#pragma mark - public methods

- (BOOL)askPassword:(NSString *)pass
{
    
	// reset var
	self.attempts = 0;
	
	self.password = pass;
	
	self.mode = askPassword;
	
	// when asking for password use a modal window
	return [NSApp runModalForWindow:[self window]] == NSOKButton;
	
}

- (void)setPasswordForWindow:(NSWindow *)aWindow withDelegate:(id<NPPasswordControllerDelegate>)aDelegate //selector:(SEL)aSelector
{
    
	// be sure we got a window
	if (![self isWindowLoaded]) {
		[self window];
	}
    
	// reset var
	self.step = 0;
	
	self.mode = setPassword;
	
	// start with an open lock icon
	[self.lockIconView setImage:[NSImage imageNamed:@"OpenedPadlockIcon"]];
	[self.passwordCaption setStringValue:NSLocalizedString(@"Please enter the new password:", @"Enter new password")];
	[self.passwordField setStringValue:@""];
	
	// don't retain these objects, we will run as modal and we're sure they'll be valid when we need them
	self.delegate = aDelegate;
//	self.passSelector = aSelector;
    
	// set password with a modal sheet
	[NSApp beginSheet:[self window]
	   modalForWindow:aWindow
		modalDelegate:self
	   didEndSelector:@selector(passwordSheetDidEnd:returnCode:contextInfo:)
		  contextInfo:nil];
	
}

#pragma mark - private methods

- (void)vibrate
{
    
     NSRect startFrame = [self.lockIconView frame];
    NSRect leftFrame = startFrame;
    leftFrame.origin.x -= 10;
    NSRect rightFrame = startFrame;
    rightFrame.origin.x += 10;
    
    NSDictionary *leftAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                    NSViewAnimationStartFrameKey : [NSValue valueWithRect:startFrame],
                                    NSViewAnimationEndFrameKey : [NSValue valueWithRect:leftFrame]};
    NSDictionary *rightAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                     NSViewAnimationStartFrameKey : [NSValue valueWithRect:leftFrame],
                                     NSViewAnimationEndFrameKey : [NSValue valueWithRect:rightFrame]};
    NSDictionary *endAnimation = @{NSViewAnimationTargetKey : self.lockIconView,
                                   NSViewAnimationStartFrameKey : [NSValue valueWithRect:rightFrame],
                                   NSViewAnimationEndFrameKey : [NSValue valueWithRect:startFrame]};
    
    NSArray *animations = @[leftAnimation, rightAnimation, endAnimation];
    
    NSViewAnimation *animation = [[NSViewAnimation alloc] initWithViewAnimations:animations];
    
    animation.duration = 0.25;
    animation.animationCurve = NSAnimationEaseInOut;
    animation.frameRate = 25;
    
    animation.animationBlockingMode = NSAnimationNonblockingThreaded;
    
    [animation startAnimation];
    
}

- (void)acceptPassword
{
	
	if (self.step == 0) {
		self.step = 1;
		// store password enterd by user in a var
		self.password = [self.passwordField stringValue];
		// clear the password field
		[self.passwordField setStringValue:@""];
		// show a closed lock icon
		[self.lockIconView setImage:[NSImage imageNamed:@"ClosedPadlockIcon"]];
		// ask again for password
		[self.passwordCaption setStringValue:NSLocalizedString(@"Please re-enter the password:", @"Re-enter password")];
	} else {
		if ([self.password isEqualToString:[self.passwordField stringValue]]) {
			// the entered passwords do match, time to dismiss the sheet
			[NSApp endSheet:[self window] returnCode:NSOKButton];
		} else {
			// the entered passwords do not match, keep asking
			NSBeep();
            
            [self vibrate];
            
			[self.passwordField setStringValue:@""];
            
		}
	}
    
}

- (void)verifyPassword
{
    
	// useless method, animation will not work for modal window
	//[self setVibraTimer:nil];
	
	if ([self.password isEqualToString:self.passwordField.stringValue]) {
		// user entered correct password, end the modal session with OK code
		[self close];
		[NSApp stopModalWithCode:NSOKButton];
	} else {
		if (self.attempts == 3) {
			// user entered incorrect password, end the modal session with Cancel code
			//[self incorrectAlert];  // disabled alert, the caller will take responsability to warn the user
			[self close];
			[NSApp stopModalWithCode:NSCancelButton];
		} else {
			self.attempts++;
			
			NSBeep();
            
            [self vibrate];
            
		}
	}
    
}

- (IBAction)cancelPressed:(id)sender {
	
    // clear var
    self.password = nil;
    
	if (self.mode == askPassword) {
		// stop verifing password for access
		[self close];
		[NSApp stopModalWithCode:NSCancelButton];
	} else {
		// cancel password setup
		[NSApp endSheet:[self window] returnCode:NSCancelButton];
	}
	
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
