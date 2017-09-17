//
//  NSToolbar+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NSToolbar+Additions.h"

@implementation NSToolbar (Additions)

- (NSToolbarItem *)itemForIdentifier:(NSString *)identifier
{
	
	for (NSToolbarItem *item in [self items]) {
		if ([[item itemIdentifier] isEqualToString:identifier]) {
			return item;
		}
	}
	
	return nil;
	
}

- (NSString *)selectedItemLabel
{
    
	return [[self itemForIdentifier:[self selectedItemIdentifier]] label];
	
}

- (NSUInteger)indexForIdentifier:(NSString *)identifier
{
    
    NSArray *toolbarItems = self.items;
    NSUInteger index = [toolbarItems indexOfObjectPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
        NSToolbarItem *item = (NSToolbarItem *)obj;
        if ([item.itemIdentifier isEqualToString:identifier]) {
            *stop = YES;
            return YES;
        }
        return NO;
    }];
    
    return index;
    
}

- (void)removeItemWithIdentifier:(NSString *)identifier
{
    
    NSUInteger index = [self indexForIdentifier:identifier];
    if (index != NSNotFound) {
        [self removeItemAtIndex:index];
    }
    
}

- (void)refresh
{
    NSToolbarSizeMode aSize = self.sizeMode;
    NSToolbarSizeMode bSize = (aSize == NSToolbarSizeModeRegular ? NSToolbarSizeModeSmall : NSToolbarSizeModeRegular);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.sizeMode = bSize;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.sizeMode = aSize;
        });
    });
}

@end
