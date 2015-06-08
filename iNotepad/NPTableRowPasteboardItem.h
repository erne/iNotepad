//
//  NPTableRowPasteboardItem.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 26-05-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPTableRowPasteboardItem : NSPasteboardItem

- (instancetype)initWithRowIndex:(NSUInteger)index;

@property (readwrite, nonatomic) NSUInteger rowIndex;

@end
