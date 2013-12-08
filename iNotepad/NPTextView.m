//
//  NPTextView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTextView.h"

@interface NPTextView ()

- (void)setImage:(NSImage *)image forCell:(NSTextAttachmentCell *)cell atIndex:(NSUInteger)charIndex;

@property (strong, nonatomic) NPImageViewController *imageViewController;


@end

@implementation NPTextView

@dynamic delegate;

// notify our delegate of our responder status
- (BOOL)becomeFirstResponder
{
    
    BOOL result = [super becomeFirstResponder];
    
	if (result) {
		if ([self.delegate respondsToSelector:@selector(becomeFirstResponder:)]) {
			result = [self.delegate becomeFirstResponder:self];
		}		
	}
	
	return result;
	
}

- (BOOL)resignFirstResponder
{
    
    BOOL result = [super resignFirstResponder];
	
	if (result) {
		if ([self.delegate respondsToSelector:@selector(resignFirstResponder:)]) {
			result = [self.delegate resignFirstResponder:self];
		}
	}
	
	return result;
	
}

// image editing support
#pragma mark - Image View delegate

- (void)imageViewControllerDidClose:(NPImageViewController *)controller
{
    
    self.imageViewController = nil;
    
}

- (void)imageViewController:(NPImageViewController *)controller
                editedImage:(NSImage *)image
                contextInfo:(NSDictionary *)contextInfo
{
    
    [self setImage:image
           forCell:contextInfo[@"cell"]
           atIndex:[contextInfo[@"charIndex"] integerValue]];
    
}

- (void)editImage:(NSImage *)image forCell:(NSTextAttachmentCell *)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
    if (!self.imageViewController) {
        self.imageViewController = [[NPImageViewController alloc] init];
    }
    
    self.imageViewController.delegate = self;
    
    [self.imageViewController editImage:image
                               fromView:self
                                inFrame:cellFrame
                            contextInfo:@{@"cell": cell, @"charIndex" : @(charIndex)}];
    
}

- (void)setImage:(NSImage *)image forCell:(NSTextAttachmentCell *)cell atIndex:(NSUInteger)charIndex
{
    
    NSData *data = image.TIFFRepresentation;
    
    NSFileWrapper *fileWrapper = [[NSFileWrapper alloc] initRegularFileWithContents:data];
    fileWrapper.preferredFilename = cell.attachment.fileWrapper.preferredFilename;
    
    NSTextAttachment *attachment = [[NSTextAttachment alloc] initWithFileWrapper:fileWrapper];
    
    NSAttributedString *imageString = [NSAttributedString attributedStringWithAttachment:attachment];
    
    NSRange range = NSMakeRange(charIndex, 1);
    if ([self shouldChangeTextInRange:range replacementString:imageString.string]) {
        [self.textStorage replaceCharactersInRange:NSMakeRange(charIndex, 1) withAttributedString:imageString];
        [self didChangeText];
    }
    
}

// Print support
- (NSAttributedString *)pageHeader
{
    
	// provide a properly formatted page header for print
	NSAttributedString *header = [super pageHeader];
    
	if ([[self delegate] respondsToSelector:@selector(currentNoteName)]) {
		NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
		[dateFormatter setTimeStyle:NSDateFormatterNoStyle];
		[dateFormatter setDateStyle:NSDateFormatterLongStyle];
		[dateFormatter setLocale:[NSLocale currentLocale]];
		NSString *dateString = [dateFormatter stringFromDate:[NSDate date]];
		header = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@\t\t%@", [self.delegate currentNoteName], dateString]
                                                 attributes:[header attributesAtIndex:0 effectiveRange:NULL]];
	}
	
	return header;
	
}

