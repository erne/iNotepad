//
//  NPPageController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPageController.h"
#import "NPNote+Additions.h"

@interface NPPageController ()

- (void)updateNavigationButton:(NSSegmentedControl *)navigationButton;

@end

@implementation NPPageController

@dynamic delegate;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

#pragma mark Public Methods
- (id)selectedItem{
    
    return self.arrangedObjects[self.selectedIndex];
    
}

- (BOOL)canSelectPrevious
{
    
    return (self.selectedIndex > 0);
    
}

- (BOOL)canSelectNext
{
    
    NSUInteger objectsCount = self.arrangedObjects.count;
    return ((objectsCount > 0) && (self.selectedIndex < objectsCount - 1));
    
}

- (void)setUpMenuForItem:(NSToolbarItem *)toolItem
{
    
	// we estabilish conventional tags
	// -3 = do nothing
	// -2 = back,
	// -1 = forward
	// >=0 = index
	
	NSSegmentedControl *navigationButton = (NSSegmentedControl *)[toolItem view];
	
	NSMenu *backwardMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Back", @"Back Title")];
	NSMenu *forwardMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Forward", @"Forward Title")];
	
	[backwardMenu setDelegate:self];
	[forwardMenu setDelegate:self];
	
	[navigationButton setMenu:backwardMenu forSegment:0];
	[navigationButton setMenu:forwardMenu forSegment:1];
	
	NSMenu *navigationMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Back/Forward", @"Back/Forward Title")];
	
	NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Back", @"Back Title")
												   action:@selector(navigate:)
											keyEquivalent:@""];
	[item setTag:-2];
	[item setTarget:self];
	[item setSubmenu:backwardMenu];
	
	[navigationMenu addItem:item];
	
	item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Forward", @"Forward Title")
									   action:@selector(navigate:)
								keyEquivalent:@""];
	[item setTag:-1];
	[item setTarget:self];
	[item setSubmenu:forwardMenu];
	
	[navigationMenu addItem:item];
	
	item = [[NSMenuItem alloc] initWithTitle:[navigationMenu title]
									   action:NULL
								keyEquivalent:@""];
	[item setSubmenu:navigationMenu];
	
	[toolItem setMenuFormRepresentation:item];
    
}

- (void)clearHistory:(id)sender
{
    
	// pick the selected item
	id historyItem = [self selectedItem];
	
	// delete all but restore current selection
    self.arrangedObjects = @[historyItem];
    
//	NSRange range = NSMakeRange(0, [history count]);
//	NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
//    
//	[self willChange:NSKeyValueChangeRemoval valuesAtIndexes:indexes forKey:@"history"];
//	[history removeAllObjects];
//	// this will trigger the change event, but we will ignore it because of the arrangingHistory lock
//	[self didChange:NSKeyValueChangeRemoval valuesAtIndexes:indexes forKey:@"history"];
//    
//    // add the picked item
//	[self addObject:historyItem];
//    // and release it
//    [historyItem release];
//	
//	arrangingHistory = NO;
	
}

#pragma mark interface handlers
- (NSInteger)numberOfItemsInHistoryMenu:(NSMenu *)menu
{
	
	return [self.arrangedObjects count] + 2;
	
}

- (void)updateItemInHistoryMenu:(NSMenuItem *)item atIndex:(NSInteger)index
{
	
	// used by menu delegate to show items
	if (index < [self.arrangedObjects count]) {
//		// standard navigation item
//		NSDictionary *historyItem = [[self arrangedObjects] objectAtIndex:index];
//		NSString *itemTitle = [historyItem objectForKey:@"itemName"];

        // got note objects in array
//        Note *note = (Note *)self.arrangedObjects[index];
//        NSString *itemTitle = note.noteTitle;
//		if (!itemTitle) {
//			itemTitle = kEmptyNoteName;
//		}
//        if (!note.managedObjectContext || [note.managedObjectContext.deletedObjects containsObject:note]) {
//            itemTitle = [itemTitle stringByAppendingString:NSLocalizedString(@" (deleted)", @"deleted note token")];
//            [item setTag:-3];
//        } else if ([note.trashFlag isEqualToNumber:[NSNumber numberWithBool:YES]]) {
//            [item setTag:-3];
//        } else {
//            [item setTag:index];
//        }

        // get the object 
        id objectItem = self.arrangedObjects[index];
        // init configuration vars
        BOOL itemAVailable = YES;
        NSString *itemTitle = [objectItem description];
        // ask the delegate
        if ([self.delegate respondsToSelector:@selector(itemAvailable:)]) {
            itemAVailable = [self.delegate itemAvailable:objectItem];
        }
        if ([self.delegate respondsToSelector:@selector(itemTitle:)]) {
            itemTitle = [self.delegate itemTitle:objectItem];
        }
       
        if (itemAVailable) {
            item.tag = index;
        } else {
            item.tag = -3;
        }
        
		[item setTitle:itemTitle];
        
		[item setState:(index == self.selectedIndex ? NSOnState : NSOffState)];
		[item setTarget:self];
        [item setAction:@selector(navigate:)];
        
	} else if (index == [self.arrangedObjects count] + 1) {
		// action item
		[item setTitle:NSLocalizedString(@"Clear History", @"Clear History Item")];
		[item setState:NSOffState];
		[item setTarget:self];
		[item setAction:@selector(clearHistory:)];
		[item setEnabled:[self.arrangedObjects count] > 1];
		//NSLog(@"Enabled: %@", [item isEnabled] ? @"YES" : @"NO");
	}
	
	
}

