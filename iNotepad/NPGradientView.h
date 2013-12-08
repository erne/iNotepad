//
//  NPGradientView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPGradientView : NSView

@property (weak) IBOutlet NSImageView *sourceImageView;

@property (strong, nonatomic) NSColor *backgroundColor;
@property (strong, nonatomic) NSColor *startingColor;
@property (strong, nonatomic) NSColor *endingColor;
@property (strong, nonatomic) NSColor *borderColor;
@property (nonatomic) NSRect gradientArea;
@property (nonatomic)  NSInteger angle;
@property (strong, nonatomic) NSString *welcomeString;
@property (strong, nonatomic) NSString *commentString;

@end