// drag overrides
- (NSArray *)writablePasteboardTypes
{
    
	NSMutableArray *types = [[super writablePasteboardTypes] mutableCopy];
    
	// make a file from attachment if selected alone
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
						[types addObject:NSTIFFPboardType];
					}
				}
                
				if ([attachment fileWrapper]) {
					// attachment represents a file, add file promise to pasteboard
					[types addObject:NSFilesPromisePboardType];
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
	if (selectedRange.length == 1) {
		// our selection is only 1 char long
		if ([[self textStorage] containsAttachments]) {
			// we got attachments, check if one is currently selected
			NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
																 atIndex:selectedRange.location
														  effectiveRange:NULL];
			
			if (attachment) {
				
				if ([type isEqualToString:NSTIFFPboardType]) {
					
					id <NSTextAttachmentCell> cell = [attachment attachmentCell];
					
					if ([cell isKindOfClass:[NSCell class]]) {
						if ([(NSCell *)cell image]) {
							// get the attachment image
							NSImage *image = [(NSCell *)cell image];
							if (image) {
								[pboard setData:[image TIFFRepresentation] forType:NSTIFFPboardType];
								return YES;
							}
						}
					}
				}
				
				if ([type isEqualToString:NSFilesPromisePboardType]) {
					NSFileWrapper *fileWrapper = [attachment fileWrapper];
					if (fileWrapper) {
						// get the file wrapper
						NSString *ext = [[[attachment fileWrapper] preferredFilename] pathExtension];
						if ([ext length] > 0) {
							CFStringRef promisedTypeRef = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, (__bridge CFStringRef)ext, NULL);
							[pboard setPropertyList:[NSArray arrayWithObject:(__bridge NSString *)promisedTypeRef]
											forType:NSFilesPromisePboardType];
							CFRelease(promisedTypeRef);
							return YES;
						}
					}
				}
				
			}
			
		}
		
	}
	
	// nobody handled it
	return NO;
    
}

- (NSArray *)namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination
{
	
	// we have to fulfill our file promises
    NSArray *namesArray = nil;
    
	NSRange selectedRange = [self selectedRange];
	if (selectedRange.length == 1) {
		
		if ([[self textStorage] containsAttachments]) {
			
			NSTextAttachment *attachment = [[self textStorage] attribute:NSAttachmentAttributeName
																 atIndex:selectedRange.location
														  effectiveRange:NULL];
			
			if (attachment) {
				NSFileWrapper *fileWrapper = [attachment fileWrapper];
				if (fileWrapper) {
					NSString *fileName = [[fileWrapper preferredFilename] stringByDeletingPathExtension];
					NSString *ext = [[fileWrapper preferredFilename] pathExtension];
					
					if (fileName) {
						// try to avoid overwrite existing files
						NSFileManager *fileManager = [[NSFileManager alloc] init];
						
						if ([fileManager fileExistsAtPath:[[dropDestination path] stringByAppendingPathComponent:(ext ? [fileName stringByAppendingPathExtension:ext] : fileName)]]) {
							NSString *tempName;
							NSInteger i = 0;
							do {
								i++;
								tempName = [NSString stringWithFormat:@"%@ %ld", fileName, (long)i];
							} while ([fileManager fileExistsAtPath:[[dropDestination path] stringByAppendingPathComponent:(ext ? [tempName stringByAppendingPathExtension:ext] : tempName)]]);
							fileName = tempName;
						}
												
						if (ext) {
							// add the extension if we got one
							fileName = [fileName stringByAppendingPathExtension:ext];
						}
						
						// in 10.6 replaced with write To URL
                        // we want to escape "?" so we do it if CF function
                        CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                                         (CFStringRef)fileName,
                                                                                         NULL,
                                                                                         CFSTR("?"),
                                                                                         kCFStringEncodingUTF8);
                        
						if ([fileWrapper writeToURL:[NSURL URLWithString:(__bridge NSString *)escapedURL
														   relativeToURL:dropDestination]
											options:NSFileWrapperWritingAtomic
								originalContentsURL:nil
											  error:NULL]) {
                            
							namesArray = [NSArray arrayWithObject:fileName];
							
						}
                        
                        // release the escapedURL
                        CFRelease(escapedURL);
                        
					}
				}
				
			}
			
		}
		
	}
	
	return namesArray;
	
}

@end
