//
//  NPInfoPanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPInfoPanelController.h"
#import "NPDocument.h"

@interface NPInfoPanelController ()

/*!
 Method called by the notification center when a document gets activated.
 */
- (void)documentActivateNotification:(NSNotification *)notification;

/*!
 Method called by the notification center when a document gets deactivated.
 */
- (void)documentDeactivateNotification:(NSNotification *)notification;

@end

@implementation NPInfoPanelController

- (NSString *)windowNibName
{
    
    return @"NPInfoPanel";
    
}

+ (NPInfoPanelController *)sharedInfoPanelController
{
    
    // holds the shared info panel
    static NPInfoPanelController *_sharedInfoPanelController;
    
    // called only once
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // create the shared info panel controller
        _sharedInfoPanelController = [[[self class] alloc] init];
        // set the current document
        _sharedInfoPanelController.currentDocument = [[NSDocumentController sharedDocumentController] currentDocument];
        
        // watch for document switches
        NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
        
        [notificationCenter addObserver:_sharedInfoPanelController
                               selector:@selector(documentActivateNotification:)
                                   name:NPDocumentActivateNotification
                                 object:nil];

        [notificationCenter addObserver:_sharedInfoPanelController
                               selector:@selector(documentDeactivateNotification:)
                                   name:NPDocumentDeactivateNotification
                                 object:nil];

    });
    
    return _sharedInfoPanelController;
    
}

- (void)dealloc
{
    
    // remove observations
    [[NSNotificationCenter defaultCenter] removeObserver:self];

}

- (void)windowDidLoad
{
    
    // call super
    [super windowDidLoad];
    
    // allow the panel to become key only when needed
    [(NSPanel *)[self window] setBecomesKeyOnlyIfNeeded:YES];
    
    // a bottom border that makes panel draggable by down under and limits the data scroll area
    [[self window] setContentBorderThickness:10.0 forEdge:NSMinYEdge];

    // 5 pixels margins for info text
    [self.noteStatistics setTextContainerInset:NSMakeSize(5.0, 5.0)];
	[self.noteInfo setTextContainerInset:NSMakeSize(5.0, 5.0)];

}

- (void)toggleInfoPanel
{
    
    if ([self.window isVisible]) {
        [self close];
    } else {
        [self showWindow:self];
    }
    
}

- (void)documentActivateNotification:(NSNotification *)notification
{
    
    self.currentDocument = notification.object;
    
}

- (void)documentDeactivateNotification:(NSNotification *)notification
{
    
    self.currentDocument = nil;

}

@end
