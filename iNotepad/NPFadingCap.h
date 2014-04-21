//
//  NPFadingCap.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSView subclass used to draw an alpha gradient that when applied over another view will result in a fading image effect.
 */
@interface NPFadingCap : NSView

/*!
 Flag indicating if the fading zone is at the bottom of the underlying view.
 */
@property BOOL bottomCap;

@end
