//
//  NPNoteWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteWindowController.h"
#import "NSWindow+Additions.h"
#import "NSToolbar+Additions.h"
#import "NPDocument.h"
#import "NPNote+Additions.h"
#import "NPImageViewController.h"
#import "NSAttributedString+Additions.h"
#import "NPBottomBarController.h"
#import "NPTagsController.h"
#import "NPClock.h"
#import "NSToolbar+Additions.h"
#import "NPPasteboardNote.h"

@interface NPNoteWindowController ()

/*!
 Private method to update the text storage used to display the Note object contents, useful to keep it in sync with the main window display.
 @param textStorage
 The text storage to be displayed in the Note text view.
 @param syncSelection
 A flag to determine if we want to sync the test selection with tha main window.
 */
- (void)setTextStorage:(NSTextStorage *)textStorage syncSelection:(BOOL)syncSelection; //infoDictionary:(NSDictionary *)infoDictionary;

/*!
 Private method to sync text selection with main window.
 */
- (void)syncSelection;

/*!
 Private method to select the passed text range.
 */
- (void)selectRange:(NSRange)range;

/*!
 Private method to save the state of the window into the Note object itself so that it can be remembered on next open.
 */
- (void)saveNoteWindowState;

// Sharing Handling
/*!
 Private method to get the current note selected text.
 */
- (NSAttributedString *)selectedString;

// events handling
/*!
 Private method called by the observation engine when another Note object is about to be selected in the Main window notes list.
 */
- (void)willSelectNote;

/*!
 Private method called by the observation engine when another Note object has been selected in the Main window notes list.
 */
- (void)noteSelected:(id)note syncSelection:(BOOL)syncSelection;

/*!
 Private method to handle the notification sent by the prefs window to advertise ruler units change.
 */
- (void)handleRulerUnitsChange:(NSNotification *)aNotification;

/*!
 Private method to handle the notification sent by note view to advertise zoom change.
 */
- (void)handleMagnifyTextView:(NSNotification *)aNotification;

/*!
 Private method to bring the Main document window to front.
 */
- (void)showMainWindow:(id)sender;

/*!
 Private method to delete the Note object we're displaying. This implementation will defer the job to the document.
 */
- (void)deleteNote;

// Zoom
- (void)updateZoomFactor:(CGFloat)zoomFactor;

- (void)updateZoomPopup:(NSPopUpButton *)popup withFactor:(CGFloat)zoomFactor;

///*!
// Our text storage back-up. It is the storage that will be displayed when our Note object is not the same as the one selected in the Main document window.
// */
//@property (strong, nonatomic) NSTextStorage *noteTextStorage;

/*!
 Editor support, store here any object that is being edited.
 */
@property (strong, nonatomic) NSMutableArray *registeredEditors;

/*!
 @var updateTimer
 
 Used to delay the info updates and increase responsivenes while typing.
 */
@property (strong, nonatomic) NSTimer *updateTimer;

@end

/*!
 Observation context constant to signal a change in the core data style storage of our Note object.
 */
static void* const KVO_CONTEXT_NOTE_STYLES_CHANGED = (void *)@"KVO_CONTEXT_NOTE_STYLES_CHANGED";

/*!
 Observation context constant to signal a selection change in the Notes list of the main document window.
 */
//static void* const KVO_CONTEXT_NOTES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTES_SELECTION_CHANGED";

///*!
// Observation context constant to signal a selection change in the Category list of the main document window.
// */
//static void* const KVO_CONTEXT_CATEGORY_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_CATEGORY_SELECTION_CHANGED";

/*!
 Observation context constant to signal a new text view option setting.
 */
static void* const KVO_CONTEXT_TEXT_OPTIONS_CHANGED = (void *)@"KVO_CONTEXT_TEXT_OPTIONS_CHANGED";

///*!
// Observation context constant to signal a new object value has been assigned to the categories token field.
// */
//static void* const KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED = (void *)@"KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED";

@implementation NPNoteWindowController

- (NSString *)windowNibName
{
    
    return @"NPNoteWindow";
    
}

