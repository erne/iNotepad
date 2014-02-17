//
//  NPTextView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPImageViewController.h"

// expand delegate protocol
@protocol NPTextViewDelegate <NSTextViewDelegate>

- (NSString *)currentNoteName;
- (BOOL)commitTextViewEditing:(NSTextView *)textView;
- (void)discardTextViewEditing:(NSTextView *)textView;

@optional
- (BOOL)becomeFirstResponder:(NSResponder *)responder;
- (BOOL)resignFirstResponder:(NSResponder *)responder;

@end

@interface NPTextView : NSTextView <NPImageViewControllerDelegate>

@property (weak) id<NPTextViewDelegate> delegate;

@property (nonatomic) NSRange lastSelectedRange;
@property (nonatomic) NSPoint lastScrollPoint;
@property (nonatomic) BOOL loadingSelection;

// editor support
//@property (nonatomic) BOOL isEditing;
//@property BOOL isCommitted;
//@property (strong, nonatomic) id editorController;
//@property (strong, nonatomic) NSString *controllerPath;

@property (readonly) NPImageViewController *imageViewController;

// image editing support
- (void)editImage:(NSImage *)image forCell:(NSTextAttachmentCell *)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex;

// selection persistence support
- (void)saveSelection;
- (void)loadSelection;

- (void)setAttributedString:(NSAttributedString *)attributedString;

@end
