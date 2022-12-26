//
//  NPTextView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTextView.h"
#import "NSFileManager+Additions.h"
#import "NPControlToolBarItem.h"
#import "NPLayoutManager.h"

@interface NPTextView ()

// selection persistence handling
/*!
 Private property that keeps track of the range selected before a data refresh in the text view to try to restore it later.
 */
@property (nonatomic) NSRange lastSelectedRange;

/*!
 Private property that keeps track of the scroll position before a data refresh in the text view to try to restore it later.
 */
@property (nonatomic) NSPoint lastScrollPoint;

/*!
 Private flag to signal that we're in the process of restoring a saved selection range.
 */
//@property (nonatomic) BOOL loadingSelection;

/*!
 Private method to store an image into the text attachment cell at the passed index.
 @param image
 The image to store.
 @param charIndex
 The index position inside the text of the text attachment cell that will hold the image.
 */
- (void)setImage:(NSImage *)image forCellAtIndex:(NSUInteger)charIndex;

- (NSFileWrapper *)selectedFileWrapper;

/*!
 A controller to handle the editing of images attached to the text.
 */
@property (strong, nonatomic) NPImageViewController *imageViewController;

/*!
 Keep track of last scale factor
 */
@property (nonatomic) CGFloat oldScaleFactor;

@property (nonatomic) bool zooming;


@end

#define unitSize NSMakeSize(1.0, 1.0)

@implementation NPTextView

@dynamic delegate;

//- (id)initWithFrame:(NSRect)frameRect
//{
//    if (self = [super initWithFrame:frameRect]) {
//        [self.textContainer replaceLayoutManager:[[NPLayoutManager alloc] init]];
//    }
//    return self;
//}
//
//- (id)initWithCoder:(NSCoder *)coder
//{
//    if (self = [super initWithCoder:coder]) {
//        [self.textContainer replaceLayoutManager:[[NPLayoutManager alloc] init]];
//    }
//    return self;
//}

- (void)awakeFromNib
{
    [super awakeFromNib];
//    self.backgroundColor = [NSColor whiteColor];
    self.zoomFactor = 1.0;
    self.zooming = NO;
}

// notify our delegate of our responder status
- (BOOL)becomeFirstResponder
{
    
    // call super implementation
    BOOL result = [super becomeFirstResponder];
    
	if (result) {
        // super allowed focus, check if delegate wants its say
		if ([self.delegate respondsToSelector:@selector(becomeFirstResponder:)]) {
			result = [self.delegate becomeFirstResponder:self];
		}		
	}
	
	return result;
	
}

- (BOOL)resignFirstResponder
{
    
    // call super implementation
    BOOL result = [super resignFirstResponder];
	
	if (result) {
        // super allowed losing focus, check if delegate wants its say
		if ([self.delegate respondsToSelector:@selector(resignFirstResponder:)]) {
			result = [self.delegate resignFirstResponder:self];
		}
	}
	
	return result;
	
}

- (void)saveSelection
{
    
    self.lastSelectedRange = self.selectedRange;
    self.lastScrollPoint = [self convertPoint:self.visibleRect.origin toView:self.superview];

}

- (void)loadSelection
{
    
    if (!NSEqualRanges(self.selectedRange, self.lastSelectedRange)) {
        
        // set the loading selection flag
//        self.loadingSelection = YES;
        
        @try {
            // try to restore last saved selection
            [self setSelectedRange:self.lastSelectedRange];
            [self scrollPoint:self.lastScrollPoint];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSRangeException]) {
                // stored range is no more valid
//                NSLog(@"error setting selection: %@", exception.reason);

                // update the stored values to set cursor at top
                self.lastSelectedRange = NSMakeRange(0, 0);
                self.lastScrollPoint = NSMakePoint(0, self.enclosingScrollView.contentInsets.top);
                
                // apply
                [self setSelectedRange:self.lastSelectedRange];
                [self scrollPoint:self.lastScrollPoint];
            }
        }
