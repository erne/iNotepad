//
//  NPBackgroundColorView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-11-20.
//  Copyright © 2020 Ernesto Giannotta. All rights reserved.
//

#import "NPBackgroundColorView.h"

@implementation NPBackgroundColorView

- (instancetype)initWithBackgroundColor:(NSColor *)backgroundColor {
    if (self = [super init]) {
        self.backgroundColor = backgroundColor;
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
    if (self.backgroundColor) {
        // Fill view with a standard background color
        [self.backgroundColor set];
        NSRectFillUsingOperation(self.bounds, NSCompositingOperationSourceOver);
    }
}

@end
