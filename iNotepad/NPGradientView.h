//
//  NPGradientView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSImageView subclass that draws a gradient background reflecting the image over it and some gradient text.
 */
@interface NPGradientView : NSView

/*!
 The view containing the image being reflected.
 */
@property (weak) IBOutlet NSImageView *sourceImageView;

/*!
 The background color of the view
 */
@property (strong, nonatomic) NSColor *backgroundColor;

/*!
 The starting color of the gradient.
 */
@property (strong, nonatomic) NSColor *startingColor;

/*!
 The ending color of the gradient.
 */
@property (strong, nonatomic) NSColor *endingColor;

/*!
 The color of the line drawn at the bottom of the view.
 */
@property (strong, nonatomic) NSColor *borderColor;

/*!
 The rectangle into which the gradient will be drawn.
 */
@property (nonatomic) NSRect gradientArea;

/*!
 The angle of the gradient.
 */
@property (nonatomic)  NSInteger angle;

/*!
 The message string drawn over the gradient.
 */
@property (strong, nonatomic) NSString *welcomeString;

/*!
 A comment string drawn below the message string.
 */
@property (strong, nonatomic) NSString *commentString;

@end
