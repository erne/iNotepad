//
//  NPColorButtonCell.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 03-04-16.
//  Copyright © 2016 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPColorButtonCell : NSButtonCell

@property (nonatomic, strong) IBInspectable NSColor *foregroundColor;
@property (nonatomic, strong) IBInspectable NSColor *backgroundColor;

@end
