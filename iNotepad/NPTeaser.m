//
//  NPTeaser.m
//  iNotepad
//
//  Created by Erne on 01-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPTeaser.h"
#import "NPDocumentController.h"

@interface NPTeaser ()

@end

@implementation NPTeaser

- (NSString *)windowNibName
{
    
    return @"NPTeaser";
    
}

- (void)windowDidLoad {
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
#ifdef XSTORE
    
    self.primaryButton.title = NSLocalizedString(@"More Info", @"More Info");
    self.secondaryButton.title = NSLocalizedString(@"Restore Purchase", @"Restore Purchase");
    
#endif
    
}

- (void)showWindow:(NPDocumentController *)controller;
{
    
    NSInteger result = [NSApp runModalForWindow:[self window]];
    
    [self close];
    
    if (result > 0) {

        // make a dummy item to set its tag and pass it as sender to the app controller
        NPTagMessenger *messenger = [[NPTagMessenger alloc] init];

#ifdef XSTORE
        
        
        [messenger setTag:3];
        [controller showPreferencesPanel:messenger];
        
//        switch (result) {
//            case 1:
//                // restore purchase
//                [controller restorePurchase];
//                break;
//                
//            case 2:
//                // purchase
//                [controller purchase];
//                break;
//        }

#else
        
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
    
#endif
        
    }
    
}

#pragma mark Actions

- (IBAction)cancel:(id)sender
{
    
    [NSApp stopModalWithCode:0];
    
}

- (IBAction)secondaryButtonAction:(id)sender
{
    
    [NSApp stopModalWithCode:1];
    
}

- (IBAction)primaryButtonAction:(id)sender
{
    
    [NSApp stopModalWithCode:2];
    
}

@end
