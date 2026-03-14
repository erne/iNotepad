//
//  NPNotesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesArrayController.h"
#import "NPNote+Additions.h"
#import "NPNotesArraySortDescriptor.h"
#import "NPCategoriesArrayController.h"
#import "NPProgressPanelController.h"
#import "NPMainWindowController.h"
#import "NSString+Additions.h"
//#import "NPTableRowPasteboardItem.h"

@interface NPNotesArrayController ()

// interface handling
/*!
 Private method to adapt the date style of the passed date formatter to the passed width.
 @param dateFormatter
 An NSDateFormatter object.
 @param width
 The width available for the date display.
 */
- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width;

/*!
 Private method to enable or disable the horizontal scroller of the Notes list as appropriate. The scroller will be disabled if there's only one column on display.
 */
- (void)updateListScroller;

/*!
 Private property to remember the last set width of the Note name column.
 */
@property (readwrite, nonatomic) CGFloat lastTitleColumnWidth;

// notes handling
/*!
 Private method to create a new note with the passed name.
 */
- (NPNote *)newNoteWithName:(NSString *)noteName;
//- (void)undoNewNoteWithName:(NSString *)noteName;

/*!
 Private method to create a new note that duplicates the passed one.
 */
- (NPNote *)noteWithNote:(NPNote *)note;

/*!
 Private method to ask the user how to behave in note deletion, asking to choose between deletion and removal of relationship with the category selected in the Category controller if requested and appropriate.
 */
- (void)attemptNotesDeletion:(NSArray *)notes askForCategoryRemoval:(BOOL)askForCategoryRemoval;

/*!
 Private method to delete the Note objects in the passed array.
 */
- (void)deleteNotes:(NSArray *)notes;

/*!
 Private method to remove relationship between the Note objects in the passed array and the categories selected in the Categories controller.
 */
- (void)removeNotes:(NSArray *)notes;

/*!
 Private method to remove relationship between the Note objects in the passed array and the Category objects in the passed array.
 @param notes
 The array of Note objects to be removed from related categories.
 @param categories
 The array of related Category objects from which notes have to be removed.
 */
- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories;

// import handling
/*!
 Private method to import the passed array of Note objects into our store.
*/
- (void)importNotes:(NSArray *)notes;

/*!
 Private method to import the text files located at the passed URL objects into our store and assign them the passed category objects. This implementation defers the job to our delegate..
 */
- (void)importNotesAtURLs:(NSArray *)URLs;

/*!
 Private method to import notes from a thread using a dictionary that encapsulates all needed objects. The dictionary can have the following key/data pairs: required "notes" holding an NSArray of Note objects to be added,  optional "progressPanel" holding a NPProgressPanelController object,optional "categories" holding an NSArray of Category objects to be linked to the added notes, optional "completionHandler" holding a block object to be executed once the adding has been completed.
 */
- (void)importNotesWithDictionary:(NSDictionary *)addDictionary;

/*!
 Private method to import the passed notes into our document data store.
 
 @param notes
 An NSArray of Note objects that must be added to our store.
 @param progressPanel
 A progress panel to display the progress of the operation.
 @param completionHandler
 A block to be executed once the adding has been completed.
 
 */
- (void)importNotes:(NSArray *)notes
  withProgressPanel:(NPProgressPanelController *)progressPanel
  completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// export handling
/*!
 Private method to export each of the Note objects in the passed array to a text file of the passed type on disk. This implementation will hand the job over to the delegate.
 @param notesToExport
 The array of Note object whose contents have to be written on disk.
 @param noteURL
 The location on disk where the files must be created.
 @param exportedFilesNames
 An array to be filled with the names of the created files.
 */
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// Token properties
/*!
 A private property to keep track of category selection changes.
 */
//@property (strong, nonatomic) NSIndexSet *categorySelectionIndexes;
@property (strong, nonatomic) NSSet *lastSelectedCategories;

@property (readwrite, nonatomic) BOOL filtering;

@end

// useful constants
static void* const KVO_CONTEXT_CATEGORY_SELECTION_INDEX = (void *)@"KVO_CONTEXT_CATEGORY_SELECTION_INDEX";
static void* const KVO_CONTEXT_ALTERNATE_ROWS_FOR_NOTES_LIST = (void *)@"KVO_CONTEXT_ALTERNATE_ROWS_FOR_NOTES_LIST";

//NSString * const kNoteTitleColumnIdentifier = @"noteTitle";
//NSString * const kNoteCreatedColumnIdentifier = @"noteCreated";
//NSString * const kNoteModifiedColumnIdentifier = @"noteModified";

const NSInteger kNotesListContextMenuDuplicateTag = 201;
const NSInteger kNotesListContextMenuOpenSeparateWindowTag = 203;
const NSInteger kNotesListContextMenuDeleteTag = 204;
const NSInteger kNotesListContextMenuRemoveTag = 206;
const NSInteger kNotesListContextMenuExportTag = 208;
const NSInteger kBatchCount = 15;

@implementation NPNotesArrayController

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {

        // a set of Note objects we want to be included in the notes list regardless they match the filter predicate criteria
        self.notesToIncludeInFilter = [[NSMutableSet alloc] initWithCapacity:0];
        // the standard filter predicate for our notes list
        // it includes all notes that have the trashFlag set to NO or are contained in the notesToIncludeInFilter set
        self.filterPredicate = [NSPredicate predicateWithFormat:@"trashFlag = NO OR (self IN %@)", self.notesToIncludeInFilter];
        
    }
    
    return self;
    
}

- (void)awakeFromNib
{

    @synchronized(self) {
        
        if (!_awaken) {
            // avoid repeated calls
            
            // NSAppearance is OS 9 + only
//            if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_8) {
//                NSAppearance *appereance = [NSAppearance appearanceNamed:NSAppearanceNameAqua];
//                if (appereance) {
//                    [self.tableView setAppearance:appereance];
//                }
//            }
            
            // init drag operation mask
            [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
            // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
            [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSPasteboardTypeFileURL]];
            
            // leave vertical motion to multiple selection
            [self.tableView setVerticalMotionCanBeginDrag:NO];
            
            // init var with value from nib
            self.lastTitleColumnWidth = [[self.tableView tableColumnWithIdentifier:kNoteTitleColumnIdentifier] width];
            
            // be sure to fit last column width
            [self updateListScroller];
            
            NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
            
            self.tableView.usesAlternatingRowBackgroundColors = [userDefaults boolForKey:kAlternateRowsInNotesListKey];
            
            [userDefaults addObserver:self
                           forKeyPath:kAlternateRowsInNotesListKey
                              options:NSKeyValueObservingOptionNew
                              context:KVO_CONTEXT_ALTERNATE_ROWS_FOR_NOTES_LIST];
            
            // observe the Categories controller
            [self.categoriesController addObserver:self
                                        forKeyPath:@"selectionIndexes"
                                           options:0
                                           context:KVO_CONTEXT_CATEGORY_SELECTION_INDEX];
            
        }
        
    }
    
    //be sure to call super
    [super awakeFromNib];

    
}

- (void)dealloc
{

    [[NSUserDefaults standardUserDefaults] removeObserver:self
                                               forKeyPath:kAlternateRowsInNotesListKey
                                                  context:KVO_CONTEXT_ALTERNATE_ROWS_FOR_NOTES_LIST];
    
    // remove observation for selected categories indexes
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selectionIndexes"
                                      context:KVO_CONTEXT_CATEGORY_SELECTION_INDEX];
    
    // nil the pageController (unsafe_unretained)