//        @finally {
//            // clear the loading selection flag
//            self.loadingSelection = NO;
//        }
        
    }

}

- (void)scrollRangeToVisible:(NSRange)range
{
    [super scrollRangeToVisible:range];
    
    CGFloat topInset = self.enclosingScrollView.contentInsets.top;
    if (topInset > 0) {
        NSPoint point = [self convertPoint:self.visibleRect.origin toView:self.superview];
        if (point.y < (topInset + self.textContainerInset.height)) {
            point.y -= (topInset + self.textContainerInset.height);
            [self scrollPoint:point];
        }
    }

}

- (void)setAttributedString:(NSAttributedString *)attributedString
{

    [self.textStorage setAttributedString:attributedString];
    
}

- (void)setTextAttributes:(NSDictionary *)attributes inRange:(NSRange)range
{
    
    NSTextStorage *textStorage = self.textStorage;

    if (NSMaxRange(range) > textStorage.length) {
        return;
    }
    
    if ([self shouldChangeTextInRange:range replacementString:nil]) {
        [textStorage enumerateAttributesInRange:range
                                        options:0
                                     usingBlock:^(NSDictionary *attrs, NSRange range, BOOL *stop) {
                                         NSMutableDictionary *newAttributes = [attrs mutableCopy];
                                         newAttributes[NSFontAttributeName] = attributes[NSFontAttributeName];
                                         newAttributes[NSForegroundColorAttributeName] = attributes[NSForegroundColorAttributeName];
                                         [textStorage setAttributes:newAttributes range:range];
                                     }];
        [self didChangeText];
    }

    
}

- (void)setSelectedTextAttributes:(NSDictionary *)attributes
{
    
    [self setTextAttributes:attributes inRange:self.selectedRange];

}

- (void)changeFont:(id)sender
{
    [super changeFont:sender];
}

#pragma mark - Menu validation

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    
    if (menuItem.action == @selector(editImage:)) {
        
        NSNumber *index = [self indexOfSelectedImage];
        
        menuItem.representedObject = index;
        
        return (index != nil);
        
    }
    
    return [super validateMenuItem:menuItem];
    
}

#pragma mark - Toolbar validation

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    
    if (theItem.action == @selector(editImage:)) {
        
        NSNumber *index = [self indexOfSelectedImage];
        
        [(NPControlToolBarItem *)theItem setRepresentedObject:index];
        
        return (index != nil);
 
//        NSRange selectedRange = self.selectedRange;
//        NSUInteger charIndex = self.selectedRange.location;
//        
//        if ((selectedRange.length <= 1) && [self hasImageAtIndex:charIndex]) {
//            
//            [(NPControlToolBarItem *)theItem setRepresentedObject:@(charIndex)];
//            
//            return YES;
//            
//        } else {
//            
//            [(NPControlToolBarItem *)theItem setRepresentedObject:nil];
//            
//            return NO;
//            
//        }
        
    }
    
    return theItem.isEnabled;
    
}

#pragma mark - Editing support

- (BOOL)endEditing
{
 
    // the sanctioned way to give up editing in a view seems to give up it's first responder status
    NSWindow *window = self.window;
    if ([window firstResponder] == self) {
        if ([window makeFirstResponder:nil]) {
 
            [window makeFirstResponder:self];
 
        } else {
            
            return NO;
            
        }
        
    }

    return YES;
    
}

- (BOOL)commitEditing
{
    
    if ([self.delegate commitTextViewEditing:self]) {
        // the delegate did commit changes
        // tell it to the delegate
        [(id)self.delegate objectDidEndEditing:self];
         return YES;
        
    }
    
    return NO;
    
}

