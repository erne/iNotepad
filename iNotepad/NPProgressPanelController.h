//
//  NPProgressPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSWindowController subclass to handle a window showing a progress bar.
 */
@interface NPProgressPanelController : NSWindowController

/*!
 The hook to the message text field.
 */
@property (weak) IBOutlet NSTextField *messageField;

/*!
 The hook to the details text field.
 */
@property (weak) IBOutlet NSTextField *detailsField;

/*!
 The hook to the progress bar.
 */
@property (weak) IBOutlet NSProgressIndicator *progressBar;

/*!
 The hook to the stop button.
 */
@property (weak) IBOutlet NSButton *stopButton;

/*!
 The queue that will spawn a thread and execute the task whose progress we want to track.
 */
@property (strong, nonatomic) NSOperationQueue *queue;

/*!
 Flag to signal that the user has pressed the stop button.
 */
@property BOOL stopped;

/*!
 Public method to set the title for the progress window.
 */
- (void)setWindowTitle:(NSString *)title;

/*!
 Public method to set the main message to display in the progress window.
 */
- (void)setMessage:(NSString *)messageString;
/*!
 Public method to get the main message displayed in the progress window.
 */
- (NSString *)message;

/*!
 Public method to set the details message to display in the progress window.
 */
- (void)setDetails:(NSString *)detailsString;
/*!
 Public method to get the details message displayed in the progress window.
 */
- (NSString *)details;

/*!
 The amount of increment to apply to progress bar.
 */
- (void)incrementProgressBar:(double)delta;
/*!
 The progress value to set in the bar.
 */
- (void)setProgressBarValue:(double)value;
/*!
 The progress value set in the bar.
 */
- (double)progressBarValue;

/*!
 The core public method to display the progress window and invoke the passed selector on the passed target in a background thread.
 @param parentWindow
 The window where the progress panel sheet will spawn from, it may be nil in which case the progress panel will be run as a modal window.
 @param target
 The target of the passed selector.
 @param selector
 The selector to be invoked on the passed target in a background thread.
 @param dictionary
 A dictionary that will be passed to the target along with the selector and can contain appropriate info for the task to be performed.
 */
- (void)runWithWindow:(NSWindow *)parentWindow
			   target:(id)target
			 selector:(SEL)selector
	   userDictionary:(NSDictionary *)dictionary;

/*!
 Public method to close the progress window.
 */
- (void)endProgress;


/*!
 Action method to stop the task in progress.
 */
- (IBAction)stop:(id)sender;

@end
