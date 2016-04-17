//
//  NPWelcomeWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWelcomeWindowController.h"
#import "UKKQueue.h"
#import "NPGradientView.h"
#import "NPBigButtonCell.h"
#import "NSDocumentController+Additions.h"

@interface NPWelcomeWindowController ()

/*!
 Private property holding a file watcher instance.
 */
@property (strong, nonatomic) UKKQueue *kQueue;

@end

@implementation NPWelcomeWindowController

- (NSString *)windowNibName
{
    
    return @"NPWelcomeWindow";
    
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

- (void)windowDidLoad
{
    [super windowDidLoad];
    
	// center the window
	[[self window] center];

    // set colors for the gradient view
    [self.gradientView setStartingColor:[NSColor colorWithCalibratedWhite:1.00 alpha:0.0]];
	[self.gradientView setEndingColor:[NSColor colorWithCalibratedWhite:0.75 alpha:0.6]];
    
    // set the strings for the gradient view
	[self.gradientView setWelcomeString:[NSString stringWithFormat:NSLocalizedString(@"Welcome to %@", @"Welcome message"), [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"]]];
	[self.gradientView setCommentString:[NSString stringWithFormat:NSLocalizedString(@"Version %@", "Version"),
									[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]]];
    
    // refresh the gradient view
	[self.gradientView setNeedsDisplay:YES];
    
	// the new file button
	[(NPBigButtonCell *)[self.fileNewButton cell] setInset:20.0];
	
    // create an attributed string to set the title of the new file button
	NSString *mainTitle = NSLocalizedString(@"Create a new notepad", @"Create a new notepad");
	NSString *descriptionTitle = [NSString stringWithFormat:NSLocalizedString(@"Create a new %@ document with your preferred name and location.", @"Create a new notepad message"), [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"]];
	
	NSDictionary *attributes = [NSDictionary dictionaryWithObject:[NSFont boldSystemFontOfSize:[NSFont systemFontSize]]
														   forKey:NSFontAttributeName];
	
	NSMutableAttributedString *attributedTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\n", mainTitle]
                                                                                        attributes:attributes];
	
	attributes = [NSDictionary dictionaryWithObject:[NSFont systemFontOfSize:[NSFont systemFontSize]]
											 forKey:NSFontAttributeName];
	
	[attributedTitle appendAttributedString:[[NSAttributedString alloc]
											  initWithString:descriptionTitle
											  attributes:attributes]];
	
	[self.fileNewButton setAttributedTitle:attributedTitle];
	[self.fileNewButton setShowsBorderOnlyWhileMouseInside:YES];
	
	// the help button
	[(NPBigButtonCell *)[self.helpButton cell] setInset:20.0];
	
    // create an attributed string to set the title of the new file button
	mainTitle = NSLocalizedString(@"Working with notes", @"Working with notes");
	descriptionTitle = [NSString stringWithFormat:NSLocalizedString(@"New to %@? Start here.", @"New to Notepad message"), [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"]];
	
	attributes = [NSDictionary dictionaryWithObject:[NSFont boldSystemFontOfSize:[NSFont systemFontSize]]
                                             forKey:NSFontAttributeName];
	
	attributedTitle = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\n", mainTitle]
                                                             attributes:attributes];
	
	attributes = [NSDictionary dictionaryWithObject:[NSFont systemFontOfSize:[NSFont systemFontSize]]
											 forKey:NSFontAttributeName];
	
	[attributedTitle appendAttributedString:[[NSAttributedString alloc]
											  initWithString:descriptionTitle
											  attributes:attributes]];
	
	[self.helpButton setAttributedTitle:attributedTitle];
	[self.helpButton setShowsBorderOnlyWhileMouseInside:YES];
    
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
	[self updateRecentsList];
	
}

#pragma mark - Window Delegate

- (void)windowWillClose:(NSNotification *)notification
{
    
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

@end
