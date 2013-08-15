//
//  NPProgressPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPProgressPanelController : NSWindowController

@property (weak) IBOutlet NSTextField *messageField;
@property (weak) IBOutlet NSTextField *detailsField;
@property (weak) IBOutlet NSProgressIndicator *progressBar;
@property (weak) IBOutlet NSButton *stopButton;

@property (strong, nonatomic) NSOperationQueue *queue;
@property BOOL stopped;

- (void)setWindowTitle:(NSString *)title;

- (void)setMessage:(NSString *)messageString;
- (NSString *)message;

- (void)setDetails:(NSString *)detailsString;
- (NSString *)details;

- (void)incrementProgressBar:(double)delta;
- (void)setProgressBarValue:(double)value;
- (double)progressBarValue;

- (void)runWithWindow:(NSWindow *)parentWindow
			   target:(id)target
			 selector:(SEL)selector
	   userDictionary:(NSDictionary *)dictionary;

- (void)endProgress;

- (IBAction)stop:(id)sender;

@end
