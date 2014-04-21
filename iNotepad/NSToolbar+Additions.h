//
//  NSToolbar+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSToolbar class extension with some useful functions.
 */
@interface NSToolbar (Additions)

/*!
 Returns the toolbar item that has the passed identifier or nil if none found.
 */
- (NSToolbarItem *)itemForIdentifier:(NSString *)identifier;

/*!
 Returns the label of the selected toolbar item or nil if none selected.
 */
- (NSString *)selectedItemLabel;

@end
