//
//  NSToolbar+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NSToolbar (Additions)

- (NSToolbarItem *)itemForIdentifier:(NSString *)identifier;
- (NSString *)selectedItemLabel;

@end