// the designated initializer
- (id)initWithNote:(NPNote *)note
{
    
    if (note) {
        // a Note object is required
        
        self = [super init];
        
        if (self) {
            
            // store our note
            self.noteItem = note;
            
            // init an empty array for editors
            self.registeredEditors = [NSMutableArray array];
            
            // observe changes in the Note object core data stored styled text, will come in handy when we must keep our display in sync with data that may be changed by the undo/redo system
            [note addObserver:self
                   forKeyPath:@"noteStyles"
                      options:NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_NOTE_STYLES_CHANGED];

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
        // some text view option has been changed
        
        // get the bool value of the change
        id new = change[NSKeyValueChangeNewKey];
        if (![new respondsToSelector:@selector(boolValue)]) {
            // something wrong here, bail out
            return;
        }
        BOOL value = [new boolValue];
        
        // apply it to the proper option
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
        
//    } else if (context == KVO_CONTEXT_NOTES_SELECTION_CHANGED) {
//        // selection changed in the Notes list of the main document window
//        NSLog(@"Selection changed");
//        // get the prior key value
//        BOOL selectionWillChange = [change[NSKeyValueChangeNotificationIsPriorKey] boolValue];
//        
//        if (selectionWillChange) {
//
//            // another Note object is about to be selected in the Main window notes list
//            [self willSelectNote];
//
//        } else {
//            
//            // another Note object has been selected in the Main window notes list
//            [self noteSelected:change[NSKeyValueChangeNewKey] syncSelection:NO];
//            
//        }

    } else if (context == KVO_CONTEXT_NOTE_STYLES_CHANGED) {
        // the core data styled text store of our Note object has been changed
 
//        if (self.document.undoingNoteChanges) {
//            // this was due to an undo/redo operation
//            
//            // var holding an eventual matching note text view in the main window
//            NPTextView *mainWindowNoteTextView = nil;
//            
//            // get provider for appropriate storage
//            id<NPNoteDataProvider> provider = [self.document noteDataProviderMatchingProvider:self];
//            
//            if (self.noteItem == provider.noteItem) {
//                // editing the same note in main, set the var
//                mainWindowNoteTextView = provider.noteTextView;
//            }
//            
//            // save selection in text views
//            [mainWindowNoteTextView saveSelection];
//            [self.noteTextView saveSelection];
//            
//            // refresh the note text storage
//            [self.noteItem refreshTextStorage];
//            
//            // restore selection in text views
//            [mainWindowNoteTextView loadSelection];
//            [self.noteTextView loadSelection];
//
//            
//       }
        
//        
//        
//        if (self.skipTextStorageUpdate) {
//            // the text storage update is being handled by the document
//            // reset the flag and return
//            self.skipTextStorageUpdate = NO;
//            return;
//        }
//        
//        if (self.document.undoingNoteChanges) {
//            // this was due to an undo/redo operation
//            [self.noteTextView saveSelection];
//            [self.noteItem refreshTextStorage];
//            [self.noteTextView loadSelection];
//
////            // get the new updated style data
////            id newValue = change[NSKeyValueChangeNewKey];
////            
////            if (newValue != [NSNull null]) {
////                // try to use them as RTFD data to build a new attributed string
////                NSAttributedString *selectedNoteAttributedString = [NSAttributedString attributedStringWithRTFData:newValue];
////                
////                if (selectedNoteAttributedString) {
////                    // got a new string, display it into our view, attempting to mantain current selection
////                    [self.noteTextView saveSelection];
////                    [self.noteTextView setAttributedString:selectedNoteAttributedString];
////                    [self.noteTextView loadSelection];
////                }
////                
////            }
//        }
        
    }
    
//    } else if (context == KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED) {
//        
//        NSLog(@"Key path: %@ of object: %@", keyPath, object);
//        
//        // binding does not triggers when setting the object value of the token field
//        // workaround to set the binding manually here:
//        // -- could use workaround in Categories Array controller but this one seems better --
//        // get the new object value
//        id newValue = change[NSKeyValueChangeNewKey];
//
//        NSValueTransformer *transformer = [NSValueTransformer valueTransformerForName:@"NPSetToArrayValueTransformer"];
//        NSSet *set = [transformer reverseTransformedValue:newValue];
//        
//        if (![set isEqualToSet:self.noteItem.categories]) {
//
//            [self.noteItem setCategories:set];
//
//        }
//        
//    }
    
//    } else if (context == KVO_CONTEXT_CATEGORY_SELECTION_CHANGED) {
//        
//        if ([self.bottomBarController isBarVisible]) {
//            
//            // trick to force refresh on the tags token field
//            [self.categoriesTokenField setTokenStyle:NSPlainTextTokenStyle];
//            [self.categoriesTokenField setTokenStyle:NSDefaultTokenStyle];
//            [self.categoriesTokenField setNeedsDisplay];
//            
//        }
//    }
    
}

- (void)removeObservations
{
    
    // tell it to the document
    [self.document noteDataProviderDidResignMain:self];
    
    // text editing options
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartCopyPaste"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartQuotes"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartLinks"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkSpelling"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"checkGrammar"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"autoCorrectSpelling"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"textReplacement"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    [userDefaults removeObserver:self
                      forKeyPath:@"smartDashes"
                         context:KVO_CONTEXT_TEXT_OPTIONS_CHANGED];
    
    // remove here observation of document
//    [self.document removeObserver:self
//                       forKeyPath:@"selectedNote"];

    [self.noteItem removeObserver:self
                       forKeyPath:@"noteStyles"
                          context:KVO_CONTEXT_NOTE_STYLES_CHANGED];
    
    // unregister notifications
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)windowDidLoad
{

    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
    // give a layer to content view to clip rounded edges
    [self.window.contentView setWantsLayer:YES];

    // need to programmatically set the tags controller
    [self.tagsController setUpWithNoteItem:self.noteItem
                        categoryController:[[self document] categoriesController]];
    
    
//    // set the delegate for the category tags token field
//    self.categoriesTokenField.delegate = [[self document] delegateForCategoryTagsTokenField];
//    
//    // Observe when a new object value has been assigned to the categories token field.
//    [self.categoriesTokenField addObserver:self
//                                forKeyPath:@"objectValue"
//                                   options:NSKeyValueObservingOptionNew
//                                   context:KVO_CONTEXT_CATEGORIES_TOKEN_FIELD_CHANGED];
    
//    [self.categoriesTokenField registerForDraggedTypes:@[kRowIndexesDataType]];
    
    // set up our back-up text storage
    [self setTextStorage:self.noteItem.textStorage syncSelection:YES];
    
//    self.noteTextStorage = self.noteTextView.textStorage;
//    [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
    
    // be sure to be in sync with main
    // wait a moment so the text contents will be set
//    double delayInSeconds = .15;
//    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//        
//        [self syncSelection];
//        
//    });

//    [self noteSelected:[[self document] selectedNote] syncSelection:YES];
    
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

    // observe for selections in the Notes list of the Main document window
//    [self.document addObserver:self
//                    forKeyPath:@"selectedNote"
//                       options:NSKeyValueObservingOptionPrior | NSKeyValueObservingOptionNew
//                       context:KVO_CONTEXT_NOTES_SELECTION_CHANGED];
    
//    // observe for selections in the Categories list of the Main document window
//    [self.document addObserver:self
//                    forKeyPath:@"selectedCategories"
//                       options:NSKeyValueObservingOptionPrior | NSKeyValueObservingOptionNew
//                       context:KVO_CONTEXT_CATEGORY_SELECTION_CHANGED];
    
	// Observe the ruler preferences change
    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(handleRulerUnitsChange:)
												 name:kRulerUnitsChangeNotification
											   object:nil];
    
    // Observe the note zoom change
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleMagnifyTextView:)
                                                 name:kMagnifyTextViewNotification
                                               object:nil];
    
    // text indent
	
	// give a margin of 5 pixels to the note text field
	[self.noteTextView setTextContainerInset:NSMakeSize(5, 8)];
    
    // text options
	[self.noteTextView setSmartInsertDeleteEnabled:[userDefaults boolForKey:@"smartCopyPaste"]];
	[self.noteTextView setAutomaticQuoteSubstitutionEnabled:[userDefaults boolForKey:@"smartQuotes"]];
	[self.noteTextView setAutomaticLinkDetectionEnabled:[userDefaults boolForKey:@"smartLinks"]];
	[self.noteTextView setContinuousSpellCheckingEnabled:[userDefaults boolForKey:@"checkSpelling"]];
	[self.noteTextView setGrammarCheckingEnabled:[userDefaults boolForKey:@"checkGrammar"]];
	[self.noteTextView setAutomaticTextReplacementEnabled:[userDefaults boolForKey:@"textReplacement"]];
	[self.noteTextView setAutomaticDashSubstitutionEnabled:[userDefaults boolForKey:@"smartDashes"]];
	[self.noteTextView setAutomaticSpellingCorrectionEnabled:[userDefaults boolForKey:@"autoCorrectSpelling"]];
    // ruler options stored on application wide basis, make ruler visible to create one
    [self.noteTextView setRulerVisible:YES];
    // set the ruler units
	[[[self.noteTextView enclosingScrollView] horizontalRulerView] setMeasurementUnits:[userDefaults stringForKey:kRulerUnitsKey]];
    
    // we stored the visible state of the ruler and tags bar into our Note object
    [self.noteTextView setRulerVisible:[self.noteItem.windowRulerVisible boolValue]];
    if ([self.noteItem.windowTagsVisible boolValue]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.bottomBarController.view toggleAnimating:NO withContext:nil];
        });
    }
    
	// get the close widget
	NSButton *closeButton = [[self window] standardWindowButton:NSWindowCloseButton];
	
	// assign it a custom action to handle option close
	[closeButton setAction:@selector(closeByWidget)];
	[closeButton setTarget:self];

    // restore last window frame from our Note object store
    NSRect windowFrame = self.noteItem.windowFrame;
    if (!NSEqualRects(windowFrame, NSZeroRect)) {
        [self.window setFrame:windowFrame display:YES];
        // ensure window visibility
		[self.window validateWindowPosition];
    }
    
    // make sure zoom interface is up to date 
    [self updateZoomFactor:self.noteTextView.zoomFactor];
    
}