- (BOOL)commitEditingAndReturnError:(NSError *__autoreleasing *)error
{
    
    if (![self commitEditing]) {
        // commit failed
        if (error != NULL) {
            // fill error object
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain
                                         code:1
                                     userInfo:@{NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Couldn't commit the note", @"Commit Note Error")}];
        }
        
        return NO;
        
    };
    
    return YES;
    
}

- (void)discardEditing
{
    
    // ask the delegate to discard the changes
    [self.delegate discardTextViewEditing:self];
    // tell the delegate that editing has ended
    [(id)self.delegate objectDidEndEditing:self];
    
}

#pragma mark - Image Editing

// public

- (NSTextAttachmentCell *)imageCellAtIndex:(NSUInteger)charIndex
{
    
    if (self.string.length > charIndex) {
        
        if ([[self textStorage] containsAttachments]) {
            
            // we got attachments, check if one is at passed index
            id cell = [[[self textStorage] attribute:NSAttachmentAttributeName
                                             atIndex:charIndex
                                      effectiveRange:NULL] attachmentCell];
            
            if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
                NSImage *image = [(NSTextAttachmentCell *)cell image];
                if (image) {
                    // the cell has an image
                    return (NSTextAttachmentCell *)cell;
                    
                }
                
            }
            
        }
        
    }
    
    return nil;
    
}

- (NSNumber *)indexOfSelectedImage
{
    
    // get the selected range
    NSRange selectedRange = self.selectedRange;
    
    if (selectedRange.length <= 1) {
        // only ranges with length 0 or 1 will be checked for an image
        NSUInteger charIndex = selectedRange.location;
        
        if ([self hasImageAtIndex:charIndex]) {

            return @(charIndex);

        }
        
    }
    
    return nil;

}

- (BOOL)hasImageAtIndex:(NSUInteger)charIndex
{

    // this implementation asks for the image cell at the passed index and returns YES if one is found
    return [self imageCellAtIndex:charIndex] != nil;
    
//    
//    if (self.string.length > charIndex) {
//        
//        if ([[self textStorage] containsAttachments]) {
//            
//            // we got attachments, check if one is at passed index
//            id cell = [[[self textStorage] attribute:NSAttachmentAttributeName
//                                             atIndex:charIndex
//                                      effectiveRange:NULL] attachmentCell];
//            
//            if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
//                NSImage *image = [(NSTextAttachmentCell *)cell image];
//                if (image) {
//                    // the cell has an image
//                    return YES;
//                    
//                }
//                
//            }
//            
//        }
//        
//    }
//    
//    return NO;
    
}

- (IBAction)editImage:(id)sender
{
    
    // the sender is required to hold an integer in an NSNumber object value
    NSUInteger charIndex = [[sender representedObject] integerValue];
    
    NSTextAttachmentCell *cell = [self imageCellAtIndex:charIndex];
    
    if (cell) {
        // get the image location
        NSRect rect = [self.layoutManager boundingRectForGlyphRange:NSMakeRange(charIndex, 1) inTextContainer:self.textContainer];
        
        if ([self.delegate respondsToSelector:@selector(textView:doubleClickedOnCell:inRect:atIndex:)]) {
            // simulate a double click invoking the doubleClicked method in the delegate
            [self.delegate textView:self
                doubleClickedOnCell:cell
                             inRect:rect
                            atIndex:charIndex];
            
        } else {
            // do it ourselves
            [self editImage:cell.image
                    forCell:cell
                     inRect:rect
                    atIndex:charIndex];
            
        }

    }
    
//    if ([[self textStorage] containsAttachments]) {
//        
//        // we got attachments, check if there is one at the passed index
//        id cell = [[[self textStorage] attribute:NSAttachmentAttributeName
//                                         atIndex:charIndex
//                                  effectiveRange:NULL] attachmentCell];
//        
//        if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
//            NSImage *image = [(NSTextAttachmentCell *)cell image];
//            if (image) {
//                // the cell has an image
//                
//                // get the image location
//                NSRect rect = [self.layoutManager boundingRectForGlyphRange:NSMakeRange(charIndex, 1) inTextContainer:self.textContainer];
//                
//                // simulate a double click invoking the doubleClicked method in the delegate
//                [self.delegate textView:self
//                    doubleClickedOnCell:cell
//                                 inRect:rect
//                                atIndex:charIndex];
//                
//            }
//            
//        }
//        
//    }
    
}

