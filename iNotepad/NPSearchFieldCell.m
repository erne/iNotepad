//
//  NPSearchFieldCell.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 21-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPSearchFieldCell.h"

@implementation NPSearchFieldCell

- (NSText *)setUpFieldEditorAttributes:(NSText *)textObj
{
    
    NSTextView *textView = (NSTextView *)[super setUpFieldEditorAttributes:textObj];
    
    // don't want any substitution in search field
    [textView setAutomaticTextReplacementEnabled:NO];
    // don't want any spelling check in search field
    [textView setAutomaticSpellingCorrectionEnabled:NO];
    
    return textView;
    
}

@end