- (NSString *)windowTitleForDocumentDisplayName:(NSString *)displayName
{
    
	// give our window a single note icon instead of that of a notepad DB document
	[[[self window] standardWindowButton:NSWindowDocumentIconButton] setImage:[NSImage imageNamed:@"SmallNote"]];
	// get the name of our note
	NSString *noteName = self.noteItem.noteTitle;
	if (!noteName) {
		// if nil it may be a new note, give it a temporary name
		noteName = NSLocalizedString(@"<New note>", @"New Note Placeholder");
	}
    // delete the path extension from the default display name passed (that of our notepad DB document file)
    NSString * title = [displayName stringByDeletingPathExtension];
    if (@available(macOS 11.0, *)) {
        self.window.subtitle = title;
        return noteName;
    } else {
        // delete the path extension from the default display name passed (that of our notepad DB document file), add an hyphen and our note name
        return [title stringByAppendingFormat:@" - %@", noteName];
    }
    
}

// obsolete with autosaving documents
//- (void)setDocumentEdited:(BOOL)flag
//{
//    
//	// this will be called by framework when any change is made to the whole document
//	// we want to determine if this change affects our note
//	[super setDocumentEdited:self.noteDirty];
//	
//}

#pragma mark Editor support

- (void)objectDidBeginEditing:(id)editor
{

    // tell our document we're about to edit the note
    [self.document objectDidBeginEditing:editor];
    // add the editor to our own editors list
    [self.registeredEditors addObject:editor];
    
}

- (void)objectDidEndEditing:(id)editor
{
    
    // tell our document we ended edit of the note
    [self.document objectDidEndEditing:editor];
    // remove the editor to our own editors list
    [self.registeredEditors removeObject:editor];
    
}

#pragma mark Methods

- (NPDocument *)document
{
    
	// get custom document
	return (NPDocument *)[super document];
	
}

- (NSManagedObjectContext *)managedObjectContext
{
    
    return self.document.managedObjectContext;
    
}

- (void)setTextStorage:(NSTextStorage *)textStorage syncSelection:(BOOL)syncSelection //infoDictionary:(NSDictionary *)infoDictionary
{

    // make sure to clear any selected range
    self.noteTextView.selectedRange = NSMakeRange(0, 0);
    // split text storage from layout manager
    [self.noteTextView.textStorage removeLayoutManager:self.noteTextView.layoutManager];
    // stick the passed text storage into our layout manager
    [[self.noteTextView layoutManager] replaceTextStorage:textStorage];
    
    if (syncSelection) {
        // wait a moment so the text contents will be set
        double delayInSeconds = .15;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            
            [self syncSelection];
            
        });

    }
    
}

- (void)syncSelection
{
    
    // editing the same note in main, let's sync it
    NPDocument *document = [self document];
    
    // get provider for appropriate storage
    id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
    
    if (self.noteItem == provider.noteItem) {
        
        // get the text selection range of the Note text view in the Main window
        NSRange selectedRange = provider.noteTextView.selectedRange;
        
        if (!NSEqualRanges(selectedRange, NSNotFoundRange)) {
            // set the text selection passed with dictionary
            @try {
                [self selectRange:selectedRange];
            }
            @catch (NSException *exception) {
                NSLog(@"error setting selection: %@", exception.reason);
            }
            
        }
        
    }
    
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
            // something wrong, just put cursor on top
            if ([e.name isEqualToString:NSRangeException]) {
                self.noteTextView.selectedRange = NSMakeRange(0, 0);
            }
        }
    }
	
}

