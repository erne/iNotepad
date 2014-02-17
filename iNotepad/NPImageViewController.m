//
//  NPImageViewController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPImageViewController.h"

@interface NPImageViewController ()

//@property (strong, nonatomic) NSImage *image;
@property (strong, nonatomic) NSDictionary *contextInfo;
@property (strong, nonatomic) NSPopover *popover;
@property BOOL cancel;
@property NSUInteger degrees;
@property BOOL flippedHorizontal;
@property BOOL flippedVertical;
@property CGFloat zoomFactor;
@property (strong, nonatomic) NSUndoManager *undoManager;

@end

@implementation NPImageViewController

- (NSString *)nibName
{
    
    return @"NPImageView";
    
}

- (void)dealloc
{
    
    // kill the delegate
    self.delegate = nil;
    
}

- (void)keyDown:(NSEvent *)theEvent
{
    
    NSInteger keyCode = theEvent.keyCode;
    
    if (keyCode == 36 || keyCode == 76 || keyCode == 49) {
        [self.okButton performClick:self];
        return;
    }
    
    [super keyDown:theEvent];
    
}

- (void)loadView
{
    
    [super loadView];
    
    [self.actionButton sendActionOn:NSLeftMouseDownMask];
    
    self.undoManager = [[NSUndoManager alloc] init];
    
//    [self.imageView setValue:@(YES) forKey:@"showsCheckerboard"];
    
    [[IKImageEditPanel sharedImageEditPanel] setHidesOnDeactivate:YES];
    
//    [self.undoManager disableUndoRegistration];
    
}

#pragma mark - Popover delegate

