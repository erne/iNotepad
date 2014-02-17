//
//  NPNoteWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteWindowController.h"
#import "NSWindow+Additions.h"
#import "NPDocument.h"
#import "NPNote+Additions.h"
#import "NPImageViewController.h"
#import "NPEditor.h"

@interface NPNoteWindowController ()

- (void)setTextStorage:(NSTextStorage *)textStorage infoDictionary:(NSDictionary *)infoDictionary;
- (void)selectRange:(NSRange)range;

- (void)saveNoteWindowState;
//- (void)saveSelectionRange;
//- (void)saveWindowFrame;

// events handling
- (void)willSelectNote;
- (void)noteSelected:(id)note syncSelection:(BOOL)syncSelection;
- (void)handleRulerUnitsChange:(NSNotification *)aNotification;
- (void)undoManagerWillUndo:(NSNotification *)aNotification;
- (void)undoManagerWillRedo:(NSNotification *)aNotification;
- (void)undoManagerDidUndo:(NSNotification *)aNotification;
@property BOOL undoing;

- (void)showMainWindow:(id)sender;
- (void)deleteNote;

//@property (strong, nonatomic) NSDictionary *bindingInfo;
@property (strong, nonatomic) NSTextStorage *noteTextStorage;
@property (strong, nonatomic) NSMutableArray *registeredEditors;
@property (strong, nonatomic) NPEditor *editor;

@end

static void* const KVO_CONTEXT_NOTE_STYLES_CHANGED = (void *)@"KVO_CONTEXT_NOTE_STYLES_CHANGED";
static void* const KVO_CONTEXT_NOTES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_TEXT_OPTIONS_CHANGED = (void *)@"KVO_CONTEXT_TEXT_OPTIONS_CHANGED";
static void* const KVO_CONTEXT_TEXT_STORAGE_CHANGED = (void *)@"KVO_CONTEXT_TEXT_STORAGE_CHANGED";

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
            self.registeredEditors = [NSMutableArray array];
            [note addObserver:self
                   forKeyPath:@"noteStyles"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_NOTE_STYLES_CHANGED];
            
            NSUndoManager *undoManager = self.document.managedObjectContext.undoManager;
            
            [[NSNotificationCenter defaultCenter] addObserver:self
                                                     selector:@selector(undoManagerWillUndo:)
                                                         name:NSUndoManagerWillUndoChangeNotification
                                                       object:undoManager];

            [[NSNotificationCenter defaultCenter] addObserver:self
                                                     selector:@selector(undoManagerWillRedo:)
                                                         name:NSUndoManagerWillRedoChangeNotification
                                                       object:undoManager];

            [[NSNotificationCenter defaultCenter] addObserver:self
                                                     selector:@selector(undoManagerDidUndo:)
                                                         name:NSUndoManagerDidUndoChangeNotification
                                                       object:undoManager];

            [[NSNotificationCenter defaultCenter] addObserver:self
                                                     selector:@selector(undoManagerDidUndo:)
                                                         name:NSUndoManagerDidRedoChangeNotification
                                                       object:undoManager];

//            self.noteController = [[NSObjectController alloc] initWithContent:note];
//            self.noteController.entityName = [[note entity] name];
//            self.noteController.managedObjectContext = [note managedObjectContext];
        }
    }
    
    return self;
    
}

