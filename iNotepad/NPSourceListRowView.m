//
//  NPSourceListRowView.m
//  iNotepad
//
//  Created by Erne on 31-12-18.
//  Copyright © 2018 Ernesto Giannotta. All rights reserved.
//

#import "NPSourceListRowView.h"

@implementation NPSourceListRowView

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    
    if (self.numberOfColumns > 0) {
        if ([[self viewAtColumn:0] isKindOfClass:NSTableCellView.class]) {
            NSTableCellView *view = (NSTableCellView *)[self viewAtColumn:0];
            NSFont *font = view.textField.font;
            if (font) {
                NSFontTraitMask trait = selected ?  NSBoldFontMask : NSUnboldFontMask;
                view.textField.font = [NSFontManager.sharedFontManager convertFont:font toHaveTrait:trait];
            }
            [view setNeedsLayout:YES];
        }
        
    }
    
}

@end
