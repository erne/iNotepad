//
//  NPNoteWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteWindowController.h"
#import "NPDocument.h"
#import "NPNote+Additions.h"
#import "NPImageViewController.h"

@interface NPNoteWindowController ()

// events handling
- (void)noteSelected:(NPNote *)note;
- (void)handleRulerUnitsChange:(NSNotification *)aNotification;

- (void)showMainWindow:(id)sender;
- (void)deleteNote;

@property (strong, nonatomic) NSDictionary *bindingInfo;
@property (strong, nonatomic) NSTextStorage *noteTextStorage;

@end

static void* const KVO_CONTEXT_NOTES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTES_SELECTION_CHANGED";

@implementation NPNoteWindowController

- (NSString *)windowNibName
{
    
    return @"NPNoteWindow";
    
}

//- (id)initWithWindow:(NSWindow *)window
//{
//    self = [super initWithWindow:window];
//    if (self) {
//        // Initialization code here.
//    }
//    
//    return self;
//}

// the designated initializer
- (id)initWithNote:(NPNote *)note
{
    
    if (note) {
        self = [super init];
        if (self) {
            self.noteItem = note;
        }
    }
    
    return self;
    
}

- (void)dealloc
{

    // nil the textView (unsafe_unretained)
    self.noteText = nil;

}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTES_SELECTION_CHANGED) {
        
        NSLog(@"New selection: %@", change[NSKeyValueChangeNewKey]);
        
        [self noteSelected:(NPNote *)change[NSKeyValueChangeNewKey]];
        
    }
    
}