//    self.pageController = nil;
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_CATEGORY_SELECTION_INDEX) {
        // the selection index of the Category controller has changed, let's see if the selected objects changed as well
        
        // get the selected categories in a set
        NSSet *selectedcategories = [NSSet setWithArray:self.categoriesController.selectedObjects];
        if (![self.lastSelectedCategories isEqualToSet:selectedcategories]) {
            // the selected Category objects are different, store the new set to be remembered
            self.lastSelectedCategories = selectedcategories;
            // clear the new notes set
            [self.notesToIncludeInFilter removeAllObjects];
            // remove Add Note undo
            [self.managedObjectContext.undoManager removeAllActionsWithTarget:self];
        }
        
    } else if (context == KVO_CONTEXT_ALTERNATE_ROWS_FOR_NOTES_LIST) {
    
        BOOL showAlternate = [change[NSKeyValueChangeNewKey] boolValue];
        
        self.tableView.usesAlternatingRowBackgroundColors = showAlternate;
        
    } else {

        // init flag to allow the calling of super implementation
//        BOOL callSuper = YES;
//
//        if ([@[@"noteTitle", @"noteText"] containsObject:keyPath]) {
//            // we're dealing with changes in note title or note text
//            if ([self.delegate respondsToSelector:@selector(tableArrayControllerCanAbortEditing:)]) {
//                // the delegate can prevent the end of the editing
//                if (![self.delegate tableArrayControllerCanAbortEditing:self]) {
//                    // the delegate didn't allow the end of the editing
//                    // since super will try to end editing, set the flag to prevent it to be called
//                    callSuper = NO;
//                    
//                }
//            }
//            
//        }
        
//        if (callSuper) {
//            
//            // be sure to call super observer
//            [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
//            
//        }
        // we are registered as noteTitle observer via bindings, take advantage of it to update the trashFlag
        if ([keyPath isEqualToString:@"noteTitle"]) {
            
            // get the changed Note object
            NPNote *note = (NPNote *)object;
            if ([note faultingState] != 0) {
                // we're transitioning state, leave it alone
                return;
            }
            
            // check if note is empty
            BOOL noteEmpty = [note noteEmpty];
            if (note.trashFlag.boolValue != noteEmpty) {
                // the trashFlag value doesn't match the required value, let's set it here
                note.trashFlag = @(noteEmpty);
            }
            if (noteEmpty) {
                if (!self.emptyNote) {
                    // set it as our empty note
                    self.emptyNote = note;
                }
            } else {
                if (note == self.emptyNote) {
                    // our empty note is no longer valid
                    self.emptyNote = nil;
                }
            }
            
            if ([self.arrangedObjects containsObject:note]) {
                // the changed note is among the ones currently in our list
                if ([self.delegate respondsToSelector:@selector(tableArrayController: objectDataChanged:)]) {
                    // the delegate wants to be informed of the changes
                    [self.delegate tableArrayController:self
                                      objectDataChanged:note];
                }
                NSUInteger index = self.selectionIndex;
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.tableView scrollRowToVisible:index];
                });
                // weird hack to force refresh on last note in list
//                if ([self.arrangedObjects count] == index + 1) {
//                    NSTextField *textField = [[self.tableView viewAtColumn:0
//                                                                       row:index
//                                                           makeIfNecessary:YES] textField];
//                    if (note.noteTitle &&
//                        ![[textField stringValue] isEqualToString:note.noteTitle]) {
//                        [textField setStringValue:note.noteTitle];
//                    }
//                }
            }
            
            // be sure to call super observer, but do it in next cycle to avoid interference with binding mechanism
            if (!self.filtering) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
                    // [self rearrangeObjects];
                });
            }
            
        }

    }

}

// overridding canRemove method
- (BOOL)canRemove
{
    
    // get super value
    BOOL yesWeCan = [super canRemove];
    
    if (yesWeCan) {
        // super allowed the removal, but we can remove notes only from plain Category objects
        yesWeCan = [self.categoriesController plainCategorySelected];
    }
    
    return yesWeCan;
    
}

- (IBAction)remove:(id)sender
{
    
    // remove selected notes from selected category
    
    // Undo
    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Remove note from Category", @"Remove Note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove notes from Category", @"Remove Notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // just tell super
    [super remove:sender];

    
}

#pragma mark - Interface handling

- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width
{
    
    // init some static doubles to hold minimum width for each date style
    static double mediumStyleMinimumWidth;
    static double longStyleMinimumWidth;
    static double fullStyleMinimumWidth;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // execute this once
        
        // create a dummy date, it's a wednesday in september which is likely to be a fairly long string
        NSDateFormatter *standardFormatter = [[NSDateFormatter alloc] init];
        standardFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        standardFormatter.dateFormat = @"yyyy-MM-dd HH:mm:ss ZZZZZ";
        NSDate *date = [standardFormatter dateFromString:@"2000-09-20 20:20:20 +0000"];
        
        // get the cell of a table column displaying a date
        NSTextFieldCell *textFieldCell = [[self.tableView tableColumnWithIdentifier:kNoteCreatedColumnIdentifier] dataCell];
        // get the font of the cell
        NSFont *font = [textFieldCell font];
        // set up an attributes dictionary with that font
        NSDictionary *attributes = @{NSFontAttributeName: font};
        
        // set the formatter to medium style
        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
        // build a medium string for the date
        NSAttributedString *dateString = [[NSAttributedString alloc] initWithString:[dateFormatter stringFromDate:date]
                                                                         attributes:attributes];
        // set the mediumStyleMinimumWidth to the width of that string
        mediumStyleMinimumWidth = ceil([dateString size].width);
 
        // set the formatter to long style
        dateFormatter.dateStyle = NSDateFormatterLongStyle;
        // build a long string for the date
        dateString = [[NSAttributedString alloc] initWithString:[dateFormatter stringFromDate:date]
                                                     attributes:attributes];
        // set the longStyleMinimumWidth to the width of that string
        longStyleMinimumWidth = ceil([dateString size].width);

        // set the formatter to full style
        dateFormatter.dateStyle = NSDateFormatterFullStyle;
        // build a full string for the date
        dateString = [[NSAttributedString alloc] initWithString:[dateFormatter stringFromDate:date]
                                                     attributes:attributes];
        // set the fullStyleMinimumWidth to the width of that string
        fullStyleMinimumWidth = ceil([dateString size].width);

    });
    
    // use the calculated values to decide which date style is more appropriate for display
    if (width < mediumStyleMinimumWidth) {
        dateFormatter.dateStyle = NSDateFormatterShortStyle;
    } else if (width < longStyleMinimumWidth) {
        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
    } else if (width < fullStyleMinimumWidth) {
        dateFormatter.dateStyle = NSDateFormatterLongStyle;
    } else {
        dateFormatter.dateStyle = NSDateFormatterFullStyle;
    }
    
}

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    
    if ([[theItem itemIdentifier] isEqualToString:kDeleteToolIdentifier]) {
        if (self.selectedObjects.count > 1) {
            theItem.label = NSLocalizedString(@"Delete Notes Caption", @"Delete Notes Caption");
        } else {
            theItem.label = NSLocalizedString(@"Delete Note Caption", @"Delete Note Caption");
        }
        // Tags toolbar item enabled only if lists not collapsed
        return [self canDelete];
    }

    return theItem.isEnabled;
    
}

#pragma mark utility column methods
// private