- (void)saveNoteWindowState
{
    
    // get our Note object
    NPNote *note = self.noteItem;

    // get our managed object context
    NSManagedObjectContext *managedObjectContext = self.managedObjectContext;
    
    // we don't want this actions to be registered by the undo system
    [managedObjectContext processPendingChanges];
    [managedObjectContext.undoManager disableUndoRegistration];

    // store our window frame into the Note object
    note.windowFrame = self.window.frame;
    
    // store the visible state of the ruler abd tags bar into the Note object
    note.windowRulerVisible = @(self.noteTextView.isRulerVisible);
    note.windowTagsVisible = @(!self.bottomBarController.view.isHidden);

    // save right away
    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count > 0) {
        NSError * __autoreleasing error;
       if (![self.managedObjectContext save:&error]) {
            NSLog(@"save failed in Notewindow controller: %@\n%@", error.localizedDescription, error.localizedFailureReason);            
        }
    }
    
    // re-enable the undo registration
    [managedObjectContext processPendingChanges];
    [managedObjectContext.undoManager enableUndoRegistration];


}

- (void)closeByWidget
{
    
	// we set this method as the action of the close widget of our window in the windowDidLoad method
	
	// when user closes our window by clicking the close widget holding the option key
	// we want to close only the subwindows related to the current notepad DB document

    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);

	if (optionPressed) {
		[[self document] closeAllNoteWindows];
		return;
	}
    
	// otherwise call super implementation
	[super close];
	
}

#pragma mark - Events handling

- (void)willSelectNote
{
    
    // time to save our text selection range
    [self.noteTextView saveSelection];

    if (self.window.isMainWindow) {
        // make sure our item is committed
        [self.window makeFirstResponder:nil];
        [self.window makeFirstResponder:self.noteTextView];
    }

}

- (void)noteSelected:(id)note syncSelection:(BOOL)syncSelection
{
    
//    [self updateSyncEditing:(self.noteItem == note) syncSelection:syncSelection];
    
    // handle text storage to sync with main window
    if (self.noteItem == note) {

        // editing the same note in main, let's sync it
        NPDocument *document = [self document];
        
        // get provider for appropriate storage
        id<NPNoteDataProvider> provider = [document noteDataProviderMatchingProvider:self];
//        NSTextStorage *providerTextStorage = provider.noteTextView.textStorage;
        
//        if (self.noteTextView.textStorage != providerTextStorage) {
            // we're not currently synced, let's do it
            
//            NSDictionary *infoDictionary = nil;
        
            if (syncSelection) {
                // we want our selection to match with the main window's one
                
                // get the text selection range of the Note text view in the Main window
                NSRange selectedRange = provider.noteTextView.selectedRange;

                if (!NSEqualRanges(selectedRange, NSNotFoundRange)) {
                    // set the text selection passed with dictionary
                    @try {
                        [self selectRange:selectedRange];
                    }
                    @catch (NSException *exception) {
                        NSLog(@"error setting selection: %@", exception.reason);
                    }
                    
                } else {
                    
                    // restore previous text selection
                    [self.noteTextView loadSelection];
                    
                }

                // store it in a keyed dictionary to be passed to the setTextStorage method
//                infoDictionary = @{@"selectedRange": NSStringFromRange(selectedRange)};
            }
        
        
            // sync the storages
//            [self setTextStorage:providerTextStorage infoDictionary:infoDictionary];
//            
//        }
     
    } else {
        // editing a different note in main
        
//        if (self.noteTextView.textStorage != self.noteTextStorage) {
//            // not currently using our backed-up text storage meaning we were synced with main, let's split
//            
//            // make sure our backed-up text storage is up to date
//            [self.noteTextStorage setAttributedString:self.noteItem.attributedString];
//            // set the storage
//            [self setTextStorage:self.noteTextStorage infoDictionary:nil];
//            
//        }
        
        
    }
    
}

- (void)handleRulerUnitsChange:(NSNotification *)aNotification
{
	
	// the prefs window will notify us for ruler units change
	[[[self.noteTextView enclosingScrollView] horizontalRulerView] setMeasurementUnits:[[aNotification userInfo] objectForKey:kRulerUnitsKey]];
	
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
    [[printView textStorage] setAttributedString:self.noteTextView.textStorage];
    
    // Resize the print view to fit the added text
    // (Is this done automatically?)
    //    [printView sizeToFit];
    
    return printView;
    
}

- (NPNote *)noteAtIndex:(NSInteger)index {
    return self.noteItem;
}

#pragma mark - Sharing Service Picker delegate

//- (NSArray<NSSharingService *> *)sharingServicePicker:(NSSharingServicePicker *)sharingServicePicker
//                              sharingServicesForItems:(NSArray *)items
//                              proposedSharingServices:(NSArray<NSSharingService *> *)proposedServices
//{
//
//#ifdef REG_REQUIRED
//if (!self.document.isCool) {
//    // share only via email for unregistered apps
//
//    NSSharingService *sharingService = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
//    if (sharingService) {
//        return @[sharingService];
//    }
//
//    return @[]; // return empty array
//
//}
//#endif
//
//    return proposedServices;
//
//}

#pragma mark Text View delegate

//- (NSSharingServicePicker *)textView:(NSTextView *)textView
//        willShowSharingServicePicker:(NSSharingServicePicker *)servicePicker
//                            forItems:(NSArray *)items
//{
//
//    //    NSLog(@"Items: %@", items);
//
//#ifdef REG_REQUIRED
//    if (!self.document.isCool) {
//        // share only via email for unregistered apps
//        servicePicker.delegate = self;
//    }
//#endif
//
//    return servicePicker;
//
//}

- (NSUndoManager *)undoManagerForTextView:(NSTextView *)view
{
    
    return self.noteItem.undoManager;
    
}