- (NPImageViewController *)editingViewController
{
    
    return self.imageViewController;
    
}

- (void)editImage:(NSImage *)image
          forCell:(NSTextAttachmentCell *)cell
           inRect:(NSRect)cellFrame
          atIndex:(NSUInteger)charIndex
{
    
    if (self.imageViewController.popoverVisible) {
        return;
    }

    if ([self.delegate respondsToSelector:@selector(textShouldBeginEditing:)]) {
        // ask the delegate if we can proceed
        if (![self.delegate textShouldBeginEditing:self]) {
            return;
        }
    }
    
    if (!self.imageViewController) {
        // create the image view controller
        self.imageViewController = [[NPImageViewController alloc] init];
        // set ourselves as its delegate
        self.imageViewController.delegate = self;
    }
    
    // start the image editing
    [self.imageViewController editImage:image
                               fromView:self
                                inFrame:cellFrame
                            contextInfo:@{@"cell": cell, @"charIndex" : @(charIndex)}];
    
}

// private

- (void)setImage:(NSImage *)image forCellAtIndex:(NSUInteger)charIndex
{
    
    if ([self.delegate respondsToSelector:@selector(textDidBeginEditing:)]) {
        // send the delegate a notification that we're about to apply changes
        NSNotification *notification = [NSNotification notificationWithName:NSTextDidBeginEditingNotification
                                                                     object:self userInfo:NULL];
        [self.delegate textDidBeginEditing:notification];
    }

    // get the tiff representation of the image
    NSData *data = image.TIFFRepresentation;
    // create a file wrapper containing the image tiff data
    NSFileWrapper *fileWrapper = [[NSFileWrapper alloc] initRegularFileWithContents:data];
    
    // get the attributes at the passed index inside the text
    NSDictionary *attributes = [self.textStorage attributesAtIndex:charIndex effectiveRange:NULL];
    // get the attachment attribute
    NSTextAttachment *textAttachment = attributes[@"NSAttachment"];
    // get the image cell
    NSImageCell *imageCell = (NSImageCell *)textAttachment.attachmentCell;
    if (textAttachment) {
        // set up the undo
        if (![self.undoManager isRedoing]) {
            [self.undoManager setActionName:NSLocalizedString(@"Edit Image", @"Edit Image")];
        }
        NSImage *oldImage = imageCell.image;
        [self.undoManager registerUndoWithTarget:self handler:^(id  _Nonnull target) {
            [target setImage:oldImage forCellAtIndex:charIndex];
        }];
        // got it, get its current wrapper file name and assign it to our new file wrapper
        fileWrapper.preferredFilename = textAttachment.fileWrapper.preferredFilename;
        // store our new file wrapper into the attachment
        [textAttachment setFileWrapper:fileWrapper];
        // make sure to display the new image into the attachment cell
        [imageCell setImage:image];
        // now store these modified attributes at the passed index inside the text
        [self.textStorage setAttributes:attributes range:NSMakeRange(charIndex, 1)];
        // notify ourselves about the change
        [self didChangeText];
    }
    
    if ([self.delegate respondsToSelector:@selector(textShouldEndEditing:)]) {
        // ask the delegate if we're allowed to end the editing
        if (![self.delegate textShouldEndEditing:self]) {
            return;
        }
    }

    if ([self.delegate respondsToSelector:@selector(textDidEndEditing:)]) {
        // send the delegate a notification that we're done with changes
        NSNotification *notification = [NSNotification notificationWithName:NSTextDidEndEditingNotification
                                                                     object:self userInfo:NULL];
        [self.delegate textDidEndEditing:notification];
    }

}

#pragma mark - Image View delegate

- (void)imageViewControllerDidClose:(NPImageViewController *)controller
{
    
    // kill our image view controller
    self.imageViewController = nil;
    
}