- (void)updateListScroller
{
    
	// make sure the last column is correctly sized
	
	BOOL useScroller = NO;
	
	if ([self noteCreatedColumnVisible] || [self noteModifiedColumnVisible]) {
		// if we have more than 1 column use horizontal scroller
		useScroller = YES;
	}
    
	NSScrollView *tableScrollView = [self tableScrollView];
    
	if (!tableScrollView) {
		// something wrong, parent scrollview not found
		return;
	}
	
	if ([tableScrollView hasHorizontalScroller] && useScroller) {
		// we are already set, so return
		return;
	}
	
	[tableScrollView setHasHorizontalScroller:useScroller];
	NSTableColumn *nameColumn = [self.tableView tableColumnWithIdentifier:kNoteTitleColumnIdentifier];
	if (useScroller) {
		[self.tableView setColumnAutoresizingStyle:NSTableViewNoColumnAutoresizing];
		// retrieve last width of 1st column and use it
		[nameColumn setWidth:self.lastTitleColumnWidth];
	} else {
		// remember last width of 1st column
		self.lastTitleColumnWidth = [nameColumn width];
		// fit the column into the available size
		[nameColumn setWidth:[tableScrollView contentSize].width - 3.6];  // 3.6 is an arbitrary value that seems to fit well (maybe takes into account tableView's margins)
		[self.tableView setColumnAutoresizingStyle:NSTableViewLastColumnOnlyAutoresizingStyle];
	}
	
}

// public
- (void)toggleNoteCreatedColumn
{
    
    // call super to do the toggle
	[super toggleVisibilityColumnWithIdentifier:kNoteCreatedColumnIdentifier];
    
    // handle the horizontal scroller
	[self updateListScroller];
    
    if ([self noteCreatedColumnVisible]) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (BOOL)noteCreatedColumnVisible
{
	
	return [super isVisibleColumnWithIdentifier:kNoteCreatedColumnIdentifier];
	
}

- (void)setNoteCreatedColumnVisible:(BOOL)value
{
    
    // call super to do the task
	[super setVisibleColumn:value withIdentifier:kNoteCreatedColumnIdentifier];

    // handle the horizontal scroller
    [self updateListScroller];
    
    if (value) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (void)toggleNoteModifiedColumn
{
    
    // call super to do the toggle
	[super toggleVisibilityColumnWithIdentifier:kNoteModifiedColumnIdentifier];

    // handle the horizontal scroller
	[self updateListScroller];

    if ([self noteModifiedColumnVisible]) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (BOOL)noteModifiedColumnVisible
{
	
	return [super isVisibleColumnWithIdentifier:kNoteModifiedColumnIdentifier];
	
}

- (void)setNoteModifiedColumnVisible:(BOOL)value
{
	
    // call super to do the task
	[super setVisibleColumn:value withIdentifier:kNoteModifiedColumnIdentifier];

    // handle the horizontal scroller
    [self updateListScroller];
    
    if (value) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (void)setSortColumn:(NSString *)columnIdentifier toKey:(NSString *)key
{
    
    // get the wanted column
	NSTableColumn *column = [self.tableView tableColumnWithIdentifier:columnIdentifier];
	
	if (column) {
		// we got it
        // init a nil sort descriptor
		NSSortDescriptor *descriptor = nil;
        // make a copy of our sort descriptors array
		NSMutableArray *sortArray = [[NSMutableArray alloc] initWithArray:[self sortDescriptors] copyItems:YES];
		for (NSSortDescriptor *sortDescriptor in sortArray) {
			// iterate all descriptors
			if ([[sortDescriptor key] isEqualToString:key]) {
				// found the descriptor that uses the same key we want to set, remove it from the array
				// we'll then move it to the top of the array
				[sortArray removeObject:sortDescriptor];
                // store it in our descripto var
                descriptor = sortDescriptor;
                // bail out of the loop
				break;
			}
		}
		
		if (!descriptor) {
			// we don't have yet the descriptor we need, so try to get one from prototype
			descriptor = [column sortDescriptorPrototype];
			if (descriptor) {
				// use prototype settings to init our custom sort
				descriptor = [[NPNotesArraySortDescriptor alloc] initWithKey:[descriptor key]
                                                                   ascending:[descriptor ascending]
                                                                    selector:[descriptor selector]];
			} else {
				// no prototype found, so use the key passed as argument to init our sorter
				descriptor = [[NPNotesArraySortDescriptor alloc] initWithKey:key
                                                                   ascending:NSOrderedAscending ? YES : NO
                                                                    selector:@selector(localizedCaseInsensitiveCompare:)];
			}
			
		}
		
		// put the sorter on top of the array
		[sortArray insertObject:descriptor atIndex:0];
		
		// set our sorters array
		[self setSortDescriptors:sortArray];
        
	}
	
}

#pragma mark - notes handling
// private
- (NPNote *)newNoteWithName:(NSString *)noteName
{

    // first check
    if (self.emptyNote) {
        // got an empty note already, make sure to fill it with blank info
//        if ((self.selectedObjects.count == 1) &&
//            (self.selectedObjects[0] == self.emptyNote)) {
//            return self.emptyNote;
//        }
        [NPNote blankNote:self.emptyNote
                 withName:nil
            forCategories:nil];
    } else {
        // create one
        self.emptyNote = [NPNote newEmptyNoteInManagedObjectContext:self.managedObjectContext];
    }
    
    // make sure to link it to currently selected categories
    self.emptyNote.categories = [NSSet setWithArray:[self selectedCategories]];
    
    // add empty note to the include set
    [self.notesToIncludeInFilter addObject:self.emptyNote];
    
    return self.emptyNote;
    
}

- (NPNote *)noteWithNote:(NPNote *)note;
{
    
    // ask for a duplicate to the NPNote class
    return [NPNote noteWithNote:note inManagedObjectContext:self.managedObjectContext
                  forCategories:[NSSet setWithArray:[self.categoriesController selectedPlainCategories]]];
	
}

// public
- (void)newNoteEditingName:(BOOL)editName;
{

    // context
    NSManagedObjectContext *context = self.managedObjectContext;
    // undo
    NSUndoManager *undoManager = context.undoManager;

    // make action discardable and set ourselves as the target, later we may want to discard it
    [undoManager setActionIsDiscardable:YES];
//    [[undoManager prepareWithInvocationTarget:self] newNoteEditingName:NO];
    [[undoManager prepareWithInvocationTarget:self] removeNewNote];
    if (![undoManager isUndoing]) {
        [undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
    }
    
    // process changes here since we're about to disable the undo registration
    [context processPendingChanges];
    // disable core data undo registration here, we have already set this method to handle the undo calls
    [undoManager disableUndoRegistration];

//    if ([undoManager isUndoing]) {
//        
//        // we're undoing adding a note, let's check if there's one around
//        if (self.emptyNote) {
//            
//            // found one, remove it from the list of wanted objects
//            [self.notesToIncludeInFilter removeObject:self.emptyNote];
//            // remove it from the controller
//            [self removeObject:self.emptyNote];
//
//        }
//        
//    } else {
    
    // create a note if needed, this method call will handle eventual existing empty notes
    NPNote *newNote = [self newNoteWithName:nil];
    
    // add it to the controller, will be selected as set in IB
    [self addObject:newNote];
    
    if (editName) {
        double delayInSeconds = .0;
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            // sanity check
            if ([self indexValid:self.selectionIndex]) {
                [self.tableView editColumn:0
                                       row:self.selectionIndex
                                 withEvent:nil
                                    select:YES];
            }
        });
    }

//    }
    
    // reenable undo registration  before leaving
    [context processPendingChanges];
    [undoManager enableUndoRegistration];

}

- (void)removeNewNote
{
    
    // context
    NSManagedObjectContext *context = self.managedObjectContext;
    // undo
    NSUndoManager *undoManager = context.undoManager;
    
    // make action discardable and set ourselves as the target, later we may want to discard it
    [undoManager setActionIsDiscardable:YES];
    [[undoManager prepareWithInvocationTarget:self] newNoteEditingName:NO];
    if (![undoManager isUndoing]) {
        [undoManager setActionName:NSLocalizedString(@"Remove New Note", @"Remove New Note Undo")];
    }
    
    // process changes here since we're about to disable the undo registration
    [context processPendingChanges];
    // disable core data undo registration here, we have already set this method to handle the undo calls
    [undoManager disableUndoRegistration];
    
    if (self.emptyNote) {
        
        // found one, remove it from the list of wanted objects
        [self.notesToIncludeInFilter removeObject:self.emptyNote];
        // remove it from the controller
        [self removeObject:self.emptyNote];
        
    }
    
    // reenable undo registration  before leaving
    [context processPendingChanges];
    [undoManager enableUndoRegistration];
    
}

- (void)deleteArrangedObjects
{
    
    NSArray *foundObjects = [NSArray arrayWithArray:self.arrangedObjects];
    [self attemptNotesDeletion:foundObjects askForCategoryRemoval:NO];
    
}

- (void)attemptNotesDeletion:(NSArray *)notes askForCategoryRemoval:(BOOL)askForCategoryRemoval
{

    if (![self canDelete]) {
        
        NSBeep();
        if ([self.categoriesController.selection valueForKeyPath:@"categoryName"] == NSBindingSelectionMarker.multipleValuesSelectionMarker) {
            // we have more than one Category object selected, tell it to the user
            [NSAlert showSheetModalForWindow:self.tableView.window
                                     message:NSLocalizedString(@"Can't remove notes when more than one category is selected", @"Can't remove notes when more than one category is selected")
                             informativeText:NSLocalizedString(@"Select only one category and try again", @"Select only one category and try again")
                                  alertStyle:NSAlertStyleInformational
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"OK", @"OK")]
                      suppressionButtonTitle:nil
                                   onDismiss:nil
                                    onCancel:nil];
        }
        return;
        
    }
    
    // warning delete all only if selection count is different from all objects count
    NSUInteger notesToDeleteCount = notes.count;
    NSUInteger allObjectsCount = [self.arrangedObjects count];
    NSUInteger selectedCount = [self.selectedObjects count];
    BOOL deleteAll = ((notesToDeleteCount == allObjectsCount) && (allObjectsCount != selectedCount));

    if ([self.categoriesController plainCategorySelected] && askForCategoryRemoval) {
        
		// if a category is selected user have to decide if remove notes from category or delete them from the database
        NSString *selectedCategories = [NSString stringWithFormat:@"%@: %@",
                                        (self.categoriesController.selectedObjects.count == 1 ? NSLocalizedString(@"Selected category is", @"Selected category is") :
                                         NSLocalizedString(@"Selected categories are", @"Selected categories are")),
                                        [self.categoriesController selectedCategoryNames]];
        
        NSString *message;
        if (deleteAll) {
            message = NSLocalizedString(@"Do you want to delete ALL the found notes or remove them from the selected category?", @"Remove found from Category Message");
        } else if (notes.count == 1) {
            NPNote *note = notes[0];
            NSString *noteTitle = (note.noteTitle ? note.noteTitle : NSLocalizedString(@"New Note", @"New Note"));
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the note “%@” or remove it from the selected category?", @"Remove Note from Category Message"), noteTitle];
        } else {
            message = NSLocalizedString(@"Do you want to delete the selected notes or remove them from the selected category?", @"Remove Selected from Category Message");
        }
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:selectedCategories
                              alertStyle:NSAlertStyleWarning
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Remove from Category", @"Remove Notes from Category"), NSLocalizedString(@"Delete", @"Delete")]
                  suppressionButtonTitle:nil
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                   
                                   if (buttonIndex == 0) {
                                       
                                       // remove selected notes from selected categories
                                       
                                       [self removeNotes:notes];
                                       
                                       
                                   } else {
                                       
                                       // delete notes from the store
                                       [self deleteNotes:notes];
                                       
                                   }
                                   
                               }
                                onCancel:nil];
        
    } else {
        
        // check for option key pressed
        NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
        BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);
        
       // warning delete all only if selection count is different from all objects count
        if (deleteAll || !optionPressed) {
            
            NSString *message;
            if (deleteAll) {
                message = NSLocalizedString(@"Do you want to delete ALL the found notes?", @"Delete Found Notes Message");
            } else if (notes.count == 1) {
                NPNote *note = notes[0];
                NSString *noteTitle = (note.noteTitle ? note.noteTitle : NSLocalizedString(@"New Note", @"New Note"));
                message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the note “%@”?", @"Delete Note Message"), noteTitle];
            } else {
                message = NSLocalizedString(@"Do you want to delete the selected notes?", @"Delete Selected Notes Message");
            }
            
            // no category is selected and no option key pressed, so user have to decide if really wants to delete them from the database
            [NSAlert showSheetModalForWindow:self.tableView.window
                                     message:message
                             informativeText:nil
                                  alertStyle:NSAlertStyleWarning
                           cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                           otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete")]
                      suppressionButtonTitle:nil
                                   onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                       
                                       // delete notes from the store
                                       [self deleteNotes:notes];
                                       
                                   }
                                    onCancel:nil];

        } else {
            
            // no category is selected and option key pressed, so delete notes without asking
            [self deleteNotes:notes];
            
        }
        
    }
    
}