- (NSMenu *)textView:(NSTextView *)view
                menu:(NSMenu *)menu
            forEvent:(NSEvent *)event
             atIndex:(NSUInteger)charIndex
{
    
    if ([(NPTextView *)view hasImageAtIndex:charIndex]) {
        // the cell has an image
        
        NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Image", @"Edit Image")
                                                          action:@selector(editImage:)
                                                   keyEquivalent:@""];
        menuItem.target = view;
        menuItem.representedObject = @(charIndex);
        
        [menu insertItem:[NSMenuItem separatorItem] atIndex:0];
        [menu insertItem:menuItem atIndex:0];
        
    }
    
    return menu;
    
}

- (void)textView:(NSTextView *)aTextView doubleClickedOnCell:(id < NSTextAttachmentCell >)cell inRect:(NSRect)cellFrame atIndex:(NSUInteger)charIndex
{
    
#if REG_REQUIRED
    if (!self.document.isCool) {
        return;
    }
#endif
    
    if ([cell isKindOfClass:[NSTextAttachmentCell class]]) {
        NSImage *image = [(NSTextAttachmentCell *)cell image];
        if (image) {
            // the cell has an image
            
            [self.document.undoManager removeAllActionsWithTarget:aTextView.textStorage];
            
            [self.noteTextView editImage:image
                                 forCell:(NSTextAttachmentCell *)cell
                                  inRect:cellFrame
                                 atIndex:charIndex];
            
        }
    }
    
}

- (BOOL)commitTextViewEditing:(NSTextView *)textView
{
    
    // we don't want this action to be registered by the undo system
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    
    self.noteItem.attributedString = textView.attributedString;
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
    return YES;
    
}

- (void)discardTextViewEditing:(NSTextView *)textView
{
    
    [textView.textStorage setAttributedString:self.noteItem.attributedString];
    
}

- (void)textDidBeginEditing:(NSNotification *)aNotification
{
    
    [self objectDidBeginEditing:self.noteTextView];
    
}

- (void)textDidEndEditing:(NSNotification *)aNotification
{
    
    if ([self.registeredEditors containsObject:self.noteTextView]) {
        
        [self.noteTextView commitEditing];
        
    }
    
}

- (void)fireInfoUpdate
{
    [self.document updateSelectionForProvider:self];
    
    self.updateTimer = nil;
}

- (void)textDidChange:(NSNotification *)aNotification
{
    
    static NSTimeInterval lastKeyStroke = 0;
    
    if (lastKeyStroke == 0) {
        lastKeyStroke = [[NPClock sharedClock] absoluteTime];
    }
    
    // update info, maybe depleting performance
    if (self.noteTextView.coalescingUndo) {
        NSTimeInterval currentTime = [[NPClock sharedClock] absoluteTime];
        if (currentTime - lastKeyStroke < 1.2) {
            [self.updateTimer invalidate];
        }
        
        self.updateTimer = [NSTimer scheduledTimerWithTimeInterval:1.2
                                                            target:self
                                                          selector:@selector(fireInfoUpdate)
                                                          userInfo:nil
                                                           repeats:NO];
        
        lastKeyStroke = currentTime;
        
    } else {
        
        [self fireInfoUpdate];
        
    }
    
}

// NPTextViewDelegate method

- (NSString *)currentNoteName
{
    
    return [self noteItem].noteTitle;
    
}

#pragma mark - Font Manager protocol

- (NSDictionary *)convertAttributes:(NSDictionary *)attributes
{
    
    NSDictionary *defaultAttributes = self.document.defaultStringAttributes;
    NSMutableDictionary *newAttributes = [attributes mutableCopy];
    
    newAttributes[NSFontAttributeName] = defaultAttributes[NSFontAttributeName];
    newAttributes[NSForegroundColorAttributeName] = defaultAttributes[NSForegroundColorAttributeName];
    
    // used by the changeAttributes method of NSTextView
    return newAttributes;
    
}

#pragma mark - Sharing Handling

- (NSAttributedString *)selectedString
{
    
    // flag the focus status of the Note text
    BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
    
    if (focusOnNoteText) {
        
        NSAttributedString *selectedString = [self.noteTextView attributedSubstringForProposedRange:self.noteTextView.selectedRange
                                                                                        actualRange:nil];
        
        if (!selectedString) {
            selectedString = [self.noteTextView attributedString];
        }
        
        return selectedString;
        
    }
    
    return nil;
    
}

#pragma mark Toolbar delegate

- (void)toolbarWillAddItem:(NSNotification *)notification
{
    
    // get the item being added
    NSToolbarItem *item = [[notification userInfo] objectForKey:@"item"];
    
    if ([[item itemIdentifier] isEqualToString:kZoomToolIdentifier]) {
        // it's the Zoom tool, update its text appropriately
        // get the popup
        NSPopUpButton *zoomPopup = (NSPopUpButton *)item.view;
        if (zoomPopup) {
            [self updateZoomPopup:zoomPopup withFactor:self.noteTextView.zoomFactor];
        }
        // we're done
        return;
    }
    
    if (@available(macOS 11.0, *)) {
        if ([[item itemIdentifier] isEqualToString:kShowInListToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"list.bullet.rectangle"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kTagsToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"tag"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kRulerToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"ruler"
                                   accessibilityDescription:nil];
//        } else if ([[item itemIdentifier] isEqualToString:kFontsToolIdentifier]) {
//            item.image = [NSImage imageWithSystemSymbolName:@"textformat.alt"
//                                   accessibilityDescription:nil];
//        } else if ([[item itemIdentifier] isEqualToString:kColorsToolIdentifier]) {
//            item.image = [NSImage imageWithSystemSymbolName:@"paintpalette"
//                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kTextSizeToolIdentifier]) {
            if ([item.view isKindOfClass:NSSegmentedControl.class]) {
                NSSegmentedControl *segmentedControl = (NSSegmentedControl *)item.view;
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"textformat.size.smaller"
                                                     accessibilityDescription:nil]
                                forSegment:0];
                [segmentedControl setImage:[NSImage imageWithSystemSymbolName:@"textformat.size.larger"
                                                     accessibilityDescription:nil]
                                forSegment:1];
            }
        } else if ([[item itemIdentifier] isEqualToString:kDefaultStyleToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"textformat"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kSpellCheckToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"textformat.abc.dottedunderline"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kImageToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"photo"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kPrintToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"printer"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kInfoToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"info.circle"
                                   accessibilityDescription:nil];
        } else if ([[item itemIdentifier] isEqualToString:kDeleteToolIdentifier]) {
            item.image = [NSImage imageWithSystemSymbolName:@"trash"
                                   accessibilityDescription:nil];
        }
    }
    
}


