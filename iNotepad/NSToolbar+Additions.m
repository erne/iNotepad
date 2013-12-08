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

@end