- (void)deleteNotes:(NSArray *)notes
{
    
    NSManagedObjectContext *context = self.managedObjectContext;
    
    NSMutableArray *notesToDelete = [notes mutableCopy];
        
    NSUndoManager *undoManager = context.undoManager;
    
    // handle the undo
    NSString *actionName;
    if (notes.count == 1) {
        actionName = NSLocalizedString(@"Delete Note", @"Delete Note Undo");
    } else {
        actionName = NSLocalizedString(@"Delete Notes", @"Delete Notes Undo");
    }
    [undoManager setActionName:actionName];
    
    // let's check if there's one empty note around
    if (self.emptyNote) {

        NSUInteger emptyNoteIndex = [notes indexOfObject:self.emptyNote];
        if (emptyNoteIndex != NSNotFound) {
            
            // found one,
            // make action discardable and set ourselves as the target, later we may want to discard it
            [undoManager setActionIsDiscardable:YES];
            [[undoManager prepareWithInvocationTarget:self] newNoteEditingName:NO];

            // disable undo for this steps
            [context processPendingChanges];
            [undoManager disableUndoRegistration];
            
            // remove it from the list of wanted objects
            [self.notesToIncludeInFilter removeObject:self.emptyNote];
            // remove it from the controller
            [self removeObject:self.emptyNote];
            
            // re-enable undo
            [context processPendingChanges];
            [undoManager enableUndoRegistration];

            if (notes.count > 1) {
                // remove it from the array
                [notesToDelete removeObjectAtIndex:emptyNoteIndex];
//                NSMutableArray *newNotes = [notes mutableCopy];
//                [newNotes removeObjectAtIndex:emptyNoteIndex];
//                notes = [NSArray arrayWithArray:newNotes];
            } else {
                // job done already
                return;
            }

        }
        
    }
    
    self.categoriesController.ignoreObservation = YES;
    
    if ([self.delegate respondsToSelector:@selector(deleteNotes:)]) {
        
        // leave it to the delegate
        [self.delegate deleteNotes:notesToDelete];
        
    } else {
        
        // talk to the MOC ourselves
//        [context performBlockAndWait:^{
            for (NPNote *note in notesToDelete) {
                if ([note isEqualTo:self.emptyNote]) {
                    self.emptyNote = nil;
                }
                // kill relationships
                [note setCategories:nil];
                // delete the note
                [context deleteObject:note];
            }
//        }];

    }
        
    self.categoriesController.ignoreObservation = NO;

    // kill relationships - removed, done by delete methods
//    [self removeObjects:notes];
    
    // trigger parent controller observation
    [self.categoriesController rearrangeObjects];

}