#pragma mark Toolbar item Validation

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    
    // flag the focus status of the Note text
    BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
    
    if ([[theItem itemIdentifier] isEqualToString:kDefaultStyleToolIdentifier]) {
        // enable style tools if Note text has focus
        return focusOnNoteText;
    }
    
    if ([[theItem itemIdentifier] isEqualToString:kTextSizeToolIdentifier]) {
        // enable size tools if Note text has focus
        return focusOnNoteText;
    }
    
//    if ([[theItem itemIdentifier] isEqualToString:kShareToolIdentifier]) {
//        // enable share tools if Note text has focus
//        return focusOnNoteText;
//    }
    
//    if ([[theItem itemIdentifier] isEqualToString:kRulerToolIdentifier]) {
//        // enable ruler tool if Note text has focus
//        return focusOnNoteText;
//    }
    
    if ([[theItem itemIdentifier] isEqualToString:kImageToolIdentifier]) {
        // enable image tool if Note text has focus
        if (focusOnNoteText) {
            
            return ([self.noteTextView indexOfSelectedImage] != nil);
            
        } else {
            
            return NO;
            
        }
        
    }
    
    return theItem.isEnabled;
    
}

#pragma mark Menu Validation

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    
    if (menuItem.action == @selector(exportSelectedNotes:)) {
        
        menuItem.title = NSLocalizedString(@"Export Note…", @"Export Note Menu Action");
        
    }
    
    
    if (menuItem.action == @selector(deleteSelectedNotes:)) {
        menuItem.title = NSLocalizedString(@"Delete Note", @"Delete Note");
    }
    
    if (menuItem.action == @selector(toggleTagsBar:)) {
        
        // update the title
        [menuItem setTitle:[self.bottomBarController.view isHidden] ?
         NSLocalizedString(@"Show Tags", @"Show Tags") :
         NSLocalizedString(@"Hide Tags", @"Hide Tags")];
        
    }
    
    if (menuItem.action == @selector(setDefaultStyle:)) {
        // flag the focus status of the Note text
        BOOL focusOnNoteText = (self.window.firstResponder == self.noteTextView);
        // enable style menu if Note text has focus
        return focusOnNoteText;
    }
    
    if ([menuItem action] == @selector(increaseZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable increase zoom menu if not max already
        return zoomFactor < 4.0;
    }
    
    if ([menuItem action] == @selector(decreaseZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable decrease zoom menu if not min already
        return zoomFactor > 0.25;
    }
    
    if ([menuItem action] == @selector(resetZoom:)) {
        // get current zoom
        CGFloat zoomFactor = self.noteTextView.zoomFactor;
        // enable reset zoom menu if not actual size already
        return zoomFactor != 1.0;
    }
    
    if ([menuItem action] == @selector(setZoom:)) {
        // get current zoom as integer
        NSInteger zoomFactor = (NSInteger)(floor(self.noteTextView.zoomFactor * 100));
        // get the menu title as integer
        NSInteger menuZoomFactor = [[menuItem.title substringToIndex:menuItem.title.length - 1] integerValue];
        // set state on if zooms match
        menuItem.state = (zoomFactor == menuZoomFactor);
    }
    
    return YES;
    
}

#pragma mark Menu Delegate
// we're the delegate of the share menu

- (NSInteger)numberOfItemsInMenu:(NSMenu *)menu
{
    
    // must be the share menu
    
    return [[NSSharingService sharingServicesForItems:@[@""]] count];
    
}

- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel
{
    
    if (shouldCancel) {
        // we don't need to show the menu, just remove all items after the one passed
        for (NSInteger i = [menu numberOfItems]; i >= index; i--) {
            [menu removeItemAtIndex:i];
        }
        return NO;
    }
    
    // must be the share menu
    BOOL menuActive = ([self selectedString] != nil);
    
    NSSharingService *sharingService = [[NSSharingService sharingServicesForItems:@[@""]] objectAtIndex:index];
    
    item.title = sharingService.title;
    item.image = sharingService.image;
    item.representedObject = sharingService;
    item.action = @selector(shareFromService:);
    item.target = self;
    [item setEnabled:menuActive];
    
    return YES;
    
}

#pragma mark - Window delegate

- (void)windowDidBecomeMain:(NSNotification *)notification
{
    
    [self.document noteDataProviderDidBecomeMain:self];
    
}

- (void)windowDidResignMain:(NSNotification *)notification
{
    
    // stop our update info timer, if any
    [self.updateTimer invalidate];
    self.updateTimer = nil;
    
    [self.document noteDataProviderDidResignMain:self];
    
}

- (void)windowDidResignKey:(NSNotification *)notification
{
    
    // trigger the end editing mechanism by removing focus from the Note text view
    [self.window makeFirstResponder:self.window];
    // restore focus to the Note text view
    [self.window makeFirstResponder:self.noteTextView];
    
}

- (NSString *_Nonnull)fileType
{
    return [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
}

- (BOOL)window:(NSWindow *)window shouldDragDocumentWithEvent:(NSEvent *)event from:(NSPoint)dragImageLocation withPasteboard:(NSPasteboard *)pasteboard
{
    
//    [pasteboard clearContents];
    
    NPPasteboardNote *pasteBoardNote = [[NPPasteboardNote alloc] initWithNote:self.noteItem
                                                                  andDelegate:self];
    NSDraggingItem *item = [[NSDraggingItem alloc] initWithPasteboardWriter:pasteBoardNote];
    
//    [pasteboard writeObjects:@[pasteBoardNote]];
    
    // use the content view of the window as a proxy to drag a file promise from the title bar document icon using self as source
    // declare valid types for our drag
//    [pasteboard declareTypes:@[NSPasteboardTypeFileURL] owner:nil];
//
//    [pasteboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
//                        forType:NSPasteboardTypeFileURL];
    
//    return YES;

    NSImage *noteIcon = [[[self window] standardWindowButton:NSWindowDocumentIconButton] image];
    
    [item setDraggingFrame:NSMakeRect(dragImageLocation.x, dragImageLocation.y, 32, 32)
                  contents:noteIcon];
    
    [[window contentView] beginDraggingSessionWithItems:@[item]
                                                  event:event
                                                 source:self];
    
//    [[window contentView] dragPromisedFilesOfTypes:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
//                                          fromRect:NSMakeRect(dragImageLocation.x, dragImageLocation.y, 32, 32)
//                                            source:self
//                                         slideBack:YES
//                                             event:event];

    return NO;
    
}

// MARK: - Dragging Source

- (NSDragOperation)draggingSession:(NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context
{
    return NSDragOperationCopy;
}

- (void)draggingSession:(NSDraggingSession *)session endedAtPoint:(NSPoint)screenPoint operation:(NSDragOperation)operation
{
    if (operation == NSDragOperationDelete) {
        [self deleteNote];
    }
}

//- (NSArray *)namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination
//{
//
//    // we're the drag source that will handle the drag of the title bar document icon
//    NSMutableArray *exportedFilesNames = [[NSMutableArray alloc] initWithCapacity:1];
//
//    // tell our document controller to do the heavy lifting
//    [self.document exportNotes:[NSArray arrayWithObject:[self noteItem]]
//                         toURL:dropDestination
//            exportedFilesNames:exportedFilesNames];
//
//    return exportedFilesNames;
//
//}

//- (NSOperationQueue *)operationQueueForFilePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
//{
//    return [[NSOperationQueue alloc] init];
//}

- (void)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
          writePromiseToURL:(NSURL *)url
          completionHandler:(void (^)(NSError * _Nullable))completionHandler
{
    if ([filePromiseProvider isKindOfClass:[NPPasteboardNote class]]) {
        
        // tell our document controller to do the heavy lifting
        [self.document exportNotes:[NSArray arrayWithObject:[self noteItem]]
                             toURL:url
                exportedFilesNames:nil];

        completionHandler(nil);
    }
}

- (NSString *_Nonnull)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
                          fileNameForType:(NSString *)fileType
{
    NSString *noteName = NSLocalizedString(@"Note", @"Note");
    NSString *ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:fileType];

    if ([filePromiseProvider isKindOfClass:[NPPasteboardNote class]]) {
        // get a name for the file
        noteName = [[self.noteItem.noteTitle stringByReplacingOccurrencesOfString:@":" withString:@"-"]
                    stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
    }

    if (ext) {
        // add the extension if we got one
        noteName = [noteName stringByAppendingPathExtension:ext];
    }
    return noteName;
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
    [newItem setState:(([self.document selectedNote] == self.noteItem) ? NSControlStateValueOn : NSControlStateValueOff)];
    [menu insertItem:newItem atIndex:1];
    
    return YES;
    
}

- (NSRect)windowWillUseStandardFrame:(NSWindow *)window defaultFrame:(NSRect)newFrame
{
    
    if ([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagCommand) {
        return newFrame;
    }
    
    // calculate the size of text
    NSRect bestFrame = [self.noteTextView.textStorage boundingRectWithSize:newFrame.size
                                                                   options:NSStringDrawingUsesLineFragmentOrigin
                                                                   context:nil];
//                        boundingRectWithSize:newFrame.size options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingOneShot];
    
    // get the content rect
    NSRect frame = [window contentRectForFrameRect:newFrame];
    double widthToAdd = newFrame.size.width - frame.size.width;
    double heightToAdd = newFrame.size.height - frame.size.height;
    // add some width and height to accomodate scrollers and things
    NSScroller *scroller = self.noteTextView.enclosingScrollView.verticalScroller;
    bestFrame.size.width += ([NSScroller scrollerWidthForControlSize:scroller.controlSize
                                                       scrollerStyle:scroller.scrollerStyle] +
                             [self.noteTextView textContainerInset].width +
                             widthToAdd);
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
    
    [self removeObservations];
    
    for (id editor in self.registeredEditors) {
        // make sure to commit changes when closing the window
        [editor commitEditing];
    }
    
    [self saveNoteWindowState];
    
    NPDocument *document = [self document];
    
    if ([document selectedNote] != self.noteItem) {
        // if main window is not showing our note, remove all undos referring to it
        [[[self document] undoManager] removeAllActionsWithTarget:self.noteTextView.textStorage];
        
    }
    
    // make sure to remove our layout manager from the text storage, this is important!
    [self.noteTextView.textStorage removeLayoutManager:self.noteTextView.layoutManager];
    
}

- (NSUndoManager *)windowWillReturnUndoManager:(NSWindow *)window
{
    
    if (self.noteTextView.editingViewController.popoverVisible) {
        // return the undo manager of the editing view
        return self.noteTextView.editingViewController.undoManager;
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
    
    // set undo name for the action
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Delete Note", @"Delete Note Undo")];
    
    // ask the document controller to do the delete
    [[self document] deleteNotes:@[[self noteItem]]];
    
}

#pragma mark Actions

// NPTextViewDelegate method
- (IBAction)deleteSelectedNotes:(id)sender {
    
    if (!([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)) {
        // no option key pressed, ask for confirmation
        [NSAlert showSheetModalForWindow:self.window
                                 message:NSLocalizedString(@"Do you want to delete the note contained in this window?", @"Delete Note in Window Message")
                         informativeText:nil
                              alertStyle:NSAlertStyleWarning
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete")]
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
    
    // safety check
    if (!self.noteItem) {
        return;
    }
    
    // ask our custom document controller to select our note
    [[self document] showNotesInMainWindowList:@[self.noteItem]];
    
    // shift click prevents to bring main to front
    if (([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagShift) == NO) {
        [self showMainWindow:sender];
    }
    
    // option click closes this window
    if ([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption) {
        [self close];
    }
    
}

- (IBAction)exportSelectedNotes:(id)sender
{
    
    // our custom document controller will do the export
    [[self document] exportNotes:[NSArray arrayWithObject:[self noteItem]]];
    
}

- (IBAction)setDefaultStyle:(id)sender {
    
    //    // use this custom method to work around changeAttributes losing image info where present
    //    [self.noteTextView setSelectedTextAttributes:self.document.defaultStringAttributes];
    
    // invoke the changeAttributes method of NSTextView which in turn will invoke our convertAttributes method
    [self.noteTextView changeAttributes:self];
    
}

- (IBAction)toggleRuler:(id)sender {
    
    // connect this action to the toolbar ruler button to get the toolbar validtion call
    [self.noteTextView toggleRuler:sender];
    
}

- (IBAction)showSharingServicePicker:(id)sender
{
    
    NSControl *control = (NSControl *)sender;
    NSRect bounds = control.bounds;
    CGFloat yOffset = 3.0;
    [control.menu popUpMenuPositioningItem:nil
                                atLocation:NSMakePoint(NSMinX(bounds), NSMaxY(bounds) + yOffset)
                                    inView:control];
    
}

- (IBAction)shareFromService:(id)sender
{
    
    // get the string selected in the Note text view, if any
    NSAttributedString *selectedString = [self selectedString];
    
    if (selectedString) {
        
        // assume the sender's represented object is a NSSharingService item
        [[sender representedObject] performWithItems:@[selectedString]];
        
    }
    
}

- (IBAction)editImage:(id)sender {
    
    // set up an object representing the image selected in the Note text view, if any
    NPObjectMessenger *messenger = [[NPObjectMessenger alloc] initWithObject:[self.noteTextView indexOfSelectedImage]];
    
    // defer the handling to our text view subclass
    [self.noteTextView editImage:messenger];
    
}

- (IBAction)toggleTagsBar:(id)sender {
    
    [self.bottomBarController.view toggleAnimating:YES
                             withCompletionHandler:^{
        
        if ([self.window firstResponder] == self.window) {
            
            [self.window makeFirstResponder:self.noteTextView];
            
        }
        
    }];
    
}

//- (IBAction)removeTag:(id)sender
//{
//
//    [self.document.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Remove Tag", @"Remove Tag")];
//
//    id representedObject = [sender representedObject];
//
//    NSArray *objectValue = [self.categoriesTokenField objectValue];
//
//    objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", representedObject]];
//
//    // trigger observing
//    [self.categoriesTokenField setObjectValue:objectValue];
//
//
//    // disabled alternative method using the text editor
////    NSText *tokenFieldEditor = [self.categoriesTokenField currentEditor];
////
////    [tokenFieldEditor replaceCharactersInRange:tokenFieldEditor.selectedRange withString:@""];
//
//}
//


#pragma mark - Zoom handling

- (IBAction)decreaseZoom:(id)sender
{
    if (self.noteTextView.zoomFactor > 0.25) {
        [self.noteTextView zoomToFactor:fmax([NPGlobalConstants normalizedFactor:self.noteTextView.zoomFactor quantum:0.25] - 0.25, 0.25)];
    }
}

- (IBAction)increaseZoom:(id)sender
{
    if (self.noteTextView.zoomFactor < 4.0) {
        [self.noteTextView zoomToFactor:fmin([NPGlobalConstants normalizedFactor:self.noteTextView.zoomFactor quantum:0.25] + 0.25, 4.0)];
    }
}

- (IBAction)resetZoom:(id)sender
{
    [self.noteTextView zoomToFactor:1.0];
}

- (IBAction)setZoom:(id)sender
{
    // get the popup
    NSPopUpButton *zoomPopup = (NSPopUpButton *)sender;
    // get the title
    NSString *zoomString = zoomPopup.titleOfSelectedItem;
    // compute the zoom factor
    CGFloat zoomFactor = [[zoomString substringToIndex:zoomString.length - 1] floatValue] / 100;
    // set it in the note
    [self zoomToFactor:zoomFactor];
}

- (void)zoomToFactor:(CGFloat)factor
{
    [self.noteTextView zoomToFactor:factor];
}

- (void)handleMagnifyTextView:(NSNotification *)aNotification
{
    NSDictionary *zoomDictionary = (NSDictionary*)aNotification.object;
    if ([zoomDictionary[kTextViewKey] isEqualTo:self.noteTextView]) {
        [self updateZoomFactor:[zoomDictionary[kZoomFactorKey] floatValue]];
    }
}

- (void)updateZoomFactor:(CGFloat)zoomFactor
{
    NSToolbarItem *zoomTool = [[self.window toolbar] itemForIdentifier:kZoomToolIdentifier];
    NSPopUpButton *zoomPopup = (NSPopUpButton *)zoomTool.view;
    [self updateZoomPopup:zoomPopup withFactor:zoomFactor];
}

- (void)updateZoomPopup:(NSPopUpButton *)popup withFactor:(CGFloat)zoomFactor
{
    // compute the title string
    NSString *zoomString = [NSString stringWithFormat:@"%ld%@", (long)(floor(zoomFactor * 100)), @"%"];
    // display the current zoom factor as title
    [popup setTitle:zoomString];
}

@end