- (void)windowDidLoad
{

    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
    self.noteTextStorage = self.noteText.textStorage;
    self.bindingInfo = [self.noteText infoForBinding:@"data"];
    
    // be sure to be in sync with main
    [self noteSelected:[[self document] selectedNote]];
    
    // observe for further selections
    [self.document addObserver:self
                    forKeyPath:@"selectedNote"
                       options:NSKeyValueObservingOptionNew
                       context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
    
	// Observe the ruler preferences change
    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(handleRulerUnitsChange:)
												 name:kRulerUnitsChangeNotification
											   object:nil];

	// get our document controller
//	NPDocument *document = [self document];
//	
//    // let's utilize the same text storage
//    id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
//
//    if (provider) {
//        [[self.noteText layoutManager] replaceTextStorage:provider.noteText.textStorage];
//    }
    
//	if (self.noteItem == [document selectedNote]) {
		// our note is currently being edited in main window
//		// let's utilize the same text storage
//        id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
        
//		[[self.noteText layoutManager] replaceTextStorage:[document noteTextStorage]];
		// get the current dirty status of the note
		//[self setNoteDirty:[document noteDirty]];
//    }
    
//	} else {
//        
//		// get the note data
//		id noteTextData = [document noteTextDataForNoteID:noteID];
//		
//		if ([noteTextData isKindOfClass:[NSAttributedString class]]) {
//			// we got a full formed attributed string, pass it to our text storage
//			[[noteText textStorage] setAttributedString:noteTextData];
//			// put the blink cursor at top
//			[noteText setSelectedRange:NSMakeRange(0, 0)];
//		} else {
//			// we got a simple text string, pass it to out text view
//			[noteText setString:noteTextData];
//			// make sure to use default style attributes
//			[noteText setTypingAttributes:[document defaultStringAttributes]];
//		}
//	}
	
    // text indent
	
	// give a margin of 5 pixels to the note text field
	[self.noteText setTextContainerInset:NSMakeSize(5, 8)];
    
    // text options
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
	[self.noteText setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
	[self.noteText setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
	[self.noteText setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
	[self.noteText setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
	[self.noteText setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
	[self.noteText setAutomaticTextReplacementEnabled:[userDefaults boolForKey:@"textReplacement"]];
	[self.noteText setAutomaticDashSubstitutionEnabled:[userDefaults boolForKey:@"smartDashes"]];
	[self.noteText setAutomaticSpellingCorrectionEnabled:[userDefaults boolForKey:@"autoCorrectSpelling"]];
		
	// get the close widget
	NSButton *closeButton = [[self window] standardWindowButton:NSWindowCloseButton];
	
	// assign it a custom action to handle option close
	[closeButton setAction:@selector(closeByWidget)];
	[closeButton setTarget:self];

}

- (NSString *)windowTitleForDocumentDisplayName:(NSString *)displayName
{
    
	// give our window a single note icon instead of that of a notepad DB document
	[[[self window] standardWindowButton:NSWindowDocumentIconButton] setImage:[NSImage imageNamed:@"SmallNote"]];
	// get the name of our note
	NSString *noteName = self.noteItem.noteTitle;
	if (!noteName) {
		// if nil it may be a new note, give it a temporary name
		noteName = NSLocalizedString(@"<New note>", @"<New note>");
	}
	// delete the path extension from the default display name passed (that of our notepad DB document file)
	// add an hyphen and our note name
	return [[displayName stringByDeletingPathExtension] stringByAppendingFormat:@" - %@", noteName];
    
}

- (void)setDocumentEdited:(BOOL)flag
{
    
	// this will be called by framework when any change is made to the whole document
	// we want to determine if this change affects our note
	[super setDocumentEdited:self.noteDirty];
	
}

- (void)objectDidBeginEditing:(id)editor
{
    
    NSLog(@"Window start editing");
    self.noteDirty = YES;
    [self.document objectDidBeginEditing:self];
    
}

- (void)objectDidEndEditing:(id)editor
{
    
    NSLog(@"Window end editing");
    self.noteDirty = NO;
    [self.document objectDidEndEditing:self];
//    self.selectedRange = self.noteText.selectedRange;
    
}

#pragma mark Methods

- (NPDocument *)document
{
    
	// get custom controller
	return (NPDocument *)[super document];
	
}

- (void)closeByWidget
{
    
	// we set this method as the action of the close widget of our window in the windowDidLoad method
	
	// when user closes our window by clicking the close widget holding the option key
	// we want to close only the subwindows related to the current notepad DB document

    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = (flags == NSAlternateKeyMask);

	if (optionPressed) {
		[[self document] closeAllNoteWindows];
		return;
	}
    
	// otherwise call super implementation
	[super close];
	
}

#pragma mark - Events handling

- (void)noteSelected:(NPNote *)note
{
    
    // handle text storage to sync with main window
    if (self.noteItem == note) {

        // editing the same note in main, let's sync it
        NPDocument *document = [self document];
        
        // get provider for appropriate storage
        id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
        
        if (self.noteText.textStorage != provider.noteText.textStorage) {
            // we're not currently synced, let's do it
            
            // save the current text selection
            NSRange selectedRange = self.noteText.selectedRange;
            
            // unbind current storage
            [self.noteText unbind:@"data"];
            
            // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
            [self.noteText setSelectedRange:NSMakeRange(0, 0)];
            // split text storage from layout manager
            [self.noteTextStorage removeLayoutManager:self.noteText.layoutManager];
            // stick the main window text storage into our layout manager
            [[self.noteText layoutManager] replaceTextStorage:provider.noteText.textStorage];
            // wait a moment so the text contents will be set
            double delayInSeconds = .1;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                // restore previous text selection
                @try {
                    [self.noteText setSelectedRange:selectedRange];
                }
                @catch (NSException *exception) {
                    NSLog(@"error setting selection: %@", exception.reason);
                }
            });
            
            // adopt same binding as provider
            NSDictionary *bindingInfo = [provider.noteText infoForBinding:@"data"];

            [self.noteText bind:@"data"
                       toObject:bindingInfo[NSObservedObjectKey]
                    withKeyPath:bindingInfo[NSObservedKeyPathKey]
                        options:bindingInfo[NSOptionsKey]];
            
            
        }
     
    } else {
                
        // editing a different note in main
        if (self.noteText.textStorage != self.noteTextStorage) {
            // we were synced, let's split
            
            // save the current text selection, this could be have been set to bottom by data bindings mechanism if note has been edited on main
            NSRange selectedRange = self.noteText.selectedRange;
            // unbind current storage
            [self.noteText unbind:@"data"];
        
            // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
            [self.noteText setSelectedRange:NSMakeRange(0, 0)];
            // split text storage from layout manager
           [self.noteText.textStorage removeLayoutManager:self.noteText.layoutManager];
            // make sure our text storage is up to date
            [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
            // stick our own text storage into our layout manager
            [[self.noteText layoutManager] replaceTextStorage:self.noteTextStorage];
            // restore previous text selection
            @try {
                [self.noteText setSelectedRange:selectedRange];
            }
            @catch (NSException *exception) {
                NSLog(@"error setting selection: %@", exception.reason);
            }

//            double delayInSeconds = .1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                @try {
//                    [self.noteText setSelectedRange:selectedRange];
//                }
//                @catch (NSException *exception) {
//                    NSLog(@"error detting selection: %@", exception.reason);
//                }
//            });
            
            // restore our local binding
            [self.noteText bind:@"data"
                       toObject:self.bindingInfo[NSObservedObjectKey]
                    withKeyPath:self.bindingInfo[NSObservedKeyPathKey]
                        options:self.bindingInfo[NSOptionsKey]];

//            double delayInSeconds = .1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                [self.noteText setSelectedRange:self.selectedRange];
//            });
            
        }
        
        
    }
    
}

- (void)handleRulerUnitsChange:(NSNotification *)aNotification
{
	
	// the prefs window will notify us for ruler units change
	[[[self.noteText enclosingScrollView] horizontalRulerView] setMeasurementUnits:[[aNotification userInfo] objectForKey:kRulerUnitsKey]];
	
}

#pragma mark - Note Data Provider Protocol

- (NSArray *)selectedNotes
{
    
    return @[self.noteItem];
    
}

- (NSView *)printView
{
        
    // CREATE THE PRINT VIEW
    
    // get the print info
    NSPrintInfo *printInfo = [[self document] printInfo];
    
    // get the frame from the printer setup
	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
    // init the print view
    NPTextView *printView = [[NPTextView alloc] initWithFrame:frameRect];
    printView.delegate = self;
    
    [printView setVerticallyResizable:YES];
    [printView setHorizontallyResizable:NO];
	
    // ADD THE TEXT
    
    // load the text storage into the print view
    [[printView textStorage] setAttributedString:self.noteText.textStorage];
    
    // Resize the print view to fit the added text
    // (Is this done automatically?)
    //    [printView sizeToFit];
    
    return printView;
    
}

#pragma mark Text View delegate

- (void)textView:(NSTextView *)aTextView doubleClickedOnCell:(id < NSTextAttachmentCell >)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
    NSLog(@"attachment: %@", cell.attachment);
    
    if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
        NSImage *image = [(NSTextAttachmentCell *)cell image];
        if (image) {
            // the cell has an image
            
            [self.document.undoManager removeAllActionsWithTarget:aTextView.textStorage];
            
            [self.noteText editImage:image
                             forCell:(NSTextAttachmentCell *)cell
                              inRect:cellFrame
                             atIndex:charIndex];
            
            return;
            
        }
    }
    
}

//- (NSRange)textView:(NSTextView *)textView willChangeSelectionFromCharacterRange:(NSRange)oldSelectedCharRange toCharacterRange:(NSRange)newSelectedCharRange
//{
//    
//    return newSelectedCharRange;
//    
//}

//- (void)textDidChange:(NSNotification *)aNotification
//{
//	
////	// set the dirty flag
////    self.noteDirty = YES;
//    [self.document updateNoteInfoForNotes:self.selectedNotes
//                             withProvider:self];
//	
//}

// NPTextViewDelegate method
- (NSString *)currentNoteName
{
    
    return self.noteItem.noteTitle;
    
}

//- (BOOL)resignFirstResponder:(NSResponder *)responder
//{
//    
//    self.selectedRange = self.noteText.selectedRange;
//    
//    return YES;
//    
//}

#pragma mark - Font Manager protocol

- (NSDictionary *)convertAttributes:(NSDictionary *)attributes
{
    
	// used by the changeAttributes method of NSTextView
	return self.document.defaultStringAttributes;
	
}

#pragma mark - Window delegate

- (void)windowDidBecomeMain:(NSNotification *)notification
{
    
    [self.document noteDataProviderDidBecomeMain:self];
    
}

- (void)windowDidResignMain:(NSNotification *)notification
{
    
    [self.document noteDataProviderDidResignMain:self];
    
}

//- (void)windowDidBecomeKey:(NSNotification *)notification
//{
//    
//    [self.document updateNoteInfoForNotes:self.selectedNotes
//                             withProvider:self];
//    
//}

- (void)windowDidResignKey:(NSNotification *)notification
{
  
    if (self.noteDirty) {
        [self objectDidEndEditing:self];
    }
    
//    [self.noteText.textStorage endEditing];
    
    [self.window makeFirstResponder:nil];
    [self.window makeFirstResponder:self.noteText];
    
//    [self.document saveDocument:self];
    
}

- (BOOL)window:(NSWindow *)window shouldDragDocumentWithEvent:(NSEvent *)event from:(NSPoint)dragImageLocation withPasteboard:(NSPasteboard *)pasteboard
{
	
	// use the content view of the window as a proxy to drag a file promise from the title bar document icon using self as source
	[[window contentView] dragPromisedFilesOfTypes:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
										  fromRect:NSMakeRect(dragImageLocation.x, dragImageLocation.y, 32, 32)
											source:self
										 slideBack:YES
											 event:event];
	
	return NO;
	
}

- (NSArray *)namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination
{
	
	// we're the drag source that will handle the drag of the title bar document icon
	NSMutableArray *exportedFilesNames = [[NSMutableArray alloc] initWithCapacity:1];
	
	// tell our document controller to do the heavy lifting
	[self.document exportNotes:[NSArray arrayWithObject:[self noteItem]]
                         toURL:dropDestination
            exportedFilesNames:exportedFilesNames];
	
	return exportedFilesNames;
    
}

- (BOOL)window:(NSWindow *)window shouldPopUpDocumentPathMenu:(NSMenu *)menu
{
    
	// Modify document path popup behavior
	NSMenuItem *documentItem = [menu itemAtIndex:0];
	// tell the document to show the main window
	[documentItem setTarget:self];
	[documentItem setAction:@selector(showMainWindow:)];
	
	// insert an indented item that will show our note in main window
	NSMenuItem *newItem = [[NSMenuItem alloc] initWithTitle:[[self window] title]
													 action:@selector(showNoteInMainWindow:)
											  keyEquivalent:@""];
	[newItem setTarget:self];
	[newItem setImage:[NSImage imageNamed:@"Note"]];
	[newItem setIndentationLevel:1];
	[newItem setState:(([self.document selectedNote] == self.noteItem) ? NSOnState : NSOffState)];
	[menu insertItem:newItem atIndex:1];
	
	return YES;
	
}

- (NSRect)windowWillUseStandardFrame:(NSWindow *)window defaultFrame:(NSRect)newFrame
{
	
	if ([[NSApp currentEvent] modifierFlags] & NSCommandKeyMask) {
		return newFrame;
	}
	
	// calculate the size of text
	NSRect bestFrame = [self.noteText.textStorage boundingRectWithSize:newFrame.size options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingOneShot];
	
	// get the content rect
	NSRect frame = [window contentRectForFrameRect:newFrame];
	double widthToAdd = newFrame.size.width - frame.size.width;
	double heightToAdd = newFrame.size.height - frame.size.height;
	// add some width and height to accomodate scrollers and things
	bestFrame.size.width += ([NSScroller scrollerWidth] + [self.noteText textContainerInset].width + widthToAdd);
	bestFrame.size.height += heightToAdd;
	// constrain in minimum size
	bestFrame.size.width = fmax(bestFrame.size.width, [window minSize].width);
	bestFrame.size.height = fmax(bestFrame.size.height, [window minSize].height);
	// deal with origin
	double minY = newFrame.origin.y + (newFrame.size.height - bestFrame.size.height);
	bestFrame.origin.y = fmax(0, fmin([window frame].origin.y + [window frame].size.height - bestFrame.size.height, minY));
	
	double minX = newFrame.origin.x + (newFrame.size.width - bestFrame.size.width);
	bestFrame.origin.x = fmax(0, fmin([window frame].origin.x, minX));
	
	return bestFrame;
	
}

- (void)windowWillClose:(NSNotification *)notification
{
    
	NPDocument *document = [self document];
//	if ([self noteDirty]) {
//		// save edited notes on close
//		[document saveDocument:self];
//	}
	
	if ([document selectedNote] != self.noteItem) {
		// if main window is not showing our note, remove all undos referring to it
		[[[self document] undoManager] removeAllActionsWithTarget:self.noteText.textStorage];
        
	}
    
    
    // remove observation
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    [document removeObserver:self
                  forKeyPath:@"selectedNote"
                     context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
    

	
}

- (NSUndoManager *)windowWillReturnUndoManager:(NSWindow *)window
{
    
    if (self.noteText.imageViewController.popoverVisible) {
        return self.noteText.imageViewController.undoManager;
    }
    
    return self.undoManager;
    
}

#pragma mark Utility methods
- (void)showMainWindow:(id)sender
{
    
	[[[self document] mainWindow] makeKeyAndOrderFront:sender];
	
}

- (void)deleteNote
{

    [self.document.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Delete Note", @"Delete Note Undo")];
	
	// ask the document controller to do the delete
	[[self document] deleteNotes:@[[self noteItem]]];
    
}

#pragma mark Actions

// NPTextViewDelegate method
- (IBAction)deleteCurrentNote:(id)sender {
	
	if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
		// no option key pressed, ask for confirmation
        [NSAlert showSheetModalForWindow:self.window
                                 message:NSLocalizedString(@"Do you want to delete the note contained in this window?", @"Delete Note in Window Message")
                         informativeText:nil
                              alertStyle:NSWarningAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Notes")]
                  suppressionButtonTitle:nil
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                  NSLog(@"button pressed %li", (long)buttonIndex);
                                   
                                   // delete notes from the store
                                   [self deleteNote];
                                   
                               }
                                onCancel:^{
                                    NSLog(@"cancelled");
                                    // do nothing
                                    
                                }];
        
    } else {
        
		// option key pressed, ask no question
		[self deleteNote];
        
	}
	
}

- (IBAction)showNoteInMainWindow:(id)sender {
	
	// ask our custom document controller to select our note
	[[self document] showNoteInMainWindowList:self.noteItem];
	
	// shift click prevents to bring main to front
	if (([[NSApp currentEvent] modifierFlags] & NSShiftKeyMask) == NO) {
		[self showMainWindow:sender];
	}
    
	// option click closes this window
	if ([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask) {
		[self close];
	}
	
}

- (IBAction)exportCurrentNote:(id)sender
{
    
	// our custom document controller will do the export
	NPDocument *document = [self document];
	[document exportNotes:[NSArray arrayWithObject:[self noteItem]]];
	
}

- (IBAction)setDefaultStyle:(id)sender {
    
	// invoke the changeAttributes method of NSTextView which in turn will invoke our convertAttributes method
	[self.noteText changeAttributes:self];
    
}

- (IBAction)resizeText:(id)sender {
    
	// use the standard tag for resizing text
	// to simulate this create a dummy control, set its tag appropriately and pass it as sender to the shared font manager
	NPTagMessenger *resizeMessenger = [[NPTagMessenger alloc] init];
	NSInteger clickedSegment = [sender selectedSegment];
	resizeMessenger.tag = [[sender cell] tagForSegment:clickedSegment];
	[[NSFontManager sharedFontManager] modifyFont:resizeMessenger];
	
}
@end
