//
//  NPFileWatcher.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 13-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFileWatcher.h"

@interface NPFileWatcher ()

@property FSEventStreamRef eventStream;
@property NSArray *URLsBeingWatched;

void fsevents_callback(ConstFSEventStreamRef streamRef,
                       void * userData,
                       size_t numEvents,
                       void * eventPaths,
                       const FSEventStreamEventFlags eventFlags[],
                       const FSEventStreamEventId eventIds[]);

@end

@implementation NPFileWatcher

- (void)watchURLs:(NSArray *)URLs
{
    
    if (self.eventStream) {
        FSEventStreamStop(self.eventStream);
        FSEventStreamInvalidate(self.eventStream);
        FSEventStreamRelease(self.eventStream);
        self.eventStream = nil;
    }
    
    self.URLsBeingWatched = URLs;
    
    NSMutableArray *watchedDirectories = [[NSMutableArray alloc] initWithCapacity:URLs.count];
    
//    NSFileManager *fileManager = [NSFileManager defaultManager];
    for (NSURL *URL in URLs) {
//        if ([URL startAccessingSecurityScopedResource]) {
        [watchedDirectories addObject:URL.path];
//        }
//        BOOL isDirectory;
//        NSString *path = URL.path;
//        if ([fileManager fileExistsAtPath:path isDirectory:&isDirectory]) {
//            if (!isDirectory || [[NSWorkspace sharedWorkspace] isFilePackageAtPath:path]) {
//                path = [path stringByDeletingLastPathComponent];
//            }
//            if (![watchedDirectories containsObject:path]) {
//                [watchedDirectories addObject:path];
//            }
//        }
    }
    
    if (watchedDirectories.count == 0) {
        return;
    }
    
	// create the context that will be associated to the stream. We pass a
	// pointer to the FSEventsListener instance as user data.
	FSEventStreamContext context = { 0, (__bridge void *)self, NULL, NULL, NULL };

    self.eventStream = FSEventStreamCreate(NULL,
                                           &fsevents_callback,
                                           &context,
                                           (__bridge CFArrayRef)watchedDirectories,
                                           kFSEventStreamEventIdSinceNow,
                                           (CFAbsoluteTime)0.3,
                                           kFSEventStreamCreateFlagWatchRoot);
    
    FSEventStreamScheduleWithRunLoop(self.eventStream,
                                     CFRunLoopGetCurrent(),
                                     kCFRunLoopDefaultMode);
    
    FSEventStreamStart(self.eventStream);
    
}

- (void)dealloc
{
    
    if (self.eventStream) {
        FSEventStreamStop(self.eventStream);
        FSEventStreamInvalidate(self.eventStream);
        FSEventStreamRelease(self.eventStream);
    }
    
    for (NSURL *URL in self.URLsBeingWatched) {
        [URL stopAccessingSecurityScopedResource];
    }
}

- (void)watchedItemChanged:(id)item
{
    
    [self.delegate itemChanged:item];
    
}

@end