- (void)removeNotes:(NSArray *)notes
{

    // remove notes from selected categories
    
    // Undo
    NSString *actionName;
    if (notes.count == 1) {
        actionName = NSLocalizedString(@"Remove Note from Category", @"Remove Note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove Notes from Category", @"Remove Notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // inform the delegate
    if ([self.delegate respondsToSelector:@selector(willRemoveNotes:)]) {
        [self.delegate willRemoveNotes:notes];
    }
    
    // just tell super
    [self removeObjects:notes];

}

- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories
{

    // make sure to start a new undo group
    [self.managedObjectContext.undoManager beginUndoGrouping];

    // handle the undo name
    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Remove Note from Category", @"Remove Note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove Notes from Category", @"Remove Notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];

    for (NPCategory *category in categories) {
        // iterate the Category objects
        [category removeNotes:[NSSet setWithArray:notes]];
    }

    // close the undo group
    [self.managedObjectContext.undoManager endUndoGrouping];

}

#pragma mark - Categories handling

- (NSArray *)selectedCategories
{
    
    // get an array of plain selected categories
    return [self.categoriesController selectedPlainCategories];

}

- (BOOL)canEditTags
{
    
    NSUInteger selectedCount = self.selectionIndexes.count;
    
    // can't edit if no note is selected
    if (selectedCount == 0) return NO;
    
    if (selectedCount > 1) {
        
        // get all linked categories (@distinctUnionOfSets is supposed to return a NSSet, but returns an array instead)
        NSSet *categories = [NSSet setWithArray:[self.selection valueForKeyPath:@"@distinctUnionOfSets.categories"]];
        
        for (NPNote *note in self.selectedObjects) {
            // iterate all the selected notes
            if (![categories isEqualToSet:note.categories]) {
                // all linked categories must match to be editable
                return NO;
                
            }
            
        }
        
    }
  
    return YES;

}

#pragma mark - Filter handling

- (BOOL)filterNotes:(NSString *)findString
         searchMode:(searchMode)searchMode
      keepSelection:(BOOL)keepSelection
              error:(NSError * __autoreleasing *)error;
{
    
    // clear the new notes set
    [self.notesToIncludeInFilter removeAllObjects];
    
    // reset the filter to default
    NSPredicate *filterPredicate = [NSPredicate predicateWithFormat:@"trashFlag = NO OR (self IN %@)", self.notesToIncludeInFilter];
    
    if (findString.length > 0) {
        // some string to be found
        if (searchMode == searchModeEasy) {
        
            // search both the text and the title of the note
            filterPredicate = [NSPredicate predicateWithFormat:@"(trashFlag = NO AND (noteText CONTAINS[cd] %@ OR noteName CONTAINS[cd] %@)) OR (self IN %@)", findString, findString, self.notesToIncludeInFilter];

        } else {
            
            if (![NPGlobalConstants regexValid:findString error:error]) {
//                if (error != NULL) {
//                    NSLog(@"Regex Error: %@", [*error localizedDescription]);
//                }
                NSBeep();
                return NO;
            }
            
            // search both the text and the title of the note
            findString = [NSString stringWithFormat:@".*(%@).*", findString];
            filterPredicate = [NSPredicate predicateWithFormat:@"(trashFlag = NO AND (noteText MATCHES[cd] %@ OR noteName MATCHES[cd] %@)) OR (self IN %@)", findString, findString, self.notesToIncludeInFilter];
            
        }
    }
    
    // needed to remember current selection (one would think NSArrayController takes care of this, but seems it does not when filtering or sorting, only when changing contents - which really seems odd)
    NSArray *selectedNotes = nil;
    if (keepSelection) {
        selectedNotes = self.selectedObjects;
    }
    
    // set the new filter
    self.filtering = YES;
    self.filterPredicate = filterPredicate;
    self.filtering = NO;

    if ([self.arrangedObjects count] > 0) {
        // something found
        
        if (keepSelection) {
            // try to keep selection
            [self selectObjects:selectedNotes scrollingToSelection:YES];
        }
        
        if (self.selectionIndex == NSNotFound) {
            // try to avoid empty selection
            self.selectionIndex = 0;
        }
        
    }
    
    return YES;
    
}

- (void)resetFilter
{
    
    // reset the filter to default
    NSPredicate *filterPredicate = [NSPredicate predicateWithFormat:@"trashFlag = NO OR (self IN %@)", self.notesToIncludeInFilter];

    // set the new filter
    self.filterPredicate = filterPredicate;

}

#pragma mark - import handling

// private

- (void)importNotesWithDictionary:(NSDictionary *)addDictionary
{
	
	// called by progress panel with a dictionary contaning an array of URLs and maybe other optional objects
	
    // required key
	NSArray *notes = addDictionary[@"notes"];
    if (notes) {
        // optional keys
        NPProgressPanelController *progressPanel = addDictionary[@"progressPanel"];
        void (^completionHandler)(NSArray *) = addDictionary[@"completionHandler"];
        
        // call the importer method with the URLs array
        [self importNotes:notes
        withProgressPanel:progressPanel
        completionHandler:completionHandler];
    }
	
}

- (void)importNotes:(NSArray *)notes
  withProgressPanel:(NPProgressPanelController *)progressPanel
  completionHandler:(void (^)(NSArray *importedNotes))completionHandler
{
 
    // vars needed to handle the batch import and the progress panel
	NSUInteger notesCount = notes.count;
	NSUInteger count = 0;
	
	if (notesCount == 0) {
		// no notes to add
		return;
	}
	
	if (progressPanel) {
		// we have a progress panel to handle
        dispatch_async(dispatch_get_main_queue(), ^{
            [progressPanel setMessage:NSLocalizedString(@"Importing note:", @"Importing Note Message")];
        });
	}
    
    // init an array ready to hold the added note items
	NSMutableArray *addedNotes = [[NSMutableArray alloc] initWithCapacity:notes.count];

    while (count < notesCount) {
        
        // batch add 15 notes at a time
        NSRange batchRange = NSMakeRange(count, MIN(kBatchCount, notesCount - count));
        // fill a subarray with 15 or less Note objects
        NSArray *batchArray = [notes subarrayWithRange:batchRange];
        
        // process batches in own autorelease pool
        @autoreleasepool {
            
            for (NPNote *note in batchArray) {
                // increment count
                count++;
                if (progressPanel) {
                    // handle the progress panel
                    dispatch_async(dispatch_get_main_queue(), ^{
                        double delta = (count * 100)/notesCount;
                        if (delta > [progressPanel progressBarValue]) {
                            [progressPanel setProgressBarValue:delta];
                        }
                        
                        NSString *noteTitle = note.noteTitle;
                        if (!noteTitle) {
                            noteTitle = kEmptyNoteName;
                        }
                        
                        [progressPanel setDetails:noteTitle];
                    });
                    
                    if ([progressPanel stopped]) {
                        // user stopped the import, set count var to exit the add loop
                        count = notesCount;
                        //					NSLog(@"Stop executed");
                        // exit the batch loop
                        break;
                    }
                    
                }
                
                // create the note item
                NPNote *noteItem = [self noteWithNote:note];
                
                if (noteItem) {
                    // valid Note object, add it to the array to process,
                    [addedNotes addObject:noteItem];
                }
                
            }
            
            // save the batch
            NSError * __autoreleasing error;
            [self.managedObjectContext save:&error];
            if (error) {
                NSLog(@"Error saving import batch");
            }
            
        }
        
    }
    
    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}
    
    if (completionHandler) {
        // execute the completion block, if any
        completionHandler(addedNotes);
    }

}

