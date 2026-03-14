//
//  NPSubtitledTableCellView.m
//  iNotepad
//
//  Created by Erne on 07-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPSubtitledTableCellView.h"

@interface NPSubtitledTableCellView ()

@property NSTextField *subtitleField;
@property NSColor *subtitleTextColor;

@end

@implementation NPSubtitledTableCellView

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    NSArray *subViews = self.subviews;
    
    for (NSView *view in subViews) {
        if ([view isKindOfClass:[NSTextField class]] && view.tag == 800) {
            // find hidden button subviews and add them to the set
            self.subtitleField = (NSTextField *)view;
            self.subtitleTextColor = self.subtitleField.textColor;
            break;
        }
    }
   
}

- (void)setBackgroundStyle:(NSBackgroundStyle)backgroundStyle
{
    [super setBackgroundStyle:backgroundStyle];
    if (backgroundStyle == NSBackgroundStyleEmphasized) {
        self.subtitleField.textColor = [NSColor colorWithCalibratedWhite:0.90 alpha:1.0];
    } else {
        self.subtitleField.textColor = self.subtitleTextColor;
    }
}

@end