- (void)imageViewController:(NPImageViewController *)controller
                editedImage:(NSImage *)image
                contextInfo:(NSDictionary *)contextInfo
{
    
    // the image view controller has edited an image and is passing its attachment index in the contextInfo dictionary
    [self setImage:image
    forCellAtIndex:[contextInfo[@"charIndex"] integerValue]];
    
}

#pragma mark - zooming support

// weird hack to avoid infinite recursive after zooming
- (void)setConstrainedFrameSize:(NSSize)desiredSize {
    static bool skipNextCall = NO;

    if (skipNextCall) {
        return;
    }
    
    skipNextCall = YES;
    
//    if (skipNextCall) {
//        if (!self.zooming) {
//            skipNextCall = NO;
//        }
//        return;
//    }
//    if (self.zooming) {
//        skipNextCall = YES;
//    }

    [super setConstrainedFrameSize:desiredSize];
    
    skipNextCall = NO;
    
}

- (void)zoomToFactor:(CGFloat)factor
{
    if (self.zooming) {
        return;
    }

    CGFloat scaleFactor = trunc(factor * 100) / 100;
    
    // no negative values
    if (scaleFactor <= 0.0) {
        scaleFactor = 0.1;
    }

    // don't repeatedly zoom in on 100%
    // prevet glitches
    if ((scaleFactor < 1.01 && scaleFactor > 0.99) && (self.oldScaleFactor < 1.01 && self.oldScaleFactor > 0.99)) {
        // new and old scale about 1.0
        // For some reason, if we try to set the zoom to 100% when the zoom is already 100%, everything disappears.
        // This prevents that from happening.
        return;
    }
    
    // avoid redundant scaling
    if (scaleFactor == self.oldScaleFactor) {
        return;
    }
    
    // reset zoom
    [self scaleUnitSquareToSize:[self convertSize:unitSize fromView:nil]];
    
    if (scaleFactor != unitSize.height) {
        NSLog(@"scale factor %f", scaleFactor);
        // apply new scale factor
        [self scaleUnitSquareToSize:[self convertSize:NSMakeSize(scaleFactor, scaleFactor) fromView:nil]]; //NSMakeSize(scaleFactor, scaleFactor)];
    }
    
    // update instance vars
    self.zoomFactor = scaleFactor;
    self.oldScaleFactor = scaleFactor;
    
    // Handle details, mostly a hack to force refresh
    self.zooming = YES;

    dispatch_async(dispatch_get_main_queue(), ^{
        NSRect frame = self.window.frame;
        frame.size.width += 1;
        [self.window setFrame:frame display:NO];
        
        frame = self.window.frame;
        frame.size.width -= 1;
        [self.window setFrame:frame display:YES];
        if (self.selectedRanges.firstObject) {
            NSInteger position = self.selectedRanges.firstObject.rangeValue.location;
            if (position <= self.textStorage.length) {
                [self scrollRangeToVisible:NSMakeRange(position, 0)];
            }
        }
    });
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kMagnifyTextViewNotification
                                                        object:@{kTextViewKey: self,
                                                                 kZoomFactorKey: [NSNumber numberWithFloat:factor]}];

    self.zooming = NO;
    
}

- (void)magnifyWithEvent:(NSEvent *)event
{
//    NSLog(@"magnify: %f", event.magnification);
    
//    CGFloat zoomFactor = round((self.zoomFactor + event.magnification) * 1000) / 1000;
//    [[NSNotificationCenter defaultCenter] postNotificationName:@"MagnifyTextView" object:@{@"textView": self,
//                                                                                           @"zoomFactor": [NSNumber numberWithFloat:zoomFactor]}];
    
    [self zoomToFactor:self.zoomFactor + event.magnification]; //trunc((self.zoomFactor + event.magnification) * 100) / 100];
}

#pragma mark - Print