- (void)popoverDidClose:(NSNotification *)notification
{
    
    self.popover = nil;
    
    BOOL edited = NO;
    
    IKImageEditPanel *editPanel = [IKImageEditPanel sharedImageEditPanel];
    if ([editPanel isVisible]) {
        if (editPanel.undoManager.canUndo) {
            edited = YES;
        }
        [editPanel close];
    }
    
    if (!edited) {
        edited = (self.undoManager.canUndo || (self.zoomFactor != self.imageView.zoomFactor));
    }
    
    if (!self.cancel && edited) {
        
        CGImageRef imageRef = self.imageView.image;
        // retain the image to balance with later release
        CGImageRetain(imageRef);
        
        if (imageRef) {
            
            // the size of image after rotation
            NSSize newSize = self.imageView.imageSize;
            // the actual size of the image
            NSSize originalSize = NSMakeSize(CGImageGetWidth(imageRef), CGImageGetHeight(imageRef));

            if (self.degrees > 0 || self.flippedHorizontal || self.flippedVertical) {
                
                CGColorSpaceRef colorSpace = CGColorSpaceCreateWithName(kCGColorSpaceGenericRGB);
                CGContextRef context = CGBitmapContextCreate(NULL,
                                                             newSize.width, newSize.height, 8, 0, colorSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
                
                CGColorSpaceRelease(colorSpace);
                
                if (self.degrees > 0) {
                    CGFloat rotation = 0.0, XTranslate = 0.0, YTranslate = 0.0;
                    
                    rotation = (self.degrees / 180.0) * M_PI;
                    
                    switch (self.degrees) {
                        case 90:
                            YTranslate = newSize.height;
                            break;
                            
                        case 180:
                            XTranslate = newSize.width;
                            YTranslate = newSize.height;
                            
                            break;
                            
                        case 270:
                            XTranslate = newSize.width;
                            break;
                            
                        default:
                            break;
                    }
                    
                    CGContextTranslateCTM(context, XTranslate, YTranslate);
                    CGContextRotateCTM(context, -rotation);
                    
                }

                CGFloat XTranslate = 0.0, YTranslate = 0.0, XScale = 1.0, YScale = 1.0;
                if (self.flippedHorizontal) {
                    XTranslate = newSize.width;
                    XScale = -1.0;
                }
                
                if (self.flippedVertical) {
                    YTranslate = newSize.height;
                    YScale = -1.0;
                }
                
                CGContextTranslateCTM(context, XTranslate, YTranslate);
                CGContextScaleCTM(context, XScale, YScale);

                CGContextDrawImage(context, CGRectMake(0, 0, originalSize.width, originalSize.height), imageRef);
                
                // free the previous imageRef
                CGImageRelease(imageRef);
                // create new imageRef
                imageRef = CGBitmapContextCreateImage(context);
                
                CGContextRelease(context);
               
            }
            
            // the size of image after scaling
            newSize = [self.imageView convertImageRectToViewRect:NSMakeRect(0, 0, originalSize.width, originalSize.height)].size;
            
            // get the image bitmap
            NSBitmapImageRep *bitmap = [[NSBitmapImageRep alloc] initWithCGImage:imageRef];
            // let go the imageRef
            CGImageRelease(imageRef);
            // apply the scaled size
            bitmap.size = newSize;
            // get it as NSImage
            NSImage *image = [[NSImage alloc] initWithData:bitmap.TIFFRepresentation];
            
            if ([self.delegate respondsToSelector:@selector(imageViewController:editedImage:contextInfo:)]) {
                [self.delegate imageViewController:self
                                       editedImage:image
                                       contextInfo:self.contextInfo];
            }
            
        }
        
    }
    
    if ([self.delegate respondsToSelector:@selector(imageViewControllerDidClose:)]) {
        [self.delegate imageViewControllerDidClose:self];
    }

}

#pragma mark - IKImageView delegate

//- (void)imageDidChange:(IKImageView *)imageView
//{
//    
//    NSBeep();
//    
//}

- (NSUndoManager *)undoManagerForOperation:(NSString *)operation
{
    
    return self.undoManager;
    
}

#pragma mark - Public methods

- (void)editImage:(NSImage *)image
         fromView:(NSView *)view
          inFrame:(NSRect)frame
      contextInfo:(NSDictionary *)contextInfo;
{
    
    if (!self.popover) {
        
        self.popover = [[NSPopover alloc] init];
        self.popover.contentViewController = self;
        self.popover.delegate = self;
        self.popover.behavior = NSPopoverBehaviorSemitransient;
        
    }
    
//    self.image = image;
    self.contextInfo = contextInfo;
    self.zoomFactor = .5;
    
    if (self.view) {
        
        CGImageRef imageRef = [image CGImageForProposedRect:NULL
                                                    context:nil //[NSGraphicsContext currentContext]
                                                      hints:nil];
        
        [self.imageView setImage:imageRef
                 imageProperties:@{(id)kCGImagePropertyDPIHeight : (id)@(72),
                                   (id)kCGImagePropertyDPIWidth : (id)@(72),
                                   (id)kCGImagePropertyDepth : (id)@(8),
                                   (id)kCGImagePropertyColorModel : (id)kCGImagePropertyColorModelRGB,
                                   (id)kCGImagePropertyPixelWidth : (id)@(CGImageGetWidth(imageRef)),
                                   (id)kCGImagePropertyPixelHeight : (id)@(CGImageGetHeight(imageRef)),
                                   (id)kCGImagePropertyHasAlpha : (id)kCFBooleanTrue}];
        
        self.zoomFactor = image.size.width / self.imageView.imageSize.width;
        
//        [self.imageView willChangeValueForKey:@"zoomFactor"];
//        self.imageView.zoomFactor = zoomFactor;
//        [self.imageView didChangeValueForKey:@"zoomFactor"];
        
//        CGImageRelease(imageRef);
        
        self.imageView.currentToolMode = IKToolModeSelect;
        
        NSRect viewRect = self.view.frame;
        NSRect frame = self.imageView.frame;
        
        CGFloat verticalMargin = (viewRect.size.height - frame.size.height);
        
        NSSize size = self.imageView.imageSize;
        CGFloat square = fmax(size.width, size.height);
        size = NSMakeSize(square, square);
        size.height += verticalMargin + 7;

//        size.height += 1000;
        
        self.popover.contentSize = size;

    }
    
    [self.popover showRelativeToRect:frame ofView:view preferredEdge:NSMaxXEdge];
    
    self.imageView.zoomFactor = self.zoomFactor;
    
    [self.zoomSlider bind:NSValueBinding
                 toObject:self.imageView
              withKeyPath:@"zoomFactor"
                  options:@{NSConditionallySetsEnabledBindingOption : @(YES),
                            NSRaisesForNotApplicableKeysBindingOption : @(YES)}];
    
}

- (void)cancelEdit
{
    
    self.cancel = YES;
    
    [self.popover performClose:self];

}

- (BOOL)popoverVisible
{

    return (self.popover != nil);
    
}

#pragma mark - Actions

- (IBAction)sizeSliderAction:(id)sender {
    
    NSSize size = self.imageView.imageSize;
    
    [self.imageView setImageZoomFactor:[sender doubleValue] centerPoint:NSMakePoint(size.width/2, size.height/2)];
    
}

- (IBAction)toolClicked:(id)sender {
    
    NSSegmentedControl *toolControl = (NSSegmentedControl *)sender;
    
    NSInteger tag = [toolControl.cell tagForSegment:toolControl.selectedSegment];
    
    if (tag == 0) {
        
        [self.undoManager disableUndoRegistration];
        [self.imageView crop:sender];
        [self.undoManager enableUndoRegistration];
        
//        if (self.degrees > 0) {
//            
//            size_t imageWidth = CGImageGetWidth(self.imageView.image);
//            size_t imageHeight = CGImageGetHeight(self.imageView.image);
//            //        NSSize imageSize = NSMakeSize(imageWidth, imageHeight);
//            NSPoint centerPoint = NSMakePoint(imageWidth / 2, imageHeight / 2);
//            centerPoint = [self.imageView convertImagePointToViewPoint:centerPoint];
//            
//            CGFloat rotation = 0.0;
//            
//                rotation = (self.degrees / 180.0) * M_PI;
//            
//            [self.imageView setRotationAngle:rotation centerPoint:centerPoint];
//
//        }
        
    } else if (tag == 1) {
        
        [self.undoManager disableUndoRegistration];
        self.flippedHorizontal = !self.flippedHorizontal;
        [self.imageView flipImageHorizontal:sender];
        [self.undoManager enableUndoRegistration];

//        IKImageEditPanel *imageEditPanel = [IKImageEditPanel sharedImageEditPanel];
//        if (imageEditPanel.isVisible) {
//            [imageEditPanel close];
//        } else {
//            imageEditPanel.dataSource = (id <IKImageEditPanelDataSource>)self.imageView;
//            [imageEditPanel orderFront:self];
//        }

//        // removed support for rotation - too much bugs in IKImagView
//        size_t imageWidth = CGImageGetWidth(self.imageView.image);
//        size_t imageHeight = CGImageGetHeight(self.imageView.image);
////        NSSize imageSize = NSMakeSize(imageWidth, imageHeight);
//        NSPoint centerPoint = NSMakePoint(imageWidth / 2, imageHeight / 2);
//        centerPoint = [self.imageView convertImagePointToViewPoint:centerPoint];
//
//        CGFloat rotation = 0.0;
//        
//        self.degrees += 90;
//        if (self.degrees >= 360) {
//            self.degrees = 0;
//        } else {
//            rotation = ((360 - self.degrees) / 180.0) * M_PI;
//        }
//
//        [self.imageView setRotationAngle:rotation centerPoint:centerPoint];

    }
    
}

- (IBAction)toolSelected:(id)sender {
    
    NSSegmentedControl *toolControl = (NSSegmentedControl *)sender;
    
    NSInteger tag = [toolControl.cell tagForSegment:toolControl.selectedSegment];
    switch (tag) {
        case 0:
            self.imageView.currentToolMode = IKToolModeSelect;
            break;

        case 1:
            self.imageView.currentToolMode = IKToolModeCrop;
            break;

        case 2:
            self.imageView.currentToolMode = IKToolModeRotate;
            break;

    }
    
}

- (IBAction)okAction:(id)sender {
    
    [self.popover performClose:self];
    
}

- (IBAction)cancelAction:(id)sender {

    [self cancelEdit];
    
}

- (IBAction)actionClicked:(id)sender {
    
    NSRect frame = [sender frame];
    
    if ([self.actionMenu popUpMenuPositioningItem:nil atLocation:frame.origin inView:self.view]) {
       
        NSInteger tag = self.actionMenu.highlightedItem.tag;
        
        switch (tag) {
            case 1:
                if (self.degrees == 0) {
                    self.degrees = 360;
                }
                self.degrees -= 90;                
                break;
                
            case 2:
                self.degrees += 90;
                if (self.degrees == 360) {
                    self.degrees = 0;
                }
               break;
                
            case 3:
                self.flippedHorizontal = !self.flippedHorizontal;
                break;
                
            case 4:
                self.flippedVertical = !self.flippedVertical;
                break;
                
            default:
                break;
        }
        
//        if (self.degrees == 90 || self.degrees == 270) {
//            // switch size width and height
//            NSSize size = self.popover.contentSize;
//            CGFloat height = size.width;
//            size.width = size.height;
//            size.height = height;
//            self.popover.contentSize = size;
//        }

        
    }
    
}

- (IBAction)cropAction:(id)sender {
    
    [self.undoManager disableUndoRegistration];
    [self.imageView crop:sender];
    [self.undoManager enableUndoRegistration];
}

@end
