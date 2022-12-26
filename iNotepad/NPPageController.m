//
//  NPPageController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPageController.h"
#import "NPNote+Additions.h"
#import "NPUnderpageView.h"

@interface NPPageController ()

/*!
 Private method that will properly enable the passed segmented control.
 */
- (void)updateNavigationButton:(NSSegmentedControl *)navigationButton;

@end

@implementation NPPageController

@dynamic delegate;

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
	
    // assuming an NSSegmentedControl toolbar item is being passed
    NSAssert([[toolItem view] isKindOfClass:[NSSegmentedControl class]], @"Only NSToolbarItem containing NSSegmentedControl allowed for the setUpMenuForItem: method of NPPageController class.");
    
    // cast the proper segmented control
	NSSegmentedControl *navigationButton = (NSSegmentedControl *)[toolItem view];

    
    // Separated segment style is OS 10 + only
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_9) {
//        NSSize minSize = toolItem.minSize;
//        minSize.width += 4;
//        [toolItem setMinSize:minSize];
        [navigationButton setSegmentStyle:NSSegmentStyleSeparated];
    }

    // create two menus for Back and Forward navigation
	NSMenu *backwardMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Back", @"Back Title")];
	NSMenu *forwardMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Forward", @"Forward Title")];
	
    // set us as delegate of these menus, they'll be created on the fly by delegate methods
	[backwardMenu setDelegate:self];
	[forwardMenu setDelegate:self];
	
    // add the menus to the segmented control elements
	[navigationButton setMenu:backwardMenu forSegment:0];
	[navigationButton setMenu:forwardMenu forSegment:1];
	
    // create a navigation menu to be used by the toolbar item
	NSMenu *navigationMenu = [[NSMenu alloc] initWithTitle:NSLocalizedString(@"Back/Forward", @"Back/Forward Title")];
	
    // create the Back item
	NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Back", @"Back Title")
												   action:@selector(navigate:)
											keyEquivalent:@""];
	[item setTag:-2];
//	[item setTarget:self];

    // attach to it the backward submenu
	[item setSubmenu:backwardMenu];
	
    // add it to the navigation menu
	[navigationMenu addItem:item];
	
    // create the Forward item
	item = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Forward", @"Forward Title")
									   action:@selector(navigate:)
								keyEquivalent:@""];
	[item setTag:-1];
//	[item setTarget:self];

    // attach to it the forward submenu
    [item setSubmenu:forwardMenu];
	
    // add it to the navigation menu
	[navigationMenu addItem:item];
	
    // create an item menu to be used by the toolbar item
	item = [[NSMenuItem alloc] initWithTitle:[navigationMenu title]
									   action:NULL
								keyEquivalent:@""];
    // attach to it the navigation submenu
	[item setSubmenu:navigationMenu];
	
    // set the toolbar item menu representation
	[toolItem setMenuFormRepresentation:item];
    
}

- (void)clearHistory:(id)sender
{
    
	// pick the selected item
	id historyItem = [self selectedItem];
	
    if (historyItem) {
        // delete all but restore current selection
        self.arrangedObjects = @[historyItem];
    } else {
        // no selection, just nil the array
        self.arrangedObjects = @[];
    }
	
}

- (void)setUnderpageVibrancyState:(NSVisualEffectState)state
{
    
    NPUnderpageView *underpageView = (NPUnderpageView *)self.view;
    underpageView.vibrancyState = state;
    
}

#pragma mark interface handlers
- (NSInteger)numberOfItemsInHistoryMenu:(NSMenu *)menu
{
	
	// add 2 to the count of the objects managed by the page controller, one for a separator and another for the Clear menu item
    return [self.arrangedObjects count] + 2;
	
}

#pragma mark Private Methods