- (NSAttributedString *)pageHeader
{
    
	// provide a properly formatted page header for print
    
    // get header from super
	NSAttributedString *header = [super pageHeader];
    
	if ([[self delegate] respondsToSelector:@selector(currentNoteName)]) {
        // our delegate has useful info, let's create our own header
        // create a long date string for today
		NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
		[dateFormatter setTimeStyle:NSDateFormatterNoStyle];
		[dateFormatter setDateStyle:NSDateFormatterLongStyle];
		[dateFormatter setLocale:[NSLocale currentLocale]];
		NSString *dateString = [dateFormatter stringFromDate:[NSDate date]];
        
        // make an header string with the note name and current date using the default header attributes
		header = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\t\t%@", [self.delegate currentNoteName], dateString]
                                                 attributes:[header attributesAtIndex:0 effectiveRange:NULL]];
	}
	
	return header;
	
}

#pragma mark - drag and drop

- (NSArray *)writablePasteboardTypes
{
    
	NSMutableArray *types = [[super writablePasteboardTypes] mutableCopy];
    
	// make a file from attachment if individually selected
	NSRange selectedRange = [self selectedRange];
	if (selectedRange.length == 1) {
		
		// our selection is only 1 char long
		if ([[self textStorage] containsAttachments]) {
			
			// we got attachments, check if one is currently selected
			NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
																 atIndex:selectedRange.location
														  effectiveRange:NULL];
			
			if (attachment) {
				// an attachment is selected, get its cell
				id <NSTextAttachmentCell> cell = [attachment attachmentCell];
				
				if ([cell isKindOfClass:[NSCell class]]) {
					if ([(NSCell *)cell image]) {
						// the cell has an image, add image type to pasteboard
                        [types addObject:NSPasteboardTypeTIFF];
					}
				}
                
				if ([attachment fileWrapper]) {
					// attachment represents a file, add file promise to pasteboard
//                    [types addObject:NSFilesPromisePboardType];
                    [types addObject:NSFileContentsPboardType];
				}
				
			}
            
		}
        
	}
	
	return types;
	
}

- (BOOL)writeSelectionToPasteboard:(NSPasteboard *)pboard type:(NSString *)type
{
    
	if ([super writeSelectionToPasteboard:pboard type:type]) {
		// super handled it
		return YES;
	}
	
	// let's handle it ourselves
	NSRange selectedRange = [self selectedRange];
	if (selectedRange.length != 1) {
        return NO;
    }
    
    // our selection is only 1 char long

    if (![[self textStorage] containsAttachments]) {
        return  NO;
    }
			
    // we got attachments, check if one is currently selected
    NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
                                                         atIndex:selectedRange.location
                                                  effectiveRange:NULL];
    
    if (!attachment) {
        return NO;
    }
    
    // got the right one
                
    if ([type isEqualToString:NSPasteboardTypeTIFF]) {
        // we must provide an image
        
        id <NSTextAttachmentCell> cell = [attachment attachmentCell];
        
        if ([cell isKindOfClass:[NSCell class]]) {
            // get the image cell
            if ([(NSCell *)cell image]) {
                // get the attachment image
                NSImage *image = [(NSCell *)cell image];
                if (image) {
                    // store the tiff data into the pasteboard
                    [pboard setData:[image TIFFRepresentation] forType:NSPasteboardTypeTIFF];
                    // done
                    return YES;
                }
            }
        }
    }

    if ([type isEqualToString:NSFileContentsPboardType]) {
        // get the file wrapper
        NSFileWrapper *fileWrapper = [attachment fileWrapper];
        NSString *fileType;
        
        // get the extension of the wrapper filename
        NSString *ext = [[[attachment fileWrapper] preferredFilename] pathExtension];
        if ([ext length] > 0) {
            // use the extension to get the appropriate UTI
            CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, (__bridge CFStringRef)ext, NULL);
            // store the promise into the pasteboard property list
            fileType = (__bridge NSString *)promisedTypeRef;
            // make sure to release the CF object
            CFRelease(promisedTypeRef);
        }
        
        if (!fileType) {
            // try to use the HFS file type to get the appropriate UTI
            NSNumber *HFSType = fileWrapper.fileAttributes[NSFileHFSTypeCode];
            if (HFSType) {
                CFStringRef OSTypeRef = UTCreateStringForOSType(HFSType.unsignedIntValue);
                CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassOSType, OSTypeRef, NULL);
                // store the promise into the pasteboard property list
                fileType = (__bridge NSString *)promisedTypeRef;
                // make sure to release the CF objects
                CFRelease(promisedTypeRef);
                CFRelease(OSTypeRef);
            }
        }
        
        if (!fileType) {
            // try to use the file type
            fileType = fileWrapper.fileAttributes[NSFileType];
        }
        
        NSFilePromiseProvider *filePromise = [[NSFilePromiseProvider alloc] initWithFileType:fileType
                                                                                    delegate:self];
        
        [pboard clearContents];
        
        [pboard writeObjects:@[filePromise]];
        
        return YES;
    }
    