- (void)importNotes:(NSArray *)notes
{

    // create a completion handler to be executed once import is complete, not needed here currently
//    id __weak refToSelf = self;
//    void (^completionHandler)(NSArray *);
//    completionHandler = ^(NSArray *importedNotes) {
//        // add notes to the controller
//        [refToSelf addObjects:importedNotes];
//    };

    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotes:intoCategories:completionHandler:)]) {
        // tell it to the delegate
        [self.delegate tableArrayController:self
                                importNotes:notes
                             intoCategories:[self selectedCategories]
                          completionHandler:NULL];
    } else {
        // do it ourselves
        if (notes.count > kBatchCount) {
            // if notes to process are more than 15 , use a progress panel thread
            NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
            
            
            // execute the add from a progress panel sheet thread
            [progressPanel runWithWindow:[self.tableView window]
                                  target:self
                                selector:@selector(importNotesWithDictionary:)
                          userDictionary:@{@"notes": notes}];
            
        } else {
            // process them straight away in main thread
            [self importNotes:notes
            withProgressPanel:nil
            completionHandler:NULL];
        }
    }

}

- (void)importNotesAtURLs:(NSArray *)URLs
{
	
    // we don't know how to handle this, leave it to the delegate
   if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotesAtURLs:intoCategories:completionHandler:)]) {
        [self.delegate tableArrayController:self
                        importNotesAtURLs:URLs
                             intoCategories:[self selectedCategories]
                          completionHandler:NULL];
    }
	
}

#pragma mark - export handling

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
	
    // we don't know how to handle this, leave it to the delegate
    if ([self.delegate respondsToSelector:@selector(tableArrayController:exportNotes:toURL:exportedFilesNames:)]) {
        [self.delegate tableArrayController:self
                                exportNotes:notesToExport
                                      toURL:noteURL
                         exportedFilesNames:exportedFilesNames];
    }
	
}

#pragma mark - Actions

- (void)deleteRow:(NSInteger)row
{
    
    if (![self canRemove]) {
        
        NSBeep();
        
    } else {
                
        if ([self.arrangedObjects indexValid:row]) {
            
            // call private method asking user how to handle deletion
            [self attemptNotesDeletion:[self.arrangedObjects objectsAtIndexes:[NSIndexSet indexSetWithIndex:row]]
                 askForCategoryRemoval:YES];
            
        }
        
    }
    
}

- (IBAction)deleteSelection:(id)sender
{
    
    // ask for category removal only if not called from menu since menu uses different items for deleting and removing
    [self attemptNotesDeletion:self.selectedObjects askForCategoryRemoval:YES]; //![sender isKindOfClass:[NSMenuItem class]]];

}

- (IBAction)deleteClicked:(id)sender
{
    
    // get the clicked row
    NSInteger clickedRow = [self clickedRow];
    
    [self deleteRow:clickedRow];
    
//    NSArray *notes = self.arrangedObjects;
//    if ([notes indexValid:clickedRow]) {
//        // don't ask for category removal since this method gets called by contextual menu which uses different items for deleting and removing
//        [self attemptNotesDeletion:[notes objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]
//             askForCategoryRemoval:NO];
//    }

}

- (IBAction)unlinkSelectedNotes:(id)sender
{
    
    if ([self canRemove]) {
        // just call the built-in remove method of NSArrayController which by default removes relationships of selected objects when they are bound to another controller
        [self remove:self];
        
    } else {
        
        // can't remove, complain wih a beep
        NSBeep();
        
    }
    
}

- (IBAction)unlinkClickedNote:(id)sender
{
    
    if ([self canRemove]) {
        
        // get the clicked row
        NSInteger clickedRow = [self clickedRow];
        
        NSArray *notes = self.arrangedObjects;
        if ([notes indexValid:clickedRow]) {
            // just call the built-in removeObject method of NSArrayController which by default removes relationship of passed object when it is bound to another controller
            [self removeObject:self.arrangedObjects[clickedRow]];
        }

    } else {
        
        // can't remove, complain wih a beep
        NSBeep();
        
    }
    
}

- (IBAction)unlinkAllNotes:(id)sender
{
    [self removeNotes:self.arrangedObjects];
}

#pragma mark - Table View Datasource

