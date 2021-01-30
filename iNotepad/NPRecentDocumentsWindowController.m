//
//  NPRecentDocumentsWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-10-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPRecentDocumentsWindowController.h"
#import "UKKQueue.h"
#import "NPScopeBar.h"
#import "NSDocumentController+Additions.h"

@interface NPRecentDocumentsWindowController ()

- (void)updateRecentsList;

/*!
 Private property holding a file watcher instance.
 */
@property (strong, nonatomic) UKKQueue *kQueue;

@end

@implementation NPRecentDocumentsWindowController

- (NSString *)windowNibName
{
    
    return @"NPRecentDocumentsWindow";
    
}

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // instantiate the file watcher
        self.kQueue = [[UKKQueue alloc] init];
        
    }
    return self;
}

- (void)dealloc
{
    
    [[[NSWorkspace sharedWorkspace] notificationCenter] removeObserver:self];
    
}

- (void)windowDidLoad {
    [super windowDidLoad];
    
    [self.window setMovableByWindowBackground:YES];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
//    self.titleBar.startingColor = [NSColor colorWithCalibratedWhite:0.85 alpha:1.0];
////    self.titleBar.endingColor = [NSColor lightGrayColor];
//    self.titleBar.borderColor = [NSColor colorWithCalibratedWhite:0.35 alpha:1.0];
////    [self.titleBar setGradientArea:NSMakeRect(0, 1, self.titleBar.frame.size.width, self.titleBar.frame.size.height - 1)];
//    
//    [self.titleBar showAnimating:NO withContext:NULL];
//    self.titleBar.allowWindowDrag = YES;
    
//    self.headerBar.startingColor = [NSColor colorWithCalibratedWhite:0.98 alpha:1.0];
//    self.headerBar.borderColor = [NSColor colorWithCalibratedWhite:0.75 alpha:1.0];
    [self.headerBar showAnimating:NO withContext:NULL];
    self.headerBar.allowWindowDrag = YES;

    // create the recents list
    [self updateRecentsList];
    
}

- (void)updateRecentsList
{
    
    // get the recent files in an array
    NSArray *recentsArray = [[NSDocumentController sharedDocumentController] recentDocumentURLs];
    
    // init an array to hold the files description dictionaries
    NSMutableArray *tempArray = [[NSMutableArray alloc] initWithCapacity:[recentsArray count]];
    
    // get the shared file manager
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    
    // clear all watched paths from the file watcher
    [self.kQueue removeAllPaths];
    
    // init a modification date
    NSDate *modificationDate = nil;
    // iterate the recents array
    for (NSURL *fileURL in recentsArray) {
        
        if ([fileManager fileExistsAtPath:[fileURL path]]) {
            // the file exists, add it the the file watcher list
            [self.kQueue addPath:[fileURL path]];
            
            // get the file attributes
            NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:[fileURL path] error:nil];
            if (fileAttributes) {
                // set the modification date
                modificationDate = fileAttributes[NSFileModificationDate];
            } else {
                // null date placeholder
                modificationDate = (id)[NSNull null];
            }
            
            // get the file path with tilde shortcut
            NSString *filePath = [NPGlobalConstants stringByAbbreviatingWithTildeInPath:fileURL.path];
            // add to the array a dictionary representing the notepad file
            [tempArray addObject:@{@"URL" : fileURL,
                                   @"name" : [fileManager displayNameAtPath:[fileURL path]],
                                   @"where" : [filePath stringByDeletingLastPathComponent],
                                   @"icon" : [[NSWorkspace sharedWorkspace] iconForFile:[fileURL path]],
                                   @"when" : modificationDate}];
            
        }
        
    }
    
    // observe the rename and delete notifications from the file watcher
    [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self
                                                           selector:@selector(fileChanged:)
                                                               name:UKFileWatcherRenameNotification
                                                             object:nil];
    
    [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self
                                                           selector:@selector(fileChanged:)
                                                               name:UKFileWatcherDeleteNotification
                                                             object:nil];
    
    // store the recents list in the controller bound to the recents table view
    [self.recentsArrayController setContent:tempArray];
    
}

- (void)openNoteFiles:(NSArray *)noteDictionaries
{
    
    for (NSDictionary *recentDictionary in noteDictionaries) {
        
        // get the file URL
        NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
        // try to open it
        [[NSDocumentController sharedDocumentController] openDocumentWithContentsOfURL:documentURL
                                                                               display:YES
                                                                     completionHandler:^(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error) {
                                                                     }];
    }
    
//    [self closeAction:self];
    
}

- (void)showRecentNote:(NSDictionary *)recentDictionary
{
    
    // get the file URL
    NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
    // show in Finder
    [[NSWorkspace sharedWorkspace] selectFile:[documentURL path] inFileViewerRootedAtPath:@""];
    
}

- (void)removeRecentNote:(NSDictionary *)recentDictionary
{
    
    // get the file URL
    NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
    // remove from the recents list
    [[NSDocumentController sharedDocumentController] forgetRecentDocumentURL:documentURL];
    // refresh the list
    [self updateRecentsList];
    
}

#pragma mark - NPFileWatcherDelegate

- (void)fileChanged:(NSNotification *)notification
{
    
    // something changed, refresh the list
    dispatch_async(dispatch_get_main_queue(), ^{
        [self updateRecentsList];
    });
    
}

#pragma mark - Window Delegate

- (void)windowWillClose:(NSNotification *)notification
{
    
    // remove observation while closed
    [[[NSWorkspace sharedWorkspace] notificationCenter] removeObserver:self];

    [self.delegate controllerWillCloseWindow:self];
    
}

#pragma mark Actions

- (IBAction)showRecent:(id)sender {
    
    // get the clicked row
    NSInteger clickedRow = [self.RecentsTableView rowForView:sender];
    // get the object at the clicked row
    NSDictionary *recentDictionary = [[self.recentsArrayController arrangedObjects] objectAtIndex:clickedRow];
    // call the show method
    [self showRecentNote:recentDictionary];
    
}

- (IBAction)removeRecent:(id)sender {
    
    // get the clicked row
    NSInteger clickedRow = [self.RecentsTableView rowForView:sender];
    // get the object at the clicked row
    NSDictionary *recentDictionary = [[self.recentsArrayController arrangedObjects] objectAtIndex:clickedRow];
    // call the remove method
    [self removeRecentNote:recentDictionary];
    
}

- (IBAction)openSelection:(id)sender
{
    
    // call the open method on the selected objects
    [self openNoteFiles:[self.recentsArrayController selectedObjects]];
    
}

- (IBAction)closeAction:(id)sender {
    
    [self.window performClose:sender];
    
}

@end
