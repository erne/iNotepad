//
//  NPImageViewController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPImageViewController.h"

@interface NPImageViewController ()

/*!
 Apply the changes to the edited image.
 */
- (void)applyChanges;

/*!
 A dictionary that will be passed back to delegate method.
 */
@property (strong, nonatomic) NSDictionary *contextInfo;

/*!
 The popover that will contain our editor.
 */
@property (strong, nonatomic) NSPopover *popover;

/*!
 Flag to signal that our changes must not be applied to the original image.
 */
@property BOOL cancel;

/*!
 Flag to signal that the IKEditPanel has been opened.
 */
@property BOOL editPanelWasOpened;

/*!
 The rotation degrees to be applied.
 */
@property NSUInteger degrees;

/*!
 Flag to signal the horizontal flip state.
 */
@property BOOL flippedHorizontal;

/*!
 Flag to signal the vertical flip state.
 */
@property BOOL flippedVertical;

/*!
 The zoom factor to be applied.
 */
@property CGFloat zoomFactor;

/*!
 Our own undo manager.
 */
@property (strong, nonatomic) NSUndoManager *undoManager;

@property (readwrite) NSInteger undoTag;

- (void)undoManagerDidUndo;
- (void)undoManagerDidRedo;

- (void)updateChangesWithTag:(NSInteger)tag;

@end

@implementation NPImageViewController

- (NSString *)nibName
{
    
    return @"NPImageView";
    
}

- (void)dealloc
{
    
    // unregister from notification center
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    // release the delegate
    self.delegate = nil;
    
}

- (void)keyDown:(NSEvent *)theEvent
{
    
    NSInteger keyCode = theEvent.keyCode;
    
    if (keyCode == 36 || keyCode == 76 || keyCode == 49) {
        // confirm changes when return, enter or space key gets pressed
        [self.okButton performClick:self];
        return;
    }
    
    // let super handle the event
    [super keyDown:theEvent];
    
}

- (void)loadView
{
    
    // make sure super does its job
    [super loadView];
    
//    // set up the action button
//    // make it perform the action on mouse down
//    [self.actionButton sendActionOn:NSLeftMouseDownMask];
//    
//    // add a down arrow to the right of the button image to advertise the presence of the action menu
//    NSImage *buttonImage = [NPGlobalConstants pulldownArrowWithImage:self.actionButton.image];
//    // set the new button image
//    self.actionButton.image = buttonImage;
    
    // create our own undo manager to avoid messing with the document one
    self.undoManager = [[NSUndoManager alloc] init];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(undoManagerDidUndo)
                                                 name:NSUndoManagerDidUndoChangeNotification
                                               object:self.undoManager];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(undoManagerDidRedo)
                                                 name:NSUndoManagerDidRedoChangeNotification
                                               object:self.undoManager];
    
//    [self.imageView setValue:@(YES) forKey:@"showsCheckerboard"];
    
    // tell the shared image edit panel to hide itself when the app is not frontmost
    [[IKImageEditPanel sharedImageEditPanel] setHidesOnDeactivate:YES];
    
}

- (void)undoManagerDidUndo
{
    
    // make a dummy object
//    NPTagMessenger *messanger = [[NPTagMessenger alloc] init];
    NSInteger tag = 0;

    switch (self.undoTag) {
        case 1:
            // rotate left
            tag = 2;
            break;
            
        case 2:
            // rotate right
            tag = 1;
            break;
            
        case 3:
            // toggle the horizonatl flip
            tag = 4;
            break;
            
        case 4:
            // toggle the vertical flip
            tag = 3;
            break;
            
        default:
            break;
    }
    
    [self updateChangesWithTag:tag];

}

- (void)undoManagerDidRedo
{
    
    // make a dummy object
//    NPTagMessenger *messanger = [[NPTagMessenger alloc] init];
//    [messanger setTag:self.undoTag];
    
    [self updateChangesWithTag:self.undoTag];
    
}