- (void)dealloc
{
    
    // nil the textView (unsafe_unretained)
    self.noteTextView = nil;

}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_TEXT_OPTIONS_CHANGED) {
        
        BOOL value = [change[NSKeyValueChangeNewKey] boolValue];
        
        if ([keyPath isEqualToString:@"smartCopyPaste"]) {
            
            [self.noteTextView setSmartInsertDeleteEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartQuotes"]) {
            
            [self.noteTextView setAutomaticQuoteSubstitutionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartLinks"]) {
            
            [self.noteTextView setAutomaticLinkDetectionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"checkSpelling"]) {
            
            [self.noteTextView setContinuousSpellCheckingEnabled:value];
            
        } else if ([keyPath isEqualToString:@"checkGrammar"]) {
            
            [self.noteTextView setGrammarCheckingEnabled:value];
            
        } else if ([keyPath isEqualToString:@"textReplacement"]) {
            
            [self.noteTextView setAutomaticTextReplacementEnabled:value];
            
        } else if ([keyPath isEqualToString:@"smartDashes"]) {
            
            [self.noteTextView setAutomaticDashSubstitutionEnabled:value];
            
        } else if ([keyPath isEqualToString:@"autoCorrectSpelling"]) {
            
            [self.noteTextView setAutomaticSpellingCorrectionEnabled:value];
            
        }
        
    } else if (context == KVO_CONTEXT_NOTES_SELECTION_CHANGED) {
        
//        NSLog(@"New selection: %@", change[NSKeyValueChangeNewKey]);
        
        BOOL selectionWillChange = [change[NSKeyValueChangeNotificationIsPriorKey] boolValue];
        
        if (selectionWillChange) {

            [self willSelectNote];

        } else {
            
            [self noteSelected:change[NSKeyValueChangeNewKey] syncSelection:NO];
            
        }

    } else if (context == KVO_CONTEXT_NOTE_STYLES_CHANGED) {
        
//        NSData *styleData = change[NSKeyValueChangeNewKey];
        
        if (self.undoing) {
            id newValue = change[NSKeyValueChangeNewKey];
            
            if (newValue != [NSNull null]) {
                NSAttributedString *selectedNoteAttributedString = [[NSAttributedString alloc] initWithRTFD:newValue documentAttributes:NULL];
                
                if (!selectedNoteAttributedString) {
                    selectedNoteAttributedString = [[NSAttributedString alloc] initWithRTF:newValue documentAttributes:NULL];
                }
                
                //            NSAttributedString *selectedNoteAttributedString = newValue; //[[self selectedNote] attributedString];
                
                // not comparable since attachment ids will always differ…
                //            if (selectedNoteAttributedString && ![self.noteText.attributedString isEqualToAttributedString:selectedNoteAttributedString]) {
                
                if (selectedNoteAttributedString) {
                    [self.noteTextView saveSelection];
                    [self.noteTextView setAttributedString:selectedNoteAttributedString];
                    [self.noteTextView loadSelection];
                }
                
            }
        }

//        NSAttributedString *noteItemAttributedString = change[NSKeyValueChangeNewKey]; //self.noteItem.attributedString;
//        
//        if (![self.noteText.attributedString isEqualToAttributedString:noteItemAttributedString]) {
//            [self.noteText setAttributedString:noteItemAttributedString];
//        }
        
    }
    
//    } else if (context == KVO_CONTEXT_TEXT_STORAGE_CHANGED) {
//        
//        NSLog(@"Text Storage changed");
//        
//        [object removeObserver:self
//                    forKeyPath:@"mutableString"
//                       context:KVO_CONTEXT_TEXT_STORAGE_CHANGED];
//        
//    }
    
}

- (void)windowDidLoad
{

    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
//    self.noteTextView.editorController = self;
    self.noteTextStorage = self.noteTextView.textStorage;
    [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
//    self.bindingInfo = [self.noteText infoForBinding:@"data"];
    
    // be sure to be in sync with main
    [self noteSelected:[[self document] selectedNote] syncSelection:YES];
    
    // observe text options
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults addObserver:self
                   forKeyPath:@"smartCopyPaste"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"smartQuotes"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"smartLinks"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"checkSpelling"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"checkGrammar"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"autoCorrectSpelling"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"textReplacement"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults addObserver:self
                   forKeyPath:@"smartDashes"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];

    // observe for further selections
    [self.document addObserver:self
                    forKeyPath:@"selectedNote"
                       options:NSKeyValueObservingOptionPrior | NSKeyValueObservingOptionNew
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
	[self.noteTextView setTextContainerInset:NSMakeSize(5, 8)];
    
    // text options
//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
	[self.noteTextView setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
	[self.noteTextView setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
	[self.noteTextView setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
	[self.noteTextView setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
	[self.noteTextView setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
	[self.noteTextView setAutomaticTextReplacementEnabled:[userDefaults boolForKey:@"textReplacement"]];
	[self.noteTextView setAutomaticDashSubstitutionEnabled:[userDefaults boolForKey:@"smartDashes"]];
	[self.noteTextView setAutomaticSpellingCorrectionEnabled:[userDefaults boolForKey:@"autoCorrectSpelling"]];
    
    [self.noteTextView setRulerVisible:[self.noteItem.windowRulerVisible boolValue]];
		
	// get the close widget
	NSButton *closeButton = [[self window] standardWindowButton:NSWindowCloseButton];
	
	// assign it a custom action to handle option close
	[closeButton setAction:@selector(closeByWidget)];
	[closeButton setTarget:self];

    // restore last window frame
    NSRect windowFrame = self.noteItem.windowFrame;
    if (!NSEqualRects(windowFrame, NSZeroRect)) {
        [self.window setFrame:windowFrame display:YES];
        // ensure window visibility
		[self.window validateWindowPosition];
    }
    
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

//- (void)setDocumentEdited:(BOOL)flag
//{
//    
//	// this will be called by framework when any change is made to the whole document
//	// we want to determine if this change affects our note
//	[super setDocumentEdited:self.noteDirty];
//	
//}

- (void)objectDidBeginEditing:(id)editor
{

    NSLog(@"Window start editing");
    [self.document objectDidBeginEditing:editor];
    [self.registeredEditors addObject:editor];

//    id object = [editor object];
//    if (object == self.noteText) {
//        self.noteText.isEditing = YES;
//    }
////    NPTextView *textView = (NPTextView *)[editor object];
////    textView.isEditing = YES;
//    self.noteDirty = YES;
////    [self.document objectDidBeginEditing:editor];
    
}

- (void)objectDidEndEditing:(id)editor
{
    
    NSLog(@"Window end editing");
    [self.document objectDidEndEditing:editor];
    
//    [editor commitEditing];

    [self.registeredEditors removeObject:editor];

//    id object = [editor object];
//    if (object == self.noteText) {
//        self.noteText.isEditing = NO;
//    }
////    NPTextView *textView = (NPTextView *)[editor object];
////    textView.isEditing = NO;
//    self.noteDirty = NO;
////    [self.document objectDidEndEditing:editor];
////    self.selectedRange = self.noteText.selectedRange;
    
}

#pragma mark Methods

//- (NPNote *)noteItem
//{
//    
//    return (NPNote *)self.noteController.content;
//    
//}

- (NPDocument *)document
{
    
	// get custom controller
	return (NPDocument *)[super document];
	
}

- (void)setTextStorage:(NSTextStorage *)textStorage infoDictionary:(NSDictionary *)infoDictionary
{
    
    NSRange selectedRange;
//    NSPoint scrollPoint;
    if (infoDictionary) {
        // get selection from info
        selectedRange = NSRangeFromString(infoDictionary[@"selectedRange"]);
//        scrollPoint = NSPointFromString(infoDictionary[@"scrollPoint"]);
    } //else {
//        // save the current text selection
//        [self.noteText saveSelection];
//    }
    
    // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
    [self.noteTextView setSelectedRange:NSMakeRange(0, 0)];
    // split text storage from layout manager
    [self.noteTextView.textStorage removeLayoutManager:self.noteTextView.layoutManager];
    // stick the passed text storage into our layout manager
    [[self.noteTextView layoutManager] replaceTextStorage:textStorage];
    
    // adopt same binding as provider
    //            NSDictionary *bindingInfo = [provider.noteText infoForBinding:@"data"];
    //
    //            [self.noteText bind:@"data"
    //                       toObject:bindingInfo[NSObservedObjectKey]
    //                    withKeyPath:bindingInfo[NSObservedKeyPathKey]
    //                        options:bindingInfo[NSOptionsKey]];
    
    // wait a moment so the text contents will be set
    double delayInSeconds = .15;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
    
        if (infoDictionary) {
            // restore the current text selection
            @try {
                //                        [provider.noteText setSelectedRange:selectedRange];
                //                        [provider.noteText scrollPoint:scrollPoint];
                [self selectRange:selectedRange];
//                [self.noteTextView setSelectedRange:selectedRange];
//                [self.noteTextView scrollRangeToVisible:selectedRange];
            }
            @catch (NSException *exception) {
                NSLog(@"error setting selection: %@", exception.reason);
            }
            
        } else {
            
            // restore previous text selection
            [self.noteTextView loadSelection];
            
        }
        
    });
    
}

- (void)selectRange:(NSRange)range
{
    
    if (!NSEqualRanges(range, NSNotFoundRange)) {
        // passed range is to be checked
        @try {
            NSInteger textLength = self.noteTextView.string.length;
            if (textLength < range.location + range.length) {
                // invalid range, out of text length boundaries
                return;
            }
            
            // select the range in the Note text
            self.noteTextView.selectedRange = range;
            
            // make it visible to the user
            [self.noteTextView scrollRangeToVisible:range];
            
        }
        @catch (NSException *e) {
            // something wrong, just put selection on top
            if ([e.name isEqualToString:NSRangeException]) {
                self.noteTextView.selectedRange = NSMakeRange(0, 0);
            }
        }
    }
	
}

- (void)saveNoteWindowState
{
    
    NPNote *note = self.noteItem;

    NSManagedObjectContext *managedObjectContext = self.document.managedObjectContext;
    // we don't want this actions to be registered by the undo system
    [managedObjectContext processPendingChanges];
    [managedObjectContext.undoManager disableUndoRegistration];

    note.windowFrame = self.window.frame;
    
    note.windowRulerVisible = @(self.noteTextView.isRulerVisible);

    // save right away
    [managedObjectContext save:nil];
    
    [managedObjectContext processPendingChanges];
    [managedObjectContext.undoManager enableUndoRegistration];


}

//- (void)saveSelectionRange
//{
//    
//    NSRange selectedRange = self.noteTextView.selectedRange;
//    NPNote *note = self.noteItem;
//    
//    if (!NSEqualRanges(selectedRange, note.selectedRange)) {
//        
//        NSManagedObjectContext *managedObjectContext = self.document.managedObjectContext;
//        // we don't want this action to be registered by the undo system
//        [managedObjectContext processPendingChanges];
//        [managedObjectContext.undoManager disableUndoRegistration];
//        
//        note.windowSelectedRange = selectedRange;
//        // save right away
//        [managedObjectContext save:nil];
//        
//        [managedObjectContext processPendingChanges];
//        [managedObjectContext.undoManager enableUndoRegistration];
//        
//    }
//    
//}
//
//- (void)saveWindowFrame
//{
//    
//    NSRect windowFrame = self.window.frame;
//    NPNote *note = self.noteItem;
//    
//    if (!NSEqualRects(windowFrame, note.windowFrame)) {
//        
//        NSManagedObjectContext *managedObjectContext = self.document.managedObjectContext;
//        // we don't want this action to be registered by the undo system
//        [managedObjectContext processPendingChanges];
//        [managedObjectContext.undoManager disableUndoRegistration];
//        
//        note.windowFrame = windowFrame;
//        // save right away
//        [managedObjectContext save:nil];
//        
//        [managedObjectContext processPendingChanges];
//        [managedObjectContext.undoManager enableUndoRegistration];
//        
//    }
//    
//}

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

- (void)providerTextDidChange:(NSNotification *)notification
{
    
    NSLog(@"Text did change");
    
    // first remove the observing
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:NSTextDidChangeNotification
                                                  object:notification.object];
    
    // time to set the storage
    [self setTextStorage:[notification.object textStorage] infoDictionary:nil];
    
}

- (void)willSelectNote
{
    
    [self.noteTextView saveSelection];
    
}

- (void)noteSelected:(id)note syncSelection:(BOOL)syncSelection
{
    
    // handle text storage to sync with main window
    if (self.noteItem == note) {

        // editing the same note in main, let's sync it
        NPDocument *document = [self document];
        
        // get provider for appropriate storage
        id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
        NSTextStorage *providerTextStorage = provider.noteTextView.textStorage;
        
        if (self.noteTextView.textStorage != providerTextStorage) {
            // we're not currently synced, let's do it
            
            // first check that the provider's text storage is up to date
//            if (![providerTextStorage isEqualToAttributedString:self.noteItem.attributedString]) {
//                
//                // not yet in sync, let's wait for the notification
//                [[NSNotificationCenter defaultCenter] addObserver:self
//                                                         selector:@selector(providerTextDidChange:)
//                                                             name:NSTextDidChangeNotification
//                                                           object:provider.noteText];
//                
////                [providerTextStorage addObserver:self
////                                      forKeyPath:@"mutableString"
////                                         options:NSKeyValueObservingOptionNew
////                                         context:KVO_CONTEXT_TEXT_STORAGE_CHANGED];
//            
//            } else {
            
            NSDictionary *infoDictionary = nil;
            
            if (syncSelection) {
                // get the text selection saved for the window
                NSRange selectedRange = provider.noteTextView.selectedRange;
//                NSPoint scrollPoint = provider.noteText.visibleRect.origin;
//                NSPoint scrollPoint = [provider.noteTextView convertPoint:provider.noteTextView.visibleRect.origin toView:provider.noteTextView.superview];
                infoDictionary = @{@"selectedRange": NSStringFromRange(selectedRange)};
//                , @"scrollPoint": NSStringFromPoint(scrollPoint)};
            }
            
            [self setTextStorage:providerTextStorage infoDictionary:infoDictionary];
            
//            }

//            NSRange selectedRange;
//            NSPoint scrollPoint;
//            if (syncSelection) {
//                // save the current text selection
//                selectedRange = provider.noteText.selectedRange;
//                scrollPoint = provider.noteText.visibleRect.origin;
//            } else {
////                [self.noteText saveSelection];
//            }
//            
//            // unbind current storage
////            [self.noteText unbind:@"data"];
//            
//            // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
//            [self.noteText setSelectedRange:NSMakeRange(0, 0)];
//            // split text storage from layout manager
//            [self.noteTextStorage removeLayoutManager:self.noteText.layoutManager];
//            // stick the main window text storage into our layout manager
//            [[self.noteText layoutManager] replaceTextStorage:provider.noteText.textStorage];
//            
//            // adopt same binding as provider
////            NSDictionary *bindingInfo = [provider.noteText infoForBinding:@"data"];
////
////            [self.noteText bind:@"data"
////                       toObject:bindingInfo[NSObservedObjectKey]
////                    withKeyPath:bindingInfo[NSObservedKeyPathKey]
////                        options:bindingInfo[NSOptionsKey]];
//            
//            // wait a moment so the text contents will be set
//            double delayInSeconds = .1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//
//                if (syncSelection) {
//                    // restore the current text selection
//                    @try {
////                        [provider.noteText setSelectedRange:selectedRange];
////                        [provider.noteText scrollPoint:scrollPoint];
//                        [self.noteText setSelectedRange:selectedRange];
//                        [self.noteText scrollRangeToVisible:selectedRange];
//                    }
//                    @catch (NSException *exception) {
//                        NSLog(@"error setting selection: %@", exception.reason);
//                    }
//                    
//                } else {
//                    
//                    // restore previous text selection
//                    [self.noteText loadSelection];
//                    
//                }
//
////                @try {
////                    [self.noteText setSelectedRange:selectedRange];
////                    [self.noteText scrollPoint:scrollPoint];
////                }
////                @catch (NSException *exception) {
////                    NSLog(@"error setting selection: %@", exception.reason);
////                }
//            });
            
        }
     
    } else {
                
        // editing a different note in main
        if (self.noteTextView.textStorage != self.noteTextStorage) {
            // we were synced, let's split
            
            // save the current text selection, this could be have been set to bottom by data bindings mechanism if note has been edited on main
//            [self.noteText saveSelection];
//            NSRange selectedRange = self.noteText.selectedRange;
//            NSPoint scrollPoint = self.noteText.visibleRect.origin;

            // unbind current storage
//            [self.noteText unbind:@"data"];
            
            // make sure our text storage is up to date
            [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
            // set the storage
            [self setTextStorage:self.noteTextStorage infoDictionary:nil];
        
//            // zero the text selection to avoid mismatch with new storage (likely temporarily holding different text)
//            [self.noteText setSelectedRange:NSMakeRange(0, 0)];
//            // split text storage from layout manager
//           [self.noteText.textStorage removeLayoutManager:self.noteText.layoutManager];
//            // make sure our text storage is up to date
//            [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
//            // stick our own text storage into our layout manager
//            [[self.noteText layoutManager] replaceTextStorage:self.noteTextStorage];
//            
//            // restore our local binding
////            [self.noteText bind:@"data"
////                       toObject:self.bindingInfo[NSObservedObjectKey]
////                    withKeyPath:self.bindingInfo[NSObservedKeyPathKey]
////                        options:self.bindingInfo[NSOptionsKey]];
//            
//            double delayInSeconds = .1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                // restore previous text selection
//                [self.noteText loadSelection];
////                @try {
////                    [self.noteText setSelectedRange:selectedRange];
////                    [self.noteText scrollPoint:scrollPoint];
////                }
////                @catch (NSException *exception) {
////                    NSLog(@"error setting selection: %@", exception.reason);
////                }
//            });
            
        }
        
        
    }
    
}

- (void)handleRulerUnitsChange:(NSNotification *)aNotification
{
	
	// the prefs window will notify us for ruler units change
	[[[self.noteTextView enclosingScrollView] horizontalRulerView] setMeasurementUnits:[[aNotification userInfo] objectForKey:kRulerUnitsKey]];
	
}

- (void)undoManagerWillUndo:(NSNotification *)aNotification
{
    
    // try to identify undo action target by name
    NSUndoManager *undoManager = [aNotification object];
    NSString *undoActionName = [undoManager undoActionName];
    NSString *undoPrefix = NSLocalizedString(@"Changes in Note", @"Undo Changes in Note");
    if (!NSEqualRanges([undoActionName rangeOfString:undoPrefix], NSNotFoundRange)) {
        self.undoing = YES;
    }
    
}

- (void)undoManagerWillRedo:(NSNotification *)aNotification
{
    
    // try to identify undo action target by name
    NSUndoManager *undoManager = [aNotification object];
    NSString *undoActionName = [undoManager redoActionName];
    NSString *undoPrefix = NSLocalizedString(@"Changes in Note", @"Undo Changes in Note");
    if (!NSEqualRanges([undoActionName rangeOfString:undoPrefix], NSNotFoundRange)) {
        self.undoing = YES;
    }
    
}

- (void)undoManagerDidUndo:(NSNotification *)aNotification
{
    
    self.undoing = NO;
    
}

#pragma mark - Note Data Provider Protocol

- (NSArray *)selectedNotes
{
    
    return @[self.noteItem]; //[self.noteController selectedObjects];
    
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
    [[printView textStorage] setAttributedString:self.noteTextView.textStorage];
    
    // Resize the print view to fit the added text
    // (Is this done automatically?)
    //    [printView sizeToFit];
    
    return printView;
    
}

#pragma mark Text View delegate

- (void)textView:(NSTextView *)aTextView doubleClickedOnCell:(id < NSTextAttachmentCell >)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
//    NSLog(@"attachment: %@", cell.attachment);
    
    if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
        NSImage *image = [(NSTextAttachmentCell *)cell image];
        if (image) {
            // the cell has an image
            
            [self.document.undoManager removeAllActionsWithTarget:aTextView.textStorage];
            
            [self.noteTextView editImage:image
                             forCell:(NSTextAttachmentCell *)cell
                              inRect:cellFrame
                             atIndex:charIndex];
            
            return;
            
        }
    }
    
}

- (BOOL)commitTextViewEditing:(NSTextView *)textView
{
    
    self.noteItem.attributedString = textView.attributedString;
//    self.noteItem.selectedRange = textView.selectedRange;
    
    return YES;
    
}

- (void)discardTextViewEditing:(NSTextView *)textView
{
    
    [textView.textStorage setAttributedString:self.noteItem.attributedString];
//    self.selectedNote.selectedRange = textView.selectedRange;
    
}

- (NPEditor *)editor
{
    
    if (!_editor) {
        NPEditor *editor = [[NPEditor alloc] init];
        editor.object = self.noteTextView;
        editor.objectPath = @"attributedString";
        editor.controller = self;
        editor.controllerPath = @"noteItem.attributedString";
        self.editor = editor;
    }
    
    return _editor;
    
}

- (void)textDidBeginEditing:(NSNotification *)aNotification
{
    
////    NPEditor *editor = [[NPEditor alloc] init];
////    editor.object = self.noteText;
////    editor.objectPath = @"attributedString";
////    editor.controller = self;
////    editor.controllerPath = @"noteItem.attributedString";
//    
//    NPEditor *editor = self.editor;
//    
//    editor.isEditing = YES;
//    editor.isCommitted = NO;

//    self.noteTextView.isEditing = YES;
//    self.noteTextView.isCommitted = NO;
    
    [self objectDidBeginEditing:self.noteTextView]; //editor]; //[aNotification object]];
    
//    NPMainWindow *window = (NPMainWindow *)self.window;
//    window.editingObject = self.noteText;
    
    //    self.noteBeingEdited = [self selectedNote];
    //    [self.notesController.notesToIncludeInFilter addObject:self.noteBeingEdited];
    
}

- (void)textDidEndEditing:(NSNotification *)aNotification
{
    
//    NSLog(@"ended editing");
    
//    NPEditor *editor = [[NPEditor alloc] init];
//    editor.object = self.noteText;
//    editor.objectPath = @"attributedString";
//    editor.controller = self;
//    editor.controllerPath = @"noteItem.attributedString";
    
    if ([self.registeredEditors containsObject:self.noteTextView]) { //self.editor]) {
        
//        NPEditor *editor = self.editor;
        
        [self.noteTextView commitEditing];
        
//        [self objectDidEndEditing:self.noteTextView]; //editor]; //[aNotification object]];
        
//        self.noteTextView.isEditing = NO;
//        editor.isEditing = NO;
        
    }
    
    //    [self.notesController.notesToIncludeInFilter removeObject:self.noteBeingEdited];
    //    self.noteBeingEdited = nil;
    
    //    if (aNotification.object == self.noteText) {
    //
    //        [self.managedObjectContext processPendingChanges];
    //        [self.managedObjectContext.undoManager disableUndoRegistration];
    //        self.lastEditedNote.selectedRange = self.noteText.selectedRange;
    //        [self.managedObjectContext processPendingChanges];
    //        [self.managedObjectContext.undoManager enableUndoRegistration];
    //        
    //    }
    
}

//- (BOOL)textShouldEndEditing:(NSText *)textObject
//{
//    
//    NSRange selectedRange = self.noteText.selectedRange;
//    
//    self.noteText.lastSelectedRange = selectedRange;
//    self.noteText.lastScrollPoint = textObject.visibleRect.origin; //[textObject convertPointToBacking:textObject.visibleRect.origin];
//    
////    if (!NSEqualRanges(selectedRange, [self selectedNote].selectedRange)) {
////        
////        [self.managedObjectContext processPendingChanges];
////        [self.managedObjectContext.undoManager disableUndoRegistration];
////        [self selectedNote].selectedRange = selectedRange;
////        [self.managedObjectContext processPendingChanges];
////        [self.managedObjectContext.undoManager enableUndoRegistration];
////        
////    }
//    
//    return YES;
//    
//}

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
    
    return [self noteItem].noteTitle;
    
}

//- (BOOL)resignFirstResponder:(NSResponder *)responder
//{
//    
//    if (responder == self.noteText) {
//        
//        NSRange selectedRange = self.noteText.selectedRange;
//        
//        self.noteText.lastSelectedRange = selectedRange;
//        self.noteText.lastScrollPoint = self.noteText.visibleRect.origin; //[textObject convertPointToBacking:textObject.visibleRect.origin];
//
//    }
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

//- (void)editor:(id)editor didCommit:(BOOL)didCommit contextInfo:(void  *)contextInfo
//{
//    
//    NSLog(@"Editor: %@ did commit: %@ with context: %@", editor, (didCommit ? @"YES" : @"NO"), contextInfo);
//    
//}

- (void)windowDidResignKey:(NSNotification *)notification
{
  
//    if (self.noteDirty) {
//        [self objectDidEndEditing:self];
//    }
    
//    [self.noteText.textStorage endEditing];
    
    [self.window makeFirstResponder:self.window];
    [self.window makeFirstResponder:self.noteTextView];
    
//    for (NPEditor *editor in self.registeredEditors) {
//        [editor commitEditing];
//        //        if (shouldSaveSelectionRange && (editor.object == self.noteText)) {
//        //            shouldSaveSelectionRange = NO;
//        //        }
//    }

//    if (self.noteText.isEditing) {
//        //   make sure here changes get saved
//        [self.window makeFirstResponder:self.window];
//
//    }
    
    // try to restore main window selection
//    id<NPNoteDataProvider> provider = [self.document noteDataProviderMatchingProvider:self];
//    if (provider) {
//        
//        [provider.noteText resetSelection];
//        
//    }
    
//    [self.window makeFirstResponder:self.noteText];
    
//    if (self.noteDirty) {
//        
//        [self.window makeFirstResponder:self.window];
////        NSDictionary *bindingInfo = [self.noteText infoForBinding:@"data"];
////        NSString *keyPath = bindingInfo[NSObservedKeyPathKey];
////        NSString __autoreleasing *key;
////        [[NSScanner scannerWithString:keyPath] scanUpToString:@"." intoString:&key];
////        NSController *controller = [bindingInfo[NSObservedObjectKey] valueForKey:key];
////        
////        [controller objectDidBeginEditing:self.noteText];
////        
////        [controller commitEditingWithDelegate:self
////                            didCommitSelector:@selector(editor:didCommit:contextInfo:)
////                                  contextInfo:@"NOTE_WINDOW_RESIGN"];
//
//    }
    
    
//    BOOL success = [controller commitEditing];
//    if (!success) {
//        NSBeep();
//    }
    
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
	NSRect bestFrame = [self.noteTextView.textStorage boundingRectWithSize:newFrame.size options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingOneShot];
	
	// get the content rect
	NSRect frame = [window contentRectForFrameRect:newFrame];
	double widthToAdd = newFrame.size.width - frame.size.width;
	double heightToAdd = newFrame.size.height - frame.size.height;
	// add some width and height to accomodate scrollers and things
	bestFrame.size.width += ([NSScroller scrollerWidth] + [self.noteTextView textContainerInset].width + widthToAdd);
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
    
    for (id editor in self.registeredEditors) {
        [editor commitEditing];
//        if (shouldSaveSelectionRange && (editor.object == self.noteText)) {
//            shouldSaveSelectionRange = NO;
//        }
    }

    [self saveNoteWindowState];
//    [self saveSelectionRange];
//    [self saveWindowFrame];
    
	NPDocument *document = [self document];
//	if ([self noteDirty]) {
//		// save edited notes on close
//		[document saveDocument:self];
//	}
	
//    [self.window makeFirstResponder:self.window];
    
	if ([document selectedNote] != self.noteItem) {
		// if main window is not showing our note, remove all undos referring to it
		[[[self document] undoManager] removeAllActionsWithTarget:self.noteTextView.textStorage];
        
	}
    
    // remove as observer
    [self.noteItem removeObserver:self
                       forKeyPath:@"noteStyles"];
    
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartCopyPaste"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartQuotes"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartLinks"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkSpelling"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkGrammar"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"autoCorrectSpelling"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"textReplacement"];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartDashes"];
    
    [self.document removeObserver:self
                       forKeyPath:@"selectedNote"];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    NSTextStorage *textStorage = self.noteTextView.textStorage;
    if (self.noteTextStorage == textStorage) {
        self.noteTextStorage = nil;
    } else {
        [textStorage removeLayoutManager:self.noteTextView.layoutManager];
    }
    
	
}

- (NSUndoManager *)windowWillReturnUndoManager:(NSWindow *)window
{
    
    if (self.noteTextView.imageViewController.popoverVisible) {
        return self.noteTextView.imageViewController.undoManager;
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
//                                  NSLog(@"button pressed %li", (long)buttonIndex);
                                   
                                   // delete notes from the store
                                   [self deleteNote];
                                   
                               }
                                onCancel:^{
//                                    NSLog(@"cancelled");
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
	[self.noteTextView changeAttributes:self];
    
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
