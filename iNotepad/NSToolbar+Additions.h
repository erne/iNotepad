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

/*!
 Returns the index of the toolbar item with the passed identifier, returns NSNotFound if no item in the toolbar matches the identifier.
 */
- (NSUInteger)indexForIdentifier:(NSString *)identifier;

/*!
 Removes from the toolbar the toolbar item with the passed identifier, if any.
 */
- (void)removeItemWithIdentifier:(NSString *)identifier;

/*!
 Dirty hack to refresh items.
 */
- (void)refresh;

@end