- (void)updateItemInHistoryMenu:(NSMenuItem *)item atIndex:(NSInteger)index
{
	
	// used by menu delegate to show items
	if (index < [self.arrangedObjects count]) {
        // navigation action item
        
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
            // tag the menu item with its index position
            item.tag = index;
        } else {
            // no action tag
            item.tag = -3;
            // note not available, mark it as deleted
            itemTitle = [itemTitle stringByAppendingString:NSLocalizedString(@" (deleted)", @"Deleted Note Token")];
        }
        
        // set the title for the menu item
		[item setTitle:itemTitle];
        
        // set the checkmark
        [item setState:(index == self.selectedIndex ? NSControlStateValueOn : NSControlStateValueOff)];
//        // set the target to self
//		[item setTarget:self];
        // set the navigation action
        [item setAction:@selector(navigate:)];
        
	} else if (index == [self.arrangedObjects count] + 1) {
		// Clear History action item
		[item setTitle:NSLocalizedString(@"Clear History", @"Clear History Item")];
        // clear the checkmark
        [item setState:NSControlStateValueOff];
//        // set the target to self
//		[item setTarget:self];
        // set the clear history action
		[item setAction:@selector(clearHistory:)];
        // enable it if we have objects to clear
		[item setEnabled:[self.arrangedObjects count] > 1];
	}
	
	
}

- (void)buildMenu:(NSMenu *)menu
{

    // start with an empty menu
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
        
        // create a menu item
        item = [[NSMenuItem alloc] init];
        
        if (itemAVailable) {
            // tag the menu item with its index position
           item.tag = index;
        } else {
            // no action tag
            item.tag = -3;
        }
        
        // set the title for the menu item
		[item setTitle:itemTitle];
        
        // set the checkmark
        [item setState:(index == self.selectedIndex ? NSControlStateValueOn : NSControlStateValueOff)];
//        // set the target to self
//		[item setTarget:self];
        // set the navigation action
        [item setAction:@selector(navigate:)];
        
        // add the item to the menu
        [menu addItem:item];
        
        // increment the index
        index++;

    }
    
    // add a separator
    [menu addItem:[NSMenuItem separatorItem]];
    
    // create a menu item
    item = [[NSMenuItem alloc] init];
    
    // Clear History action item
    [item setTitle:NSLocalizedString(@"Clear History", @"Clear History Item")];
    // clear the checkmark
    [item setState:NSControlStateValueOff];
//    // set the target to self
//    [item setTarget:self];
    // set the clear history action
    [item setAction:@selector(clearHistory:)];
    // enable it if we have objects to clear
    [item setEnabled:[self.arrangedObjects count] > 1];
    
    // add the item to the menu
    [menu addItem:item];

}

- (IBAction)navigate:(id)sender
{
	
	// we estabilish conventional tags
	// -3 = do nothing
	// -2 = back,
	// -1 = forward
	// >=0 = index
    
    // init tag to no action
	NSInteger tag = -3;
	
	if ([sender isKindOfClass:[NSSegmentedControl class]]) {
        // get the tag from the segment
		tag = [[sender cell] tagForSegment:[sender selectedSegment]];
	} else {
        // get the tag from the sender
		tag = [sender tag];
	}
	
	if (tag == -2) {
		[self navigateBack:sender];
	} else if (tag == -1) {
		[self navigateForward:sender];
	} else if (tag >= 0) {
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
        // back menu will hold as many items as the index currently selected
		return self.selectedIndex;
	}
	
	if ([[menu title] isEqualToString:NSLocalizedString(@"Forward", @"Forward Title")]) {
        // forward menu will hold as many items as the total items count minus the index currently selected minus 1
		return [self.arrangedObjects count] - self.selectedIndex - 1;
	}
	
	return 0;
    
}

- (BOOL)menu:(NSMenu *)menu
  updateItem:(NSMenuItem *)item
     atIndex:(NSInteger)index
shouldCancel:(BOOL)shouldCancel
{
	
    // we actually build the menu here!
    
	if (shouldCancel) {
        // remove all items eventually present after the passed index, starting from bottom
		for (NSInteger i = [menu numberOfItems]; i >= index; i--) {
			[menu removeItemAtIndex:i];
		}
        // bail out
		return NO;
	}
	
    // init an integer to keep track of proper index in our arranged objects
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
        // history menu index corresponds to our objects index
		historyIndex = index;
	}
	
	// Handle Back and Forward menus
	else if ([[menu title] isEqualToString:NSLocalizedString(@"Back", @"Back Title")]) {
        // back menu index plus 1 must be subtracted from the selected index
		historyIndex = self.selectedIndex - (index + 1);
	}
	
	else if ([[menu title] isEqualToString:NSLocalizedString(@"Forward", @"Forward Title")]) {
		// forward menu index plus 1 must be added to the selected index
        historyIndex = self.selectedIndex + (index + 1);
	}
	
	[self updateItemInHistoryMenu:item atIndex:historyIndex];
	
	return YES;
	
}


@end
