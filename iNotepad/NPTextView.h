//
//  NPTextView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPImageViewController.h"

// expand delegate protocol
/*!
 Delegate protocol for the NPTextView class expanding the NSTextViewDelegate protocol.
 */
@protocol NPTextViewDelegate <NSTextViewDelegate>

/*!
 Required delegate method asking for the name of the note whose content is being displayed in the text view, useful to print a page header.
 */
- (NSString *)currentNoteName;

/*!
 Required delegate method to commit user changes.
 @result
 YES if the delegate was able to commit the changes
 */
- (BOOL)commitTextViewEditing:(NSTextView *)textView;

/*!
 Required delegate method to discard user changes.
 */
- (void)discardTextViewEditing:(NSTextView *)textView;

@optional
/*!
 Optional method to inform the delegate that the text view has got the focus.
 */
- (BOOL)becomeFirstResponder:(NSResponder *)responder;

/*!
 Optional method to inform the delegate that the text view has lost the focus.
 */
- (BOOL)resignFirstResponder:(NSResponder *)responder;

@end

/*!
 NSTextView subclass to display and edit the text contents of a Note object.
 */
@interface NPTextView : NSTextView <NPImageViewControllerDelegate, NSEditor, NSFilePromiseProviderDelegate>

/*!
 A delegate object conforming to the NPTextViewDelegate protocol.
 */
@property (weak) id<NPTextViewDelegate> delegate;

#pragma mark - editing support

/*!
 End any editing in progress, this implementation will accomplish it by giving up the first responder status.
 */
- (BOOL)endEditing;

// image editing support

/*!
 Returns the controller handling the editing of images attached to the text, if any.
 */
- (NPImageViewController *)editingViewController;

/*!
 Public method to get the image text attachment cell at the passed index, if any.
 @param charIndex
 The index position inside the text of the text attachment cell that should hold the image.
 @result
 The NSTextAttachmentCell holding an image or nil if none is found.
 */
- (NSTextAttachmentCell *)imageCellAtIndex:(NSUInteger)charIndex;

/*!
 Method to handle the editing of images attached to the text.
 @param image
 The image we want to edit.
 @param cell
 The text attachment cell that is displaying the image.
 @param cellFrame
 The rect used to display the image.
 @param charIndex
 The index position of the image inside the text.
 */
- (void)editImage:(NSImage *)image
          forCell:(NSTextAttachmentCell *)cell
           inRect:(NSRect)cellFrame
          atIndex:(NSUInteger)charIndex;

/*!
 Returns yes if the passed index contains an image attachment cell.
 */
- (BOOL)hasImageAtIndex:(NSUInteger)charIndex;

/*!
 Checks the current selected range to see if it holds an image.
 @result 
 A NSNumber object representing the index of the image attachment cell or nil if none is found.
 */
- (NSNumber *)indexOfSelectedImage;

// selection persistence support
/*!
 Save the current selection range and scroll position internally so they can be restored later.
 */
- (void)saveSelection;

/*!
 Restore the previously saved selection range and scroll position.
 */
- (void)loadSelection;

/*!
 Utility method to set the attributed string of our text storage.
 */
- (void)setAttributedString:(NSAttributedString *)attributedString;

/*!
 Utility method to set the style attributes in a range of text.
 */
- (void)setTextAttributes:(NSDictionary *)attributes inRange:(NSRange)range;

/*!
 Utility method to set the style attributes of our selected text.
 */
- (void)setSelectedTextAttributes:(NSDictionary *)attributes;

/*!
 Edit the image located at the index passed as NSNumber in the represented object of the sender.
 */
- (IBAction)editImage:(id)sender;

#pragma mark - zooming support

- (void)zoomToFactor:(CGFloat)factor;

/*!
 Current scale factor
 */
@property (nonatomic) CGFloat zoomFactor;

@end

@interface NPTextScrollView : NSScrollView

@end

