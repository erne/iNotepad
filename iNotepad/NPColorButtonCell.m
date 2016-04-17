//
//  NPColorButtonCell.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 03-04-16.
//  Copyright © 2016 Ernesto Giannotta. All rights reserved.
//

#import "NPColorButtonCell.h"

@implementation NPColorButtonCell

- (void)awakeFromNib
{
    
    if (self.foregroundColor) {
        
        NSMutableAttributedString *colorTitle = [[NSMutableAttributedString alloc] initWithAttributedString:self.attributedTitle];
        
        NSRange titleRange = NSMakeRange(0, colorTitle.length);
        
        [colorTitle addAttribute:NSForegroundColorAttributeName
                           value:self.foregroundColor
                           range:titleRange];
        
        self.attributedTitle = colorTitle;
        
    }
    
}

@end