//    if ([type isEqualToString:NSFilesPromisePboardType]) {
//        // must provide a file promise
//
//        // get the file wrapper
//        NSFileWrapper *fileWrapper = [attachment fileWrapper];
//
//        if (fileWrapper) {
//            // get the extension of the wrapper filename
//            NSString *ext = [[[attachment fileWrapper] preferredFilename] pathExtension];
//            if ([ext length] > 0) {
//                // use the extension to get the appropriate UTI
//                CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, (__bridge CFStringRef)ext, NULL);
//                // store the promise into the pasteboard property list
//                [pboard setPropertyList:@[(__bridge NSString *)promisedTypeRef]
//                                forType:NSFilesPromisePboardType];
//                // make sure to release the CF object
//                CFRelease(promisedTypeRef);
//                // done
//                return YES;
//            }
//
//            // try to use the HFS file type to get the appropriate UTI
//            NSNumber *HFSType = fileWrapper.fileAttributes[NSFileHFSTypeCode];
//            if (HFSType) {
//                CFStringRef OSTypeRef = UTCreateStringForOSType(HFSType.unsignedIntValue);
//                CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassOSType, OSTypeRef, NULL);
//                // store the promise into the pasteboard property list
//                [pboard setPropertyList:@[(__bridge NSString *)promisedTypeRef]
//                                forType:NSFilesPromisePboardType];
//                // make sure to release the CF objects
//                CFRelease(promisedTypeRef);
//                CFRelease(OSTypeRef);
//                // done
//                return YES;
//
//            }
//
//            // try to use the file type
//            NSString *fileType = fileWrapper.fileAttributes[NSFileType];
//            if (fileType) {
//                // store the promise into the pasteboard property list
//                [pboard setPropertyList:@[fileType]
//                                forType:NSFilesPromisePboardType];
//                // done
//                return YES;
//            }
//
//        }
//
//    }
    
	
	// nobody handled it
	return NO;
    
}

- (NSFileWrapper *)selectedFileWrapper
{
    NSRange selectedRange = [self selectedRange];
    if (selectedRange.length != 1) {
        return nil;
    }
        
    // selected range is 1 character
    
    if (![[self textStorage] containsAttachments]) {
        return nil;
    }
            
    // we got attachments, check if one is currently selected
    NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
                                                         atIndex:selectedRange.location
                                                  effectiveRange:NULL];
    if (!attachment) {
        return nil;
    }

    // got the selected attachment, get the file wrapper of the attachment
    NSFileWrapper *fileWrapper = [attachment fileWrapper];
    
    return fileWrapper;
}

- (NSString *)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
                  fileNameForType:(NSString *)fileType
{
    NSFileWrapper *fileWrapper = [self selectedFileWrapper];
    
//    NSRange selectedRange = [self selectedRange];
//    if (selectedRange.length != 1) {
//        return nil;
//    }
//
//    // selected range is 1 character
//
//    if (![[self textStorage] containsAttachments]) {
//        return nil;
//    }
//
//    // we got attachments, check if one is currently selected
//    NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
//                                                         atIndex:selectedRange.location
//                                                  effectiveRange:NULL];
//    if (!attachment) {
//        return nil;
//    }
//
//    // got the selected attachment, get the file wrapper of the attachment
//    NSFileWrapper *fileWrapper = [attachment fileWrapper];
    if (!fileWrapper) {
        return nil;
    }
    
    // got the file wrapper, get its file name
    NSString *fileName = [fileWrapper preferredFilename];
    if (!fileName) {
        return nil;
    }
    
    return fileName;
    
}

