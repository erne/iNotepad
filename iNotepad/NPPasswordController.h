//
//  NPPasswordController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 27-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@protocol NPPasswordControllerDelegate <NSObject>

- (void)passwordSet:(NSString *)password;

@end

@interface NPPasswordController : NSWindowController

@property (weak) IBOutlet NSImageView *lockIconView;
@property (weak) IBOutlet NSTextField *passwordCaption;
@property (weak) IBOutlet NSSecureTextField *passwordField;

// will use this delegate and selector to handle user input
@property (weak, nonatomic) id<NPPasswordControllerDelegate> delegate;
//@property (readwrite, nonatomic) SEL passSelector;

// public methods
- (BOOL)askPassword:(NSString *)password;
- (void)setPasswordForWindow:(NSWindow *)aWindow withDelegate:(id<NPPasswordControllerDelegate>)aDelegate; // selector:(SEL)aSelector;

- (IBAction)cancelPressed:(id)sender;
- (IBAction)okPressed:(id)sender;

@end
