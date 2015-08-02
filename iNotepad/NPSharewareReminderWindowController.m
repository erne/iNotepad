//
//  NPSharewareReminderWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPSharewareReminderWindowController.h"
#import "NPGradientView.h"
#import "NPDocumentController.h"

@interface NPSharewareReminderWindowController ()

@end

@implementation NPSharewareReminderWindowController

- (NSString *)windowNibName
{
    
    return @"NPSharewareReminderWindow";
    
}

- (void)windowDidLoad
{
    
    [super windowDidLoad];
    
	[self.gradientView setStartingColor:[NSColor colorWithCalibratedWhite:1.00 alpha:0.0]];
	[self.gradientView setEndingColor:[NSColor colorWithCalibratedWhite:0.75 alpha:0.6]];
	[self.gradientView setWelcomeString:[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"]];
	[self.gradientView setCommentString:[NSString stringWithFormat:@"Version %@",
									[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]]];
	[self.gradientView setNeedsDisplay:YES];
    
#ifdef XSTORE
    // deal with Apple store semantics
    NSString *reminderText = [self.reminderTextField stringValue];
    reminderText = NSLocalizedString(@"This copy of iNotepad has not been purchased yet and some features are not available. To obtain a full version please purchase.", @"Not purchased yet message");
    self.reminderTextField.stringValue = reminderText;
    SEL action = self.registrationButton.action;
    [self.registrationButton setHidden:YES];
    self.buyButton.title = NSLocalizedString(@"Purchase…", @"Purchase");
    self.buyButton.action = action;
#endif
    
}

- (void)showWindow:(NPDocumentController *)controller;
{
	
	NSInteger result = [NSApp runModalForWindow:[self window]];
	
	[self close];
	
	if (result > 0) {
		// make a dummy item to set its tag and pass it as sender to the app controller
        NPTagMessenger *messenger = [[NPTagMessenger alloc] init];

		switch (result) {
			case 1:
				// register
				[messenger setTag:3];
				[controller showPreferencesPanel:messenger];
				break;
                
			case 2:
				// buy
				[messenger setTag:2];
				[controller openURL:messenger];
				break;
                
		}
		
	}
    
}

#pragma mark Actions

- (IBAction)notYet:(id)sender
{
	
	[NSApp stopModalWithCode:0];
	
}

- (IBAction)registerPane:(id)sender
{
	
	[NSApp stopModalWithCode:1];
	
}

- (IBAction)buy:(id)sender
{
	
	[NSApp stopModalWithCode:2];
	
}

@end