- (void)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
          writePromiseToURL:(NSURL *)url
          completionHandler:(void (^)(NSError *errorOrNil))completionHandler
{
    NSFileWrapper *fileWrapper = [self selectedFileWrapper];

    // try to avoid overwrite existing files
//    NSFileManager *fileManager = [[NSFileManager alloc] init];
    
    
    // ask the wrapper to write the file
    NSError *error;
    [fileWrapper writeToURL:url
                        options:NSFileWrapperWritingAtomic
            originalContentsURL:nil
                      error:&error];
    
    completionHandler(error);
}


//- (NSArray *)namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination
//{
//	
//	// we have to fulfill our file promises
//    NSArray *namesArray = nil;
//    
//	NSRange selectedRange = [self selectedRange];
//	if (selectedRange.length != 1) {
//        return nil;
//    }
//		
//    // selected range is 1 character
//    
//    if (![[self textStorage] containsAttachments]) {
//        return nil;
//    }
//			
//    // we got attachments, check if one is currently selected
//    NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
//                                                         atIndex:selectedRange.location
//                                                  effectiveRange:NULL];
//    if (!attachment) {
//        return nil;
//    }
//
//    // got the selected attachment, get the file wrapper of the attachment
//    NSFileWrapper *fileWrapper = [attachment fileWrapper];
//    if (!fileWrapper) {
//        return nil;
//    }
//    
//    // got the file wrapper, get its file name
//    NSString *fileName = [fileWrapper preferredFilename];
//    if (!fileName) {
//        return nil;
//    }
//    
//    // try to avoid overwrite existing files
//    NSFileManager *fileManager = [[NSFileManager alloc] init];
//    
//    // get an unique name for the file
//    fileName = [fileManager uniqueFileName:fileName forPath:[dropDestination path]];
//    
//    // build an URL for the file
//    NSString *filePath = [[dropDestination path] stringByAppendingPathComponent:fileName];
//    NSURL *exportedFileURL = [NSURL fileURLWithPath:filePath isDirectory:fileWrapper.isDirectory];
//    
//    // ask the wrapper to write the file
//    if ([fileWrapper writeToURL:exportedFileURL
//                        options:NSFileWrapperWritingAtomic
//            originalContentsURL:nil
//                          error:nil]) {
//        
//        namesArray = [NSArray arrayWithObject:fileName];
//        
//    }
//    
//	return namesArray;
//	
//}

//- (void)updateDraggingItemsForDrag:(id<NSDraggingInfo>)sender
//{
//    
////    [super updateDraggingItemsForDrag:sender];
//    
//}

@end

@implementation NPTextScrollView

- (void)tile
{
    [super tile];
    
    if (!NSEdgeInsetsEqual(self.contentInsets, NSEdgeInsetsZero)) {
        NSSize clipSize = self.contentView.frame.size;
        clipSize.height -= (self.contentInsets.bottom + self.contentInsets.top);
        [self.contentView setFrameSize:clipSize];
    }
//    if (self.hasHorizontalRuler &&
//        self.rulersVisible &&
//        !NSEdgeInsetsEqual(self.contentInsets, NSEdgeInsetsZero)) {
//        NSRect clipFrame = self.contentView.frame;
//        CGFloat topOffset = clipFrame.origin.y;
//        topOffset += self.horizontalRulerView.bounds.size.height;
//        clipFrame.origin.y += topOffset;
//        clipFrame.size.height -= topOffset;
//        [self.contentView setFrame:clipFrame];
//    }
    
}

@end
