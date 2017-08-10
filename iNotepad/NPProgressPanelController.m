//
//  NPProgressPanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPProgressPanelController.h"

@interface NPProgressPanelController ()

/*!
 Private method to invoke the passed selector on the passed target in a background thread.
 @param target
 The target of the passed selector.
 @param selector
 The selector to be invoked on the passed target in a background thread.
 @param dictionary
 A dictionary that will be passed to the target along with the selector and can contain appropriate info for the task to be performed.
 */
- (void)runTaskOnTarget:(id)target
			   selector:(SEL)selector
		 userDictionary:(NSDictionary *)dictionary;

@end

@implementation NPProgressPanelController

- (NSString *)windowNibName
{
    
    return @"NPProgressPanelController";
    
}

- (void)dealloc
{
    
    // kill the queue object
    self.queue = nil;
    
}

- (void)setWindowTitle:(NSString *)title
{
	
	[[self window] setTitle:title];
	
}

- (void)setMessage:(NSString *)messageString
{
    
    if (!messageString) {
        // replace nil with an empty string since setStringValue will not like nil
        messageString = @"";
    }
	[self.messageField setStringValue:messageString];
	[self.messageField displayIfNeeded];
	
}

- (NSString *)message
{
	
	return [self.messageField stringValue];
	
}

- (void)setDetails:(NSString *)detailsString
{
	
    if (!detailsString) {
        // replace nil with an empty string since setStringValue will not like nil
        detailsString = @"";
    }
    [self.detailsField setStringValue:detailsString];
    [self.detailsField displayIfNeeded];
	
}

- (NSString *)details
{
	
	return [self.detailsField stringValue];
	
}

- (void)incrementProgressBar:(double)delta
{
	
	[self.progressBar incrementBy:delta];
	
}

- (void)setProgressBarValue:(double)value
{
	
	if (value < 0) {
		// a negative value will set bar to indeterminate
		if (![self.progressBar isIndeterminate]) {
			[self.progressBar setIndeterminate:YES];
			[self.progressBar setUsesThreadedAnimation:YES];
			[self.progressBar startAnimation:self];
		}
		return;
	}
	
    // value is positive
    
	if ([self.progressBar isIndeterminate]) {
        // make sure the progress bar is not indeterminate
		[self.progressBar setIndeterminate:NO];
	}
	
    // set the bar value
	[self.progressBar setDoubleValue:value];
	[self.progressBar displayIfNeeded];
	
}

- (double)progressBarValue
{
	
	return [self.progressBar doubleValue];
	
}

- (void)runWithWindow:(NSWindow *)parentWindow
			   target:(id)target
			 selector:(SEL)selector
	   userDictionary:(NSDictionary *)dictionary
{
	
	if (parentWindow) {
		// we got a parent window, so we must run in a sheet thread
        [parentWindow beginSheet:[self window] completionHandler:^(NSModalResponse returnCode) {
            [self sheetDidEnd:[self window] returnCode:returnCode contextInfo:nil];
        }];
//		[NSApp beginSheet:[self window]
//		   modalForWindow:parentWindow
//			modalDelegate:self
//		   didEndSelector:@selector(sheetDidEnd:returnCode:contextInfo:)
//			  contextInfo:NULL];
		
		// call the threaded method
		[self runTaskOnTarget:target selector:selector userDictionary:dictionary];
		
	} else {
        
		// we will run as modal
		NSModalSession session = [NSApp beginModalSessionForWindow:[self window]];
		BOOL running = NO;
		while (!self.stopped) {
			if ([NSApp runModalSession:session] == NSModalResponseContinue) {
				// continue until not stopped or finished
				if (!running) {
					running = YES;
					[self runTaskOnTarget:target selector:selector userDictionary:dictionary];
				}
			} else {
				self.stopped = YES;
			}
		}
		
		[[self window] orderOut:self];
		[NSApp endModalSession:session];
		
	}
	
}

- (void)runTaskOnTarget:(id)target
			   selector:(SEL)selector
		 userDictionary:(NSDictionary *)dictionary
{
	
    // animate the progress bar
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.progressBar startAnimation:self];
    });
	
	if (target) {
        // got a target
		if (selector) {
            // got a selector
            
            // init a dictionary
			NSMutableDictionary *userDictionary;
			if (dictionary) {
				// if we have a dictionary parameter grab its contents and add a reference to self
				userDictionary = [NSMutableDictionary dictionaryWithDictionary:dictionary];
				[userDictionary setObject:self forKey:@"progressPanel"];
			} else {
				// just create a dictionary with a reference to self
				userDictionary = [NSMutableDictionary dictionaryWithObject:self forKey:@"progressPanel"];
			}
            
			// create an operation
			NSInvocationOperation *op = [[NSInvocationOperation alloc] initWithTarget:target
                                                                              selector:selector
                                                                                object:[NSDictionary dictionaryWithDictionary:userDictionary]];
			
			if (!self.queue) {
				// create a queue that will handle thread for us
				self.queue = [[NSOperationQueue alloc] init];
			}
			// add our operation to the queue, so it will be executed
			[self.queue addOperation:op];
			
		}
	}								
	    
}

- (void)endProgress
{
	
	// we're done
    // make sure we're closing on the main thread
    dispatch_queue_t mainQueue = dispatch_get_main_queue();
    dispatch_async(mainQueue, ^{
        
        if ([[self window] isVisible]) {
            if ([[self window] isSheet]) {
                [[[self window] sheetParent] endSheet:[self window]];
//                [NSApp endSheet:[self window]];
            } else {
                [NSApp stopModal];
            }
        }
    });
	
}

- (void)sheetDidEnd:(NSWindow *)sheet returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo
{
	
    if ([sheet isVisible]) {
        [sheet orderOut:self];
    }
	
}

- (IBAction)stop:(id)sender
{
    
    self.stopped = YES;
    
}


@end
