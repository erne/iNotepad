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

- (void)documentActivateNotification:(NSNotification *)notification;
- (void)documentDeactivateNotification:(NSNotification *)notification;

@end

@implementation NPInfoPanelController

- (NSString *)windowNibName
{
    
    return @"NPInfoPanel";
    
}

+ (NPInfoPanelController *)sharedInfoPanelController
{
    
    static NPInfoPanelController *_sharedInfoPanelController;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInfoPanelController = [[[self class] alloc] init];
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
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // allow the panel to become key only when needed
    [(NSPanel *)[self window] setBecomesKeyOnlyIfNeeded:YES];
    
    // a bottom border that makes panel draggable by down under and limits the data scroll area
    [[self window] setContentBorderThickness:15.0 forEdge:NSMinYEdge];

    // 5 pixels margins for info text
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
