//
//  NPBigButtonCell.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSButtonCell subclass to be used in buttons to allow a custom inset.
 */
@interface NPBigButtonCell : NSButtonCell

/*!
 The horizontal inset we want to apply to the button cell.
 */
@property (readwrite) CGFloat inset;

@end
