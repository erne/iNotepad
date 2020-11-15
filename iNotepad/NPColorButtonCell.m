//
//  NPColorButtonCell.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 03-04-16.
//  Copyright © 2016 Ernesto Giannotta. All rights reserved.
//

#import "NPColorButtonCell.h"

@implementation NPColorButtonCell

@dynamic backgroundColor;

- (void)awakeFromNib
{
    
    NSMutableDictionary *attributes = [NSMutableDictionary dictionary];
    
    attributes[NSForegroundColorAttributeName] = self.foregroundColor;
    attributes[NSBackgroundColorAttributeName] = self.backgroundColor;
    
    if (attributes.count > 0) {
        NSMutableAttributedString *colorTitle = [[NSMutableAttributedString alloc] initWithAttributedString:self.attributedTitle];
        
        NSRange range = NSMakeRange(0, colorTitle.length);
        
        [colorTitle addAttributes:attributes range:range];

        self.attributedTitle = colorTitle;

    }

}

@end