void fsevents_callback(ConstFSEventStreamRef streamRef,
                       void * userData,
                       size_t numEvents,
                       void * eventPaths,
                       const FSEventStreamEventFlags eventFlags[],
                       const FSEventStreamEventId eventIds[])
{
    
    NPFileWatcher *watcher = (__bridge NPFileWatcher *)userData;
	size_t	i;
	char ** paths	= eventPaths;
	for (i = 0; i < numEvents; ++i)
	{
        if (eventFlags[i])
        {
            NSURL *affectedURL = [NSURL fileURLWithPath:[NSString stringWithFormat:@"%s", paths[i]]];
            
            if (eventFlags[i] & kFSEventStreamEventFlagNone) {
                NSLog(@"Event Flag None for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagMustScanSubDirs) {
                NSLog(@"Event Flag Must Scan Subs for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagUserDropped) {
                NSLog(@"Event Flag User Dropped for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagKernelDropped) {
                NSLog(@"Event Flag Kernel Dropped for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagEventIdsWrapped) {
                NSLog(@"Event Flag IDs Wrapped for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagHistoryDone) {
                NSLog(@"Event Flag History done for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagRootChanged) {
                NSLog(@"Event Flag Root Changed for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagMount) {
                NSLog(@"Event Mounted for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagUnmount) {
                NSLog(@"Event Unmounted for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagMount) {
                NSLog(@"Event Mounted for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemCreated) {
                NSLog(@"Event Item Created for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemRemoved) {
                NSLog(@"Event Item Removed for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemInodeMetaMod) {
                NSLog(@"Event Item Inode for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemRenamed) {
                NSLog(@"Event Item Renamed for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemModified) {
                NSLog(@"Event Item Modified for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemFinderInfoMod) {
                NSLog(@"Event Item Finder Info Modified for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemChangeOwner) {
                NSLog(@"Event Item Chenged Owner for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemXattrMod) {
                NSLog(@"Event Item Attributed Modified for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemIsFile) {
                NSLog(@"Event Item Is File for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemIsDir) {
                NSLog(@"Event Item Is Directory for URL: %@", affectedURL);
            }
            if (eventFlags[i] & kFSEventStreamEventFlagItemIsSymlink) {
                NSLog(@"Event Item Is SymLink for URL: %@", affectedURL);
            }

            if ([watcher.URLsBeingWatched containsObject:affectedURL]) {
                [watcher watchedItemChanged:affectedURL];
                break;
            }
            
        }
    }
    
    //
    //
    //
    //		if (eventFlags[i] & kFSEventStreamEventFlagItemIsFile)
    //		{
    //			NSString * newName = [NSString stringWithFormat:@"%s", paths[i]];
    //			if (eventFlags[i] & kFSEventStreamEventFlagItemRemoved)
    //			{
    //				// the file was permanently deleted
    //				[eventListener fileWasRemoved:newName];
    //			}
    //			else if (eventFlags[i] & kFSEventStreamEventFlagItemCreated)
    //			{
    //				// a file was copied here
    //				[eventListener fileWasAdded:newName];
    //			}
    //			else if (eventFlags[i] & kFSEventStreamEventFlagItemRenamed)
    //			{
    //				// this is a little bit tricky : when we move a file, it's a
    //				// "renamed" event which is sent. This applies for file that we
    //				// move, but also for files that are deleted (and moved to the
    //				// recycle bin)
    //				// And, each time a file is renamed, 2 events are sent. The
    //				// first with the original name of the file, the second with the
    //				// new name. This is why I need to do the following stuff !
    //				// Also, I'm assuming that both renamed events' id are
    //				// consecutives, e.g. if the old name has the event id X, the
    //				// new name has the event id X+1
    //				if ([eventListener fileForId:eventIds[i] - 1] == nil)
    //				{
    //					// it's the first of the 2 events, containing the old name.
    //					[eventListener addFile:newName
    //                                     forId:eventIds[i]];
    //				}
    //				else
    //				{
    //					// it's the second of the 2 events, containing the new name.
    //					// We need to check the folders to know if it's a renaming
    //					// or a move.
    //					NSString * newDir = [newName stringByDeletingLastPathComponent];
    //					NSString * oldName = [eventListener fileForId:eventIds[i] - 1];
    //					NSString * oldDir = [oldName stringByDeletingLastPathComponent];
    //					if ([oldDir isEqualToString:newDir])
    //					{
    //						// both directory are the same : file renamed
    //						[eventListener fileWasRenamed:oldName to:newName];
    //					}
    //					else
    //					{
    //						// directories are different, the file was moved
    //						[eventListener fileWasAdded:newName];
    //						[eventListener fileWasRemoved:oldName];
    //					}
    //					
    //					// finally, remove the file
    //					[eventListener removeFileForId:eventIds[i] - 1];
    //				}
    //			}
    //		}
    //	}
}
