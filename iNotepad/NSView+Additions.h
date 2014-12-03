//
//  NSView+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 21-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSToolbar class extension with some useful functions.
 */
@interface NSView (Additions)

/*!
 Return YES if the receiver has the first responder status.
 */
- (BOOL)isFirstResponder;

- (instancetype)insertVibrancyViewBlendingMode:(NSVisualEffectBlendingMode)mode;

@end
