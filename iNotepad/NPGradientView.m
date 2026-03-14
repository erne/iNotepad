//
//  NPGradientView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPGradientView.h"

@interface NPGradientView ()



@end

@implementation NPGradientView

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
		[self setWelcomeString:nil];
		[self setBackgroundColor:[NSColor whiteColor]];
		[self setBorderColor:[NSColor darkGrayColor]];
		[self setStartingColor:[NSColor colorWithCalibratedWhite:0.90 alpha:1.0]];
		[self setEndingColor:[NSColor colorWithCalibratedWhite:0.10 alpha:1.0]];
		[self setGradientArea:NSMakeRect(0, 0, [self frame].size.width, [self frame].size.height / 2)];
		[self setAngle:90];
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect
{
	[super drawRect:dirtyRect];
	
    // Drawing code here.
    // white background by default
	[self.backgroundColor set];
	NSRectFill(dirtyRect);
    
	// a dividing line at bottom
	[self.borderColor set];
	[NSBezierPath strokeLineFromPoint:NSZeroPoint toPoint:NSMakePoint([self bounds].size.width, 0.00)];
	
	if (self.sourceImageView) {
		
		// get the rect of the source image
		NSRect sourceFrame = [self.sourceImageView frame];
		
		// calculate the gradient position relative to the source image
		NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:self.startingColor endingColor:self.endingColor];
		[gradient drawInRect:NSMakeRect(0, NSMinY(sourceFrame) - NSHeight(sourceFrame) + NSHeight(sourceFrame)/6, NSWidth([self frame]), NSHeight(sourceFrame)) angle:self.angle];
        
		// calculate the rect for the reflection
		NSRect reflexRect = [self.sourceImageView frame];
		// default image reflection at 3/4... if needed could be implemented a settable prop
		reflexRect.size.height = NSHeight(reflexRect)*0.75;
		reflexRect.origin.y = reflexRect.origin.y - reflexRect.size.height;
		// create the image of the reflection
		NSImage *reflex = [[NSImage alloc] initWithSize:reflexRect.size];
		
		// save the current graphics to use later
		[NSGraphicsContext saveGraphicsState];
		
		// flip the reflex before locking the focus on it
//		[reflex setFlipped:YES];
        
		// let's draw into the reflex
		[reflex lockFocusFlipped:YES];
		
		// create a gradient based on the inverse of the background gradient
		NSGradient *reflexGradient = [[NSGradient alloc] initWithStartingColor:[gradient interpolatedColorAtLocation:(0.75)]
                                                                    endingColor:[gradient interpolatedColorAtLocation:(0.0)]];
		
		// draw it in the reflex
		[reflexGradient drawInRect:NSMakeRect(0.0, 0.0, NSWidth(reflexRect), NSHeight(reflexRect)) angle:self.angle];
        
		// get the representation of the image in the view
		NSImageRep *image = [[self.sourceImageView image] bestRepresentationForRect:NSZeroRect
                                                                            context:nil
                                                                              hints:nil];
		if (image) {
			float x = 0, y = 0;
			NSSize imageSize = [image size];
			// if image size differs from the view size
			if (!NSEqualSizes(imageSize, sourceFrame.size)) {
				// figure out the size of the image diplayed in the view
				switch ([self.sourceImageView imageScaling]) {
					case NSImageScaleProportionallyDown:
						// image size will be changed only if bigger than view
						if (imageSize.width > sourceFrame.size.width || imageSize.height > sourceFrame.size.height) {
							float scale;
							scale = fmin(1/(imageSize.width/sourceFrame.size.width), 1/(imageSize.height/sourceFrame.size.height)) ;
							imageSize = NSMakeSize(imageSize.width*scale, imageSize.height*scale);
							//[image setSize:imageSize];  //sourceFrame.size];
						}
						break;
					case NSImageScaleProportionallyUpOrDown:
					{
						// image size will be changed to fit the view proportionally
						float scale;
						scale = fmin(1/(imageSize.width/sourceFrame.size.width), 1/(imageSize.height/sourceFrame.size.height)) ;
						imageSize = NSMakeSize(imageSize.width*scale, imageSize.height*scale);
						//[image setSize:imageSize];  //sourceFrame.size];
					}
						break;
					case NSImageScaleAxesIndependently:
						// image size will be changed to fit the view
						imageSize = NSMakeSize(imageSize.width*1/(imageSize.width/sourceFrame.size.width), imageSize.height*1/(imageSize.height/sourceFrame.size.height));
						//[image setSize:imageSize];  //sourceFrame.size];
						break;
					default:
						break;
				}
				
			}
			
			// figure out where the image will be diplayed in the view
			switch ([self.sourceImageView imageAlignment]) {
				case NSImageAlignCenter:
					x = fmax(0, (sourceFrame.size.width - imageSize.width)/2);
					y = fmax(0, (sourceFrame.size.height - imageSize.height)/2);
					break;
				case NSImageAlignTop:
					x = fmax(0, (sourceFrame.size.width - imageSize.width)/2);
					y = (sourceFrame.size.height - imageSize.height);
					break;
				case NSImageAlignTopLeft:
					break;
				case NSImageAlignTopRight:
					x = (sourceFrame.size.width - imageSize.width);
					y = (sourceFrame.size.height - imageSize.height);
					break;
				case NSImageAlignLeft:
					x = 0;
					y = fmax(0, (sourceFrame.size.height - imageSize.height)/2);
					break;
				case NSImageAlignBottom:
					x = fmax(0, (sourceFrame.size.width - imageSize.width)/2);
					y = 0;
					break;
				case NSImageAlignBottomLeft:
					x = 0;
					y = 0;
					break;
				case NSImageAlignBottomRight:
					x = (sourceFrame.size.width - imageSize.width);
					y = 0;
					break;
				case NSImageAlignRight:
					x = (sourceFrame.size.width - imageSize.width);
					y = 0;
					break;
				default:
					break;
			}
			
			// composite it with the reflex
			[image drawInRect:NSMakeRect(x, y, imageSize.width, imageSize.height)
					 fromRect:NSZeroRect
                    operation:NSCompositingOperationSourceIn
					 fraction:1.0
			   respectFlipped:NO
						hints:nil];
			
		}
        
		// unlock the image focus
		[reflex unlockFocus];
		
		// restore the original context
		[NSGraphicsContext restoreGraphicsState];
        
		//  finally draw the reflex in the view
		[reflex drawInRect:reflexRect
				  fromRect:NSZeroRect
                 operation:NSCompositingOperationSourceOver
				  fraction:0.85];
        
		if (self.welcomeString) {
			// got a string to draw beneath the image
            // we draw it with bold system font at 30 size, a property for custom font and size could be implemented
			NSDictionary *textAttributes = [NSDictionary dictionaryWithObjectsAndKeys: [NSFont boldSystemFontOfSize:30], NSFontAttributeName, nil];
			
			NSSize stringSize = [self.welcomeString sizeWithAttributes:textAttributes];
			
			// try center the string under the image
			NSRect stringRect = NSMakeRect(NSMinX(sourceFrame) + NSWidth(sourceFrame)/2 - stringSize.width/2, NSMinY(sourceFrame) - stringSize.height, stringSize.width, stringSize.height);
			
			if (NSMinX(stringRect) < 0) {
				// make sure the initial part of string will be visible
				stringRect.origin.x = 20;
			}
			
			// save the current graphics to use later
			[NSGraphicsContext saveGraphicsState];
            
			NSImage *stringImage = [[NSImage alloc] initWithSize:stringRect.size];
			
			[stringImage lockFocus];
            
			[self.welcomeString drawInRect:NSMakeRect(0.0, 0.0, NSWidth(stringRect), NSHeight(stringRect)) withAttributes:textAttributes];
			
            [[NSGraphicsContext currentContext] setCompositingOperation:NSCompositingOperationSourceIn];
            
			// create a gradient based on the inverse of the background gradient
			NSGradient *stringGradient = [[NSGradient alloc] initWithStartingColor:[NSColor colorWithCalibratedWhite:0.05 alpha:1.0]
																		endingColor:[NSColor colorWithCalibratedWhite:0.25 alpha:0.40]];
			
			[stringGradient drawInRect:NSMakeRect(0.0, 0.0, NSWidth(stringRect), NSHeight(stringRect)) angle:self.angle];
			
			[stringImage unlockFocus];
			
			[NSGraphicsContext restoreGraphicsState];
			
            // set a shadow for the text image we're about to draw
			NSShadow *theShadow =[[NSShadow alloc] init];
			[theShadow setShadowOffset:NSMakeSize(0.0, -2.0)];
			[theShadow setShadowBlurRadius:2.0];
			
			[theShadow setShadowColor:[[NSColor blackColor] colorWithAlphaComponent:0.4]];
			
			[NSGraphicsContext saveGraphicsState];
            
			[theShadow set];
			
			//  finally draw the string image in the view
			[stringImage drawInRect:stringRect
                           fromRect:NSZeroRect
                          operation:NSCompositingOperationSourceOver
                           fraction:0.95];
			
			[NSGraphicsContext restoreGraphicsState];
			
			if (self.commentString) {
                // got a comment string to be drawn beneath the main string
                // we draw it with system font at system size, a property for custom font and size could be implemented
				NSDictionary *versionAttributes = [NSDictionary dictionaryWithObjectsAndKeys:
                                                   [NSFont systemFontOfSize:[NSFont systemFontSize]], NSFontAttributeName,
                                                   [NSColor darkGrayColor], NSForegroundColorAttributeName, nil];
                // draw it centered beneath the main string
				NSSize versionSize = [self.commentString sizeWithAttributes:versionAttributes];
				NSRect versionRect = NSMakeRect(NSMinX(stringRect) + NSWidth(stringRect)/2 - versionSize.width/2, NSMinY(stringRect) - versionSize.height, versionSize.width, versionSize.height);
				
				[self.commentString drawInRect:versionRect withAttributes:versionAttributes];
			}
			
		}
        
	} else {
		// no image set, just draw the gradient
		if (self.endingColor != nil && ![self.startingColor isEqual:self.endingColor]) {
            // Fill view with a top-down gradient
			// from startingColor to endingColor
			NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:self.startingColor endingColor:self.endingColor] ;
			[gradient drawInRect:[self gradientArea] angle:self.angle];
		}
		
	}
	
}

@end