- (void)applyChanges
{
    
    // get our original image reference
    CGImageRef imageRef = self.imageView.image;
    // retain the image to balance with later release
    CGImageRetain(imageRef);
    
    if (imageRef) {
        // got a valid image reference
        
        // the size of image after eventual rotation
        NSSize newSize = self.imageView.imageSize;
        // the actual size of the image
        NSSize originalSize = NSMakeSize(CGImageGetWidth(imageRef), CGImageGetHeight(imageRef));
        
        if (self.degrees > 0 || self.flippedHorizontal || self.flippedVertical) {
            // some rotation or flip must be applied
            
            // get a color space
            CGColorSpaceRef colorSpace = CGColorSpaceCreateWithName(kCGColorSpaceGenericRGB);
            // create a graphic context
            CGContextRef context = CGBitmapContextCreate(NULL,
                                                         newSize.width, newSize.height, 8, 0, colorSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
            // release the color space
            CGColorSpaceRelease(colorSpace);
            
            if (self.degrees > 0) {
                // some rotation to be applied
                
                // init vars
                CGFloat rotation = 0.0, XTranslate = 0.0, YTranslate = 0.0;
                
                // convert rotation degrees to radiant
                rotation = (self.degrees / 180.0) * M_PI;
                
                switch (self.degrees) {
                    case 90:
                        // 90° must translate up
                        YTranslate = newSize.height;
                        break;
                        
                    case 180:
                        // 180° must translate up and right
                        XTranslate = newSize.width;
                        YTranslate = newSize.height;
                        
                        break;
                        
                    case 270:
                        // 270° must translate right
                        XTranslate = newSize.width;
                        break;
                        
                    default:
                        break;
                }
                
                // translate
                CGContextTranslateCTM(context, XTranslate, YTranslate);
                // negative to get clockwise rotation
                CGContextRotateCTM(context, -rotation);
                
            }
            
            CGFloat XTranslate = 0.0, YTranslate = 0.0, XScale = 1.0, YScale = 1.0;
            if (self.flippedHorizontal) {
                // to flip horizontal translate right
                XTranslate = newSize.width;
                // and scale X negative
                XScale = -1.0;
            }
            
            if (self.flippedVertical) {
                // to flip vertical translate down
                YTranslate = newSize.height;
                // and scale Y negative
                YScale = -1.0;
            }
            
            // translate
            CGContextTranslateCTM(context, XTranslate, YTranslate);
            // scale
            CGContextScaleCTM(context, XScale, YScale);
            
            // time to draw the image
            CGContextDrawImage(context, CGRectMake(0, 0, originalSize.width, originalSize.height), imageRef);
            
            // free the previous imageRef
            CGImageRelease(imageRef);
            // create new imageRef
            imageRef = CGBitmapContextCreateImage(context);
            
            // release the context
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
            // tell the delegate we got a modified image
            [self.delegate imageViewController:self
                                   editedImage:image
                                   contextInfo:self.contextInfo];
        }
        
    }

}

#pragma mark - Popover delegate

- (void)popoverDidClose:(NSNotification *)notification
{
    
    // release our popver
    self.popover = nil;
    
    // init the edited flag
    BOOL edited = self.editPanelWasOpened;  // assume image was edited if the editPanel has been opened
    
    // get the edit panel
    IKImageEditPanel *editPanel = [IKImageEditPanel sharedImageEditPanel];
    // remove us as its delegate
    editPanel.delegate = nil;

    // remove all attempts to guess if image was edited, assume it was
////    NSArray *filters = editPanel.filterArray;  // always returns empty array
//    if (editPanel.undoManager.canUndo) {
//        // it has some changes registered in its undo manager, set the edited flag
//        edited = YES;
//        [editPanel.undoManager removeAllActions];
//    }
    
    if ([editPanel isVisible]) {
        // it is visible
        // time to close it
        [editPanel close];
    }
    
    if (!edited) {
        // edited flag still not set, set it if our undo manager has registered changes or if our zoom factor differs from the original one
        edited = (self.undoManager.canUndo || (self.zoomFactor != self.imageView.zoomFactor));
    }
    
    if (!self.cancel && edited) {
        // we didn't cancel and some changes were made
        [self applyChanges];
        
    }
    
    if ([self.delegate respondsToSelector:@selector(imageViewControllerDidClose:)]) {
        // tell the delegate that we're done
        [self.delegate imageViewControllerDidClose:self];
    }

}

#pragma mark - IKImageView delegate

- (NSUndoManager *)undoManagerForOperation:(NSString *)operation
{
    
    // make sure we manage the image kit undos
    return self.undoManager;
    
}

#pragma mark - Window delegate

- (void)windowDidBecomeKey:(NSNotification *)notification
{
    
    // we're the delegate only of IKPanel, let's assume some edit will be done
    self.editPanelWasOpened = YES;
    
}

#pragma mark - Public methods

- (void)editImage:(NSImage *)image
         fromView:(NSView *)view
          inFrame:(NSRect)frame
      contextInfo:(NSDictionary *)contextInfo;
{
    
    if (!self.popover) {
        // no popover, must create one
        self.popover = [[NSPopover alloc] init];
        self.popover.contentViewController = self;
        self.popover.delegate = self;
        self.popover.behavior = NSPopoverBehaviorSemitransient;
        
    }
    
    // store the context info to pass it back later
    self.contextInfo = contextInfo;
    
    // init the zoom factor
    self.zoomFactor = .5;
    
    if (self.view) {
        // make sure we load our view
        
        // create an image reference from the passed image
        CGImageRef imageRef = [image CGImageForProposedRect:NULL
                                                    context:nil
                                                      hints:nil];
        
        // assign the image reference to our image editor
        [self.imageView setImage:imageRef
                 imageProperties:@{(id)kCGImagePropertyDPIHeight : (id)@(72),
                                   (id)kCGImagePropertyDPIWidth : (id)@(72),
                                   (id)kCGImagePropertyDepth : (id)@(8),
                                   (id)kCGImagePropertyColorModel : (id)kCGImagePropertyColorModelRGB,
                                   (id)kCGImagePropertyPixelWidth : (id)@(CGImageGetWidth(imageRef)),
                                   (id)kCGImagePropertyPixelHeight : (id)@(CGImageGetHeight(imageRef)),
                                   (id)kCGImagePropertyHasAlpha : (id)kCFBooleanTrue}];
        
        // set our initial zoom factor dividing the current displayed width of the image by the actual width of the image as stored in the editor
        self.zoomFactor = image.size.width / self.imageView.imageSize.width;

        // start with selection tool
        self.imageView.currentToolMode = IKToolModeSelect;
        
        // get the view containing the image view (needed to avoid image leaking outside bounds)
        NSView *containerView = [self.imageView superview];
        
        // get layout top constraint to define a margin for the image view
        NSArray *constraints = self.view.constraints;
        NSUInteger margin = 0;
        for (NSLayoutConstraint *constraint in constraints) {
            if ([constraint.firstItem isEqualTo:containerView]) {
                NSLayoutAttribute attribute = constraint.firstAttribute;
                if (attribute == NSLayoutAttributeTop) {
                    margin = constraint.constant;
                    break;
                }
            }
        }
        // get our view frame
        NSRect viewRect = self.view.frame;
        // get our editor view frame
        NSRect imageRect = containerView.frame;
        // calculate the bottom margin
        CGFloat verticalMargin = (viewRect.size.height - imageRect.size.height);
        // get the full size of the image
        NSSize size = self.imageView.imageSize;
        // we want to show a square popover so get the maximum side value
        CGFloat square = fmax(size.width, size.height) + (margin * 2);
        // make a square size
        size = NSMakeSize(square, square);
        // add the bottom margin and a constant value for borders
        size.height += verticalMargin + margin;
        
        // finally apply the size to the popover
        self.popover.contentSize = size;

    }
    
    // we're ready to spawn the popover
    [self.popover showRelativeToRect:frame ofView:view preferredEdge:NSMaxXEdge];
    
    // zoom the image in the editor
    self.imageView.zoomFactor = self.zoomFactor;
    
    // bind the zoom factor of the image editor to the size slider
    [self.sizeSlider bind:NSValueBinding
                 toObject:self.imageView
              withKeyPath:@"zoomFactor"
                  options:@{NSConditionallySetsEnabledBindingOption : @(YES),
                            NSRaisesForNotApplicableKeysBindingOption : @(YES)}];
    
    // get the edit panel
    IKImageEditPanel *editPanel = [IKImageEditPanel sharedImageEditPanel];
    // let we be its delegate
    editPanel.delegate = self;
    
}

- (void)cancelEdit
{
    
    // set the cancel flag
    self.cancel = YES;
    
    // close the popover
    [self.popover performClose:self];

}

- (BOOL)popoverVisible
{
    // our popover is visible while it exists
    return ([self.popover isShown]);
    
}

#pragma mark - Actions

- (IBAction)sizeSliderAction:(id)sender {
    
    // get the size of the image being edited
    NSSize size = self.imageView.imageSize;
    
    // apply the slider value to the zoom factor of the image editor making sure to keep the image centered
    [self.imageView setImageZoomFactor:[sender doubleValue] centerPoint:NSMakePoint(size.width/2, size.height/2)];
    
}

// disable tools support
//- (IBAction)toolClicked:(id)sender {
//    
//    NSSegmentedControl *toolControl = (NSSegmentedControl *)sender;
//    
//    NSInteger tag = [toolControl.cell tagForSegment:toolControl.selectedSegment];
//    
//    if (tag == 0) {
//        
//        [self.imageView crop:sender];
//        
//    } else if (tag == 1) {
//        
//        self.flippedHorizontal = !self.flippedHorizontal;
//        [self.imageView flipImageHorizontal:sender];
//
//    }
//    
//}
//
//- (IBAction)toolSelected:(id)sender {
//    
//    NSSegmentedControl *toolControl = (NSSegmentedControl *)sender;
//    
//    NSInteger tag = [toolControl.cell tagForSegment:toolControl.selectedSegment];
//    switch (tag) {
//        case 0:
//            self.imageView.currentToolMode = IKToolModeSelect;
//            break;
//
//        case 1:
//            self.imageView.currentToolMode = IKToolModeCrop;
//            break;
//
//        case 2:
//            self.imageView.currentToolMode = IKToolModeRotate;
//            break;
//
//    }
//    
//}

- (IBAction)okAction:(id)sender {
    
    [self.popover performClose:self];
    
}

- (IBAction)cancelAction:(id)sender {

    [self cancelEdit];
    
}

- (IBAction)actionClicked:(id)sender {
    
//    // get the frame of the action button
//    NSRect frame = [sender frame];
//    
//    if ([self.actionMenu popUpMenuPositioningItem:nil atLocation:frame.origin inView:self.view]) {
        // some menu was selected
        
        // get the tag of the selected item
    NSInteger tag = [sender tag]; //self.actionMenu.highlightedItem.tag;
    
    self.undoTag = tag;
        
        // update our private vars to keep them in sync with the image editor values
        // seems weird but we must apply them ourselves when changes are confirmed
        
    switch (tag) {            
        case 1:
            // rotate left
            [self.imageView rotateImageLeft:sender];
//            if (self.degrees == 0) {
//                // we don't want negative degrees, so start with 360 full rotation
//                self.degrees = 360;
//            }
//            // subtract 90°
//            self.degrees -= 90;
            break;
            
        case 2:
            // rotate right
            [self.imageView rotateImageRight:sender];
//            // add 90°
//            self.degrees += 90;
//            if (self.degrees == 360) {
//                // we don't want 360 full rotation, so start again with 0°
//                self.degrees = 0;
//            }
            break;
            
        case 3:
            // toggle the horizonatl flip
            [self.imageView flipImageHorizontal:sender];
//            self.flippedHorizontal = !self.flippedHorizontal;
            break;
            
        case 4:
            // toggle the vertical flip
            [self.imageView flipImageVertical:sender];
//            self.flippedVertical = !self.flippedVertical;
            break;
            
        default:
            break;
    }
    
    [self updateChangesWithTag:tag];
//    }
    
}

- (void)updateChangesWithTag:(NSInteger)tag
{
    
    switch (tag) {
        case 1:
            // rotate left
            if (self.degrees == 0) {
                // we don't want negative degrees, so start with 360 full rotation
                self.degrees = 360;
            }
            // subtract 90°
            self.degrees -= 90;
            break;
            
        case 2:
            // rotate right
            // add 90°
            self.degrees += 90;
            if (self.degrees == 360) {
                // we don't want 360 full rotation, so start again with 0°
                self.degrees = 0;
            }
            break;
            
        case 3:
            // toggle the horizonatl flip
            self.flippedHorizontal = !self.flippedHorizontal;
            break;
            
        case 4:
            // toggle the vertical flip
            self.flippedVertical = !self.flippedVertical;
            break;
            
        default:
            break;
    }
    
}

- (IBAction)cropAction:(id)sender {
    
    [self.imageView crop:sender];

}

@end