- (NSString *_Nonnull)fileType
{
    return [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
}

- (NSString *_Nonnull)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
                          fileNameForType:(NSString *)fileType
{
    NSString *noteName = NSLocalizedString(@"Note", @"Note");
    NSString *ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:fileType];

    if ([filePromiseProvider isKindOfClass:[NPPasteboardNoteRow class]]) {
        NPPasteboardNoteRow *row = (NPPasteboardNoteRow *)filePromiseProvider;
        NPNote *note = self.arrangedObjects[[row rowIndex].firstIndex];
        if (note) {
            // get a name for the file
            noteName = [[note.noteTitle stringByReplacingOccurrencesOfString:@":" withString:@"-"]
                        stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
        }
    }

    if (ext) {
        // add the extension if we got one
        noteName = [noteName stringByAppendingPathExtension:ext];
    }
    return noteName;
}

- (void)filePromiseProvider:(NSFilePromiseProvider *)filePromiseProvider
          writePromiseToURL:(NSURL *)url
          completionHandler:(void (^)(NSError * _Nullable))completionHandler
{
    if ([filePromiseProvider isKindOfClass:[NPPasteboardNoteRow class]]) {
        NPPasteboardNoteRow *row = (NPPasteboardNoteRow *)filePromiseProvider;
        NPNote *note = self.arrangedObjects[[row rowIndex].firstIndex];

        [self exportNotes:@[note]
                    toURL:url
       exportedFilesNames:nil];
    }
    completionHandler(nil);
}

// Drag & drop
- (NSDragOperation)tableView:(NSTableView *)aTableView
				validateDrop:(id < NSDraggingInfo >)info
				 proposedRow:(NSInteger)row
	   proposedDropOperation:(NSTableViewDropOperation)operation
{
    
    // get the dragging source
    id dragSource = [info draggingSource];
    if ([dragSource isKindOfClass:[NSTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        
        if (sourceController.managedObjectContext != self.managedObjectContext) {
            // source comes from another document
  			// accept the drop on a whole table level
			[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
            // return a copy operation
            return NSDragOperationCopy;
            
        } else if (sourceController == self) {
            // source is our own table
            // accept row indexes only for duplication
            if ([info draggingSourceOperationMask] != NSDragOperationCopy) {
                // invalidate the drop
                return NSDragOperationNone;
            } else {
                // accept the drop on a whole table level
                [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                // return whatever operation is proposed
                return [info draggingSourceOperationMask];
            }
        }
        
    } else {
        // must be files, accept the drop on a whole table level
        
        // check for files using Filenames pasteboard type, using URL pasteboard type will get only 1 item
        NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSPasteboardTypeFileURL];
        
        // get them into a set
        NSSet *filePathsSet = [NSSet setWithArray:filePaths];
        filePathsSet = [filePathsSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
            
            // check for aliases
            NSNumber __autoreleasing *value = nil;
            
            if ([[NSURL fileURLWithPath:obj] getResourceValue:&value
                                                       forKey:NSURLIsAliasFileKey
                                                        error:nil]) {
                if (value.boolValue) {
                    // it's an alias, needs to be resolved but sandbox doesn't like it
                    // so ignore this item
                    return NO;
                }
                
            } else {
                // some error occurred
                return NO;
                
            }
            
            return  YES;
            
        }];
        
        // get the filtered set back into the array
        filePaths = filePathsSet.allObjects;
        
        if (filePaths.count > 0) {
            // accept the drop on a whole table level
            [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
            // tell how much items we're dragging
            [info setNumberOfValidItemsForDrop:filePaths.count];
            // return a copy operation
            return NSDragOperationCopy;
        }
        
    }

    // no valid data found, invalidate the drop
    return NSDragOperationNone;

}


- (void)tableView:(NSTableView *)tableView updateDraggingItemsForDrag:(id<NSDraggingInfo>)draggingInfo {
    // get the dragging source
    id dragSource = [draggingInfo draggingSource];
    if ([dragSource isKindOfClass:[NPTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        // self drop don't change formation
        if (sourceController == self) {
            return;
        }
    }
    draggingInfo.draggingFormation = NSDraggingFormationPile;
}

// Invoked by aTableView when the mouse button is released over a table view that previously decided to allow a drop.
- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
    
	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
	if (data) {
        // got some rowIndex data
        
        // Undo handling
        NSString *actionName;

        // get dragged notes indexes
        NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchivedObjectOfClass:NSIndexSet.class
                                                                   fromData:data
                                                                      error:nil];
//        [NSKeyedUnarchiver unarchiveObjectWithData:data];
        
        // get the dragging source
        id dragSource = [info draggingSource];
        
        if ([dragSource isKindOfClass:[NSTableView class]]) {
            // dragging source is one of our application tables, cast it properly and get its controller
            NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
            
            // get the dragged objects in an array
            NSArray *draggedObjects = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];

            if ([sourceController isKindOfClass:[NPCategoriesArrayController class]]) {
                // drag comes from a category list in a different document
                
                for (NPCategory *category in draggedObjects) {
                    // iterate categories and get their related Note objects
                    [self importNotes:category.notes.allObjects];
                    
                    if (draggedObjects.count == 1) {
                        actionName = NSLocalizedString(@"Copy Category Contents", @"Copy Category Contents Undo");
                    } else {
                        actionName = NSLocalizedString(@"Copy Categories Contents", @"Copy Categories Contents Undo");
                    }

                }
                
            } else {
                
                if (sourceController.managedObjectContext != self.managedObjectContext) {
                    // subtle difference, source is from a different document, so we call the action a copy
                    
                    if (draggedObjects.count == 1) {
                        actionName = NSLocalizedString(@"Copy Note", @"Copy Note Undo");
                    } else {
                        actionName = NSLocalizedString(@"Copy Notes", @"Copy Notes Undo");
                    }

                } else {
                    // subtle difference, source is from the same document, so we call the action a duplication
               
                    if (draggedObjects.count == 1) {
                        actionName = NSLocalizedString(@"Duplicate Note", @"Duplicate Note Undo");
                    } else {
                        actionName = NSLocalizedString(@"Duplicate Notes", @"Duplicate Notes Undo");
                    }
                    
                }
                
                // call same action method
                [self importNotes:draggedObjects];
                
            }

            // set name for the undo
            [self.managedObjectContext.undoManager setActionName:actionName];
            
            // we're done
            return YES;
            
        }
        
	}
    
    // if we reach here we likely have to deal with dragged files
	NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSPasteboardTypeFileURL];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
		
		[self importNotesAtURLs:URLs];
		
        // we're done
		return YES;
		
	}
	
    // no valid data found, abort the drop
	return NO;
	
}

- (NSArray *)imageComponentsForDragAtIndex:(NSUInteger)index
{
    NSImage *image;
    NSDraggingImageComponent *imageComponent;
    NSMutableArray *components = [NSMutableArray arrayWithCapacity:2];
    
    imageComponent = [NSDraggingImageComponent draggingImageComponentWithKey:NSDraggingImageComponentIconKey];
    image = [NSImage imageNamed:@"Note"];
    NSRect imageFrame = NSMakeRect(0, 0, image.size.width, image.size.height);
    imageComponent.frame = imageFrame;
    imageComponent.contents = image;
    [components addObject:imageComponent];
    
    imageComponent = [NSDraggingImageComponent draggingImageComponentWithKey:NSDraggingImageComponentLabelKey];
    NSPoint offset = NSZeroPoint;
    image = [self.tableView dragImageForRowsWithIndexes:[NSIndexSet indexSetWithIndex:index]
                                           tableColumns:@[self.tableView.tableColumns[0]]
                                                  event:[NSApp currentEvent]
                                                 offset:&offset];
    imageComponent.frame = NSMakeRect(imageFrame.size.width + 5, (imageFrame.size.height - image.size.height) / 2, image.size.width, image.size.height);
    imageComponent.contents = image;
    [components addObject:imageComponent];
    
    return components;
}

- (void)tableView:(NSTableView *)tableView
  draggingSession:(NSDraggingSession *)session
 willBeginAtPoint:(NSPoint)screenPoint
    forRowIndexes:(nonnull NSIndexSet *)rowIndexes {
    session.draggingFormation = NSDraggingFormationDefault;
}

- (void)tableView:(NSTableView *)tableView draggingSession:(nonnull NSDraggingSession *)session endedAtPoint:(NSPoint)screenPoint operation:(NSDragOperation)operation {
    if (operation == NSDragOperationDelete) {
        // get the data for the row index type
        NSMutableIndexSet *rowIndexes = [[NSMutableIndexSet alloc] init];
        
        // set drop frames
        NSView *referenceView = tableView;
        [session enumerateDraggingItemsWithOptions:NSDraggingItemEnumerationClearNonenumeratedImages
                                           forView:referenceView
                                           classes:@[NSPasteboardItem.class]
                                     searchOptions:@{}
                                        usingBlock:^(NSDraggingItem * _Nonnull draggingItem, NSInteger idx, BOOL * _Nonnull stop) {
            id item = draggingItem.item;
            
            NSData *data = [(NSPasteboardItem *)item  dataForType:kRowIndexesDataType];
            if (data) {
                NSIndexSet *rowIndex = [NSKeyedUnarchiver unarchivedObjectOfClass:NSIndexSet.class
                                                                         fromData:data
                                                                            error:nil];
                [rowIndexes addIndexes:rowIndex];
            }
        }];
        
        NSMutableArray<NPNote *> *notes = [[NSMutableArray<NPNote *> alloc ] init];
        [rowIndexes enumerateIndexesUsingBlock:^(NSUInteger idx, BOOL * _Nonnull stop) {
            [notes addObject:self.arrangedObjects[idx]];
        }];
        
        [self deleteNotes:notes];
    }
}

- (id<NSPasteboardWriting>)tableView:(NSTableView *)tableView pasteboardWriterForRow:(NSInteger)row
{
    return [[NPPasteboardNoteRow alloc] initWithRow:[NSIndexSet indexSetWithIndex:row] andDelegate:self];
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
    
    // declare valid types for our drag
    [pboard declareTypes:@[kRowIndexesDataType, NSPasteboardTypeFileURL] owner:nil];
    
    NSError __autoreleasing *error = nil;
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes
                                         requiringSecureCoding:YES
                                                         error:&error];
    
    if (error) {
        NSLog(@"failed to archive selected notes: %@", error);
        return NO;
    } else {
        [pboard setData:data forType:kRowIndexesDataType];
        
        [pboard setPropertyList:[NSArray arrayWithObject:[self fileType]]
                        forType:NSPasteboardTypeFileURL];
    }
	
	return YES;
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
//- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
//{
//	
//	NSMutableArray *exportedFilesNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
//	
//    // time to create the promised files
//	[self exportNotes:[[self arrangedObjects] objectsAtIndexes:indexSet]
//                toURL:dropDestination
//   exportedFilesNames:exportedFilesNames];
//	
//    // return the names of the created files, this value may not be correct if the export is done in a thread
//	return exportedFilesNames;
//	
//}

#pragma mark - Table View Delegate

- (void)tableViewColumnDidResize:(NSNotification *)aNotification
{
    
    // get the table
    NSTableView *theTable = aNotification.object;
    // make sure we get notified by the correct table
    NSAssert([theTable isEqualTo:self.tableView], @"The ColumnDidResize notification comes not from our tableView");
    
    // get the resized column
    NSTableColumn *theColumn = aNotification.userInfo[@"NSTableColumn"];
    // get the old and new widths
    NSNumber *oldWidth = aNotification.userInfo[@"NSOldWidth"];
    NSNumber *newWidth = @(theColumn.width);
    
    if ([oldWidth isEqualToNumber:newWidth]) {
        // no change, bail out
        return;
    }
    
    // get the correct date formatter and update it
    if ([theColumn.identifier isEqual: @"noteCreated"]) {
        [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
    }
    if ([theColumn.identifier isEqual: @"noteModified"]) {
        [self updateDateFormatter:self.modifiedDateFormatter forWidth:newWidth.doubleValue];
    }
    
    // make sure data get reloaded
    [self.tableView reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:[self.tableView rowsInRect:self.tableView.superview.bounds]]
                              columnIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange([theTable columnWithIdentifier:theColumn.identifier], 1)]];
    
    if ([self.delegate respondsToSelector:@selector(tableViewColumnDidResize:)]) {
        // tell it to the delegate
        [self.delegate tableViewColumnDidResize:aNotification];
    }

    
}