- (void)buildMenu:(NSMenu *)menu
{

    [menu removeAllItems];
    
    NSMenuItem *item;
    
    NSUInteger index = 0;
    for (id objectItem in self.arrangedObjects) {
        // init configuration vars
        BOOL itemAVailable = YES;
        NSString *itemTitle = [objectItem description];
        // ask the delegate
        if ([self.delegate respondsToSelector:@selector(itemAvailable:)]) {
            itemAVailable = [self.delegate itemAvailable:objectItem];
        }
        if ([self.delegate respondsToSelector:@selector(itemTitle:)]) {
            itemTitle = [self.delegate itemTitle:objectItem];
        }
        
        item = [[NSMenuItem alloc] init];
        
        if (itemAVailable) {
            item.tag = index;
        } else {
            item.tag = -3;
        }
        
		[item setTitle:itemTitle];
        
		[item setState:(index == self.selectedIndex ? NSOnState : NSOffState)];
		[item setTarget:self];
        [item setAction:@selector(navigate:)];
        
        [menu addItem:item];
        
        index++;

    }
    
    [menu addItem:[NSMenuItem separatorItem]];
    
    item = [[NSMenuItem alloc] init];
    
    // action item
    [item setTitle:NSLocalizedString(@"Clear History", @"Clear History Item")];
    [item setState:NSOffState];
    [item setTarget:self];
    [item setAction:@selector(clearHistory:)];
    [item setEnabled:[self.arrangedObjects count] > 1];
    //NSLog(@"Enabled: %@", [item isEnabled] ? @"YES" : @"NO");
    
    [menu addItem:item];

}

- (IBAction)navigate:(id)sender
{
	
//	lastIndex = [self selectionIndex];
	
	// we estabilish conventional tags
	// -3 = do nothing
	// -2 = back,
	// -1 = forward
	// >=0 = index
	NSInteger tag = -3;
	
	if ([sender isKindOfClass:[NSSegmentedControl class]]) {
		tag = [[sender cell] tagForSegment:[sender selectedSegment]];
	} else {
		tag = [sender tag];
	}
	
	if (tag == -2) {
		[self navigateBack:sender];
	} else if (tag == -1) {
		[self navigateForward:sender];
	} else if (tag >= 0) {
//        self.selectedIndex = tag;
		[self takeSelectedIndexFrom:@(tag)];
	}
	
}

#pragma mark item validation
- (BOOL)validateUserInterfaceItem:(id < NSValidatedUserInterfaceItem >)item
{
    
	// enable back and forward appropriately
	if ([item action] == @selector(navigate:)) {

        if (item.tag == -2) {
            return [self canSelectPrevious];
            
        } else if (item.tag == -1) {
            return [self canSelectNext];
            
        } else if (item.tag >= 0) {
            return YES;
            
		}
        
	}
	
	// enable Clear History appropriately
	if ([item action] == @selector(clearHistory:)) {
		return [self.arrangedObjects count] > 1;
	}
    
	return NO;
	
}

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    
	if ([[theItem itemIdentifier] isEqualToString:kHistoryToolIdentifier]) {
		NSSegmentedControl *navigationButton = (NSSegmentedControl *)[theItem view];
		[self updateNavigationButton:navigationButton];
	}
	
	return YES;
	
}

- (void)updateNavigationButton:(NSSegmentedControl *)navigationButton
{
	
	[navigationButton setEnabled:[self canSelectPrevious] forSegment:0];
	[navigationButton setEnabled:[self canSelectNext] forSegment:1];
    
}


#pragma mark menu delegate methods
- (NSInteger)numberOfItemsInMenu:(NSMenu *)menu
{
	
	// could use a NSMenu subclass here to better identify which is which
	// for now let's rely on the menu title
	
	// HandleHistory menu
	if ([[menu title] isEqualToString:NSLocalizedString(@"History", @"History Title")]) {
		return [self numberOfItemsInHistoryMenu:menu];
	}
	
	// Handle Back and Forward menus
	if ([[menu title] isEqualToString:NSLocalizedString(@"Back", @"Back Title")]) {
		return self.selectedIndex;
	}
	
	if ([[menu title] isEqualToString:NSLocalizedString(@"Forward", @"Forward Title")]) {
		return [self.arrangedObjects count] - self.selectedIndex - 1;
	}
	
	return 0;
    
}

- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel
{
	
	if (shouldCancel) {
		for (NSInteger i = [menu numberOfItems]; i >= index; i--) {
			[menu removeItemAtIndex:i];
		}
		return NO;
	}
	
	NSInteger historyIndex = 0;
    
	// HandleHistory menu
	if ([[menu title] isEqualToString:NSLocalizedString(@"History", @"History Title")]) {
		if (index == [self.arrangedObjects count]) {
			if (![item isSeparatorItem]) {
				// remove passed item and replace it with separator
				[menu removeItemAtIndex:index];
				[menu insertItem:[NSMenuItem separatorItem] atIndex:index];
			}
			return YES;
		} else if ([item isSeparatorItem]) {
			// remove passed separator and replace it with item
			[menu removeItemAtIndex:index];
			item = [[NSMenuItem alloc] init];
			[menu insertItem:item atIndex:index];
		}
		historyIndex = index;
	}
	
	// Handle Back and Forward menus
	if ([[menu title] isEqualToString:NSLocalizedString(@"Back", @"Back Title")]) {
		historyIndex = self.selectedIndex - index - 1;
	}
	
	if ([[menu title] isEqualToString:NSLocalizedString(@"Forward", @"Forward Title")]) {
		historyIndex = self.selectedIndex + index + 1;
	}
	
	[self updateItemInHistoryMenu:item atIndex:historyIndex];
	
	return YES;
	
}


@end
