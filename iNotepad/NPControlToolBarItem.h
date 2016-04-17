//
//  NPControlToolBarItem.h
//  iNotepad
//
//  Created by Erne on 26-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

/*!
 NSToolbarItem subclass to handle a control in the toolbar.
 */
@interface NPControlToolBarItem : NSToolbarItem

extern NSString * const kIdentifier;
extern NSString * const klabel;
extern NSString * const kPaletteLabel;
extern NSString * const kAction;
extern NSString * const kView;

/*!
 Init method requiring a description dictionary
 */
- (id)initWithDescription:(NSDictionary *)itemDescription;

- (id)representedObject;
- (void)setRepresentedObject:(id)object;

@end