- (void)tableViewColumnDidMove:(NSNotification *)notification
{
    
    if ([self.delegate respondsToSelector:@selector(tableViewColumnDidMove:)]) {
        // tell it to the delegate
        [self.delegate tableViewColumnDidMove:notification];
    }
    
}

- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
{
    
    // time to assign date formatters to the date columns
    
    // make sure we get notified by the correct table
    NSAssert([tableView isEqualTo:self.tableView], @"The didAddRowView call comes not from our tableView");

    // get the index of the creation date column
    NSInteger index = [tableView columnWithIdentifier:@"noteCreated"];
    // get the cell of the column
    NSTableCellView *cell = [rowView viewAtColumn:index];
    // set the correct date formatter for the cell's textField
    cell.textField.formatter = self.createdDateFormatter;
    
    // get the index of the modification date column
    index = [tableView columnWithIdentifier:@"noteModified"];
    // get the cell of the column
    cell = [rowView viewAtColumn:index];
    // set the correct date formatter for the cell's textField
    cell.textField.formatter = self.modifiedDateFormatter;
    
}

#pragma mark - Menu Delegate
// we're the delegate of our contextual menu, this breaks the MVC paradigm since the target of the menu actions is the Main window controller but it's handy to have separate menu delegation handling so to avoid checking which menu is calling delegate methods in Main window controller.
- (void)menuNeedsUpdate:(NSMenu *)menu {
	
	NSInteger clickedRow = [self clickedRow];
	
	if (clickedRow == -1) {
		// no row selected, disable most items
		NSArray *items = [menu itemArray];
		for (NSMenuItem *item in items) {
			if ([item tag] > 200) {
				[item setEnabled:NO];
			}
		}
		
		return;
		
	}
	
    // get the selected indexes
	NSIndexSet *selectedRows = [self selectionIndexes];
    // init a menu item object
	NSMenuItem *item = nil;
	
	if ([selectedRows containsIndex:clickedRow]) {
        // the clicked row is already selected
        
        // set the appropriate menu titles
		item = [menu itemWithTag:kNotesListContextMenuDuplicateTag];
		[item setTitle:NSLocalizedString(@"Duplicate Selected Notes", @"Duplicate Selected Notes")];
		[item setAction:@selector(duplicateSelectedNotes:)];
		
		item = [menu itemWithTag:kNotesListContextMenuOpenSeparateWindowTag];
		[item setTitle:NSLocalizedString(@"Open Selected Notes in Separate Window", @"Open Selected Notes in Separate Window")];
		[item setAction:@selector(openSelectedNotesInSeparateWindow:)];
		
		item = [menu itemWithTag:kNotesListContextMenuDeleteTag];
		[item setTitle:[self titleForDeleteMenu]];
		[item setAction:@selector(deleteSelectedNotes:)];
		
		item = [menu itemWithTag:kNotesListContextMenuRemoveTag];
		[item setTitle:NSLocalizedString(@"Remove Selected Notes From Category", @"Remove Selected Notes")];
		[item setAction:@selector(unlinkSelectedNotes:)];

		item = [menu itemWithTag:kNotesListContextMenuExportTag];
		[item setTitle:NSLocalizedString(@"Export Selected Notes…", @"Export Selected Notes")];
		[item setAction:@selector(exportSelectedNotes:)];
		
	} else {
        // the clicked row is not selected
        
        // set the appropriate menu titles
		item = [menu itemWithTag:kNotesListContextMenuDuplicateTag];
		[item setTitle:NSLocalizedString(@"Duplicate Note", @"Duplicate Note")];
		[item setAction:@selector(duplicateClickedNote:)];
		
		item = [menu itemWithTag:kNotesListContextMenuOpenSeparateWindowTag];
		[item setTitle:NSLocalizedString(@"Open Note in Separate Window", @"Open Note in Separate Window")];
		[item setAction:@selector(openClickedNoteInSeparateWindow:)];
		
		item = [menu itemWithTag:kNotesListContextMenuDeleteTag];
		[item setTitle:NSLocalizedString(@"Delete Note…", @"Delete Note Menu Action")];
		[item setAction:@selector(deleteClickedNote:)];
		
		item = [menu itemWithTag:kNotesListContextMenuRemoveTag];
		[item setTitle:NSLocalizedString(@"Remove Note From Category", @"Remove Note")];
		[item setAction:@selector(unlinkClickedNote:)];
		
		item = [menu itemWithTag:kNotesListContextMenuExportTag];
		[item setTitle:NSLocalizedString(@"Export Note…", @"Export Note")];
		[item setAction:@selector(exportClickedNote:)];
	}
	
}

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    
    if (menuItem.action == @selector(deleteSelection:)) {
        // enable selection deletion only if some note is selected
        return [self canRemove];
    }
    
    return menuItem.isEnabled;
    
}

- (NSString *)titleForDeleteMenu
{
    
    NSString *title;
    
    if (self.selectedObjects.count > 1) {
        title = NSLocalizedString(@"Delete Notes…", @"Delete Notes Menu Action");
    } else {
        title = NSLocalizedString(@"Delete Note…", @"Delete Note Menu Action");
    }
    
    return title;
    
}

@end
