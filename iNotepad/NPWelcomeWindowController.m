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

@property (strong, nonatomic) UKKQueue *kQueue;
//@property (strong, nonatomic) NPFileWatcher *fileWatcher;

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
//        self.fileWatcher = [[NPFileWatcher alloc] init];
//        self.fileWatcher.delegate = self;

    }
    return self;
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
	// center the window
	[[self window] center];

    [self.gradientView setStartingColor:[NSColor colorWithCalibratedWhite:1.00 alpha:0.0]];
	[self.gradientView setEndingColor:[NSColor colorWithCalibratedWhite:0.75 alpha:0.6]];
	[self.gradientView setWelcomeString:[NSString stringWithFormat:NSLocalizedString(@"Welcome to %@", @"Welcome message"), [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"]]];
	[self.gradientView setCommentString:[NSString stringWithFormat:NSLocalizedString(@"Version %@", "Version"),
									[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]]];
	[self.gradientView setNeedsDisplay:YES];
    
	// the new file button
	[(NPBigButtonCell *)[self.fileNewButton cell] setInset:20.0];
	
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
    
	[self updateRecentsList];
    
}

- (void)updateRecentsList
{
    
    NSArray *recentsArray = [[NSDocumentController sharedDocumentController] recentDocumentURLs];
	
	NSMutableArray *tempArray = [[NSMutableArray alloc] initWithCapacity:[recentsArray count]];
	
	NSFileManager *fileManager = [[NSFileManager alloc] init];
	
	[self.kQueue removeAllPaths];
    
//    [self.fileWatcher watchURLs:recentsArray];

    NSDate *modificationDate = nil;
	for (NSURL *fileURL in recentsArray) {
		
		if ([fileManager fileExistsAtPath:[fileURL path]]) {
			
			[self.kQueue addPath:[fileURL path]];
			
			NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:[fileURL path] error:NULL];
			if (fileAttributes) {
				modificationDate = fileAttributes[NSFileModificationDate];
			} else {
				modificationDate = (id)[NSNull null];
			}
			
            NSString *filePath = [NPGlobalConstants stringByAbbreviatingWithTildeInPath:fileURL.path];
			[tempArray addObject:@{@"URL" : fileURL,
                                   @"name" : [fileManager displayNameAtPath:[fileURL path]],
                                   @"where" : [filePath stringByDeletingLastPathComponent],
                                   @"icon" : [[NSWorkspace sharedWorkspace] iconForFile:[fileURL path]],
                                   @"when" : modificationDate}];
			
		}
		
	}
    
    [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self
                                                           selector:@selector(fileChanged:)
                                                               name:UKFileWatcherRenameNotification
                                                             object:nil];
    
    [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self
                                                           selector:@selector(fileChanged:)
                                                               name:UKFileWatcherDeleteNotification
                                                             object:nil];
    
    [self.recentsArrayController setContent:tempArray];
   
}

- (void)openSelectedNoteFiles:(NSArray *)selectedDocuments
{
	
//	NSError *error = nil;
	for (NSDictionary *recentDictionary in selectedDocuments) {
		
		NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
        [[NSDocumentController sharedDocumentController] openDocumentWithContentsOfURL:documentURL
                                                                               display:YES
                                                                     completionHandler:^(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error) {
//                                                                         if (error) {
//                                                                             NSRunAlertPanel(NSLocalizedString(@"Can't open this notes file.", @"Can't open file"), [error localizedFailureReason], NSLocalizedString(@"OK", @"OK"), nil, nil);
////                                                                         } else {
////                                                                             [self close];
//                                                                         }
                                                                     }];
//		[[NSDocumentController sharedDocumentController] openDocumentWithContentsOfURL:documentURL display:YES error:&error];
//		
//		if (error) {
//			break;
//		}
		
	}
	
//	if (error) {
//		NSRunAlertPanel(NSLocalizedString(@"Can't open this notes file.", @"Can't open file"), [error localizedFailureReason], NSLocalizedString(@"OK", @"OK"), nil, nil);
//	}
	
//    [self close];
    
}

- (void)showRecentNote:(NSDictionary *)recentDictionary
{
    
    NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
	[[NSWorkspace sharedWorkspace] selectFile:[documentURL path] inFileViewerRootedAtPath:nil];

}

- (void)removeRecentNote:(NSDictionary *)recentDictionary
{

	NSURL *documentURL = [recentDictionary objectForKey:@"URL"];
	[[NSDocumentController sharedDocumentController] forgetRecentDocumentURL:documentURL];
	[self updateRecentsList];
    
}

#pragma mark - NPFileWatcherDelegate

- (void) fileChanged:(NSNotification *)notification
{
    
	//NSLog(@"%@", notification);
	[self updateRecentsList];
	
}

#pragma mark - Window Delegate

- (void)windowWillClose:(NSNotification *)notification
{
    
    [self.delegate controllerWillCloseWindow:self];
    
}

//#pragma mark - NPFileWatcherDelegate
//
//- (void)itemChanged:(id)item
//{
//    
//    [self updateRecentsList];
//    
//}

#pragma mark Actions

- (IBAction)showRecent:(id)sender {
    
    NSInteger clickedRow = [self.RecentsTableView rowForView:sender];
    NSDictionary *recentDictionary = [[self.recentsArrayController arrangedObjects] objectAtIndex:clickedRow];
    [self showRecentNote:recentDictionary];
    
}

- (IBAction)removeRecent:(id)sender {
	
    NSInteger clickedRow = [self.RecentsTableView rowForView:sender];
    NSDictionary *recentDictionary = [[self.recentsArrayController arrangedObjects] objectAtIndex:clickedRow];
    [self removeRecentNote:recentDictionary];
	
}

- (IBAction)openSelection:(id)sender
{

    [self openSelectedNoteFiles:[self.recentsArrayController selectedObjects]];

}

@end
