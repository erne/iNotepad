//
//  NPNotesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesArrayController.h"
#import "NPNote+Additions.h"
#import "NPCategoriesArrayController.h"
#import "NPProgressPanelController.h"

@interface NPNotesArrayController ()

// interface handling
//- (void)contextChanged:(NSNotification *)notification;
- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width;
- (void)checkLastColumn;

@property (readwrite, nonatomic) CGFloat lastNameColumnWidth;

// notes handling
//- (void)removeNotesFromAllNotesCategory:(NSArray *)notes;
//- (void)addNotesToAllNotesCategory:(NSArray *)notes;
- (NPNote *)newNoteWithName:(NSString *)noteName;
- (void)undoNewNoteWithName:(NSString *)noteName;
- (NPNote *)noteWithNote:(NPNote *)note;
- (void)attemptNotesDeletion:(NSArray *)notes askForCategoryRemoval:(BOOL)askForCategoryRemoval;
- (void)deleteNotes:(NSArray *)notes;
- (void)removeNotes:(NSArray *)notes;
- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories;
//- (void)addNotes:(NSArray *)notesToAdd withProgressPanel:(ProgressPanelController *)progressPanel;

// import handling
- (void)importNotes:(NSArray *)notes;
- (void)importNotesAtURLs:(NSArray *)URLs;
//- (void)importNotesAtFlattenedURLs:(NSArray *)URLs;
//- (void)importNotesAtURLS:(NSArray *)URLs withProgressPanel:(NPProgressPanelController *)progressPanel;
//- (Note *)noteFromFileURL:(NSURL *)noteURL;

// export handling
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

//- (BOOL)exportString:(NSAttributedString *)stringToExport
//               toURL:(NSURL *)noteURL
//              asType:(NSString *)type;
//
//- (NSString *)exportNote:(Note *)note
//                   toURL:(NSURL *)noteURL
//                  asType:(NSString *)typeUTI;
//
//- (void)exportNotes:(NSArray *)notesToExport
//			  toURL:(NSURL *)noteURL
// exportedFilesNames:(NSMutableArray *)exportedFilesNames
//  withProgressPanel:(NPProgressPanelController *)progressPanel;

// Token properties
//@property (readwrite, nonatomic) BOOL awaken;
//@property (strong, nonatomic) NSArray *selectedCategories;
@property (strong, nonatomic) NSIndexSet *categorySelectionIndexes;

@end

// useful constants
static void* const KVO_CONTEXT_CATEGORY_SELECTION_INDEX = (void *)@"KVO_CONTEXT_CATEGORY_SELECTION_INDEX";

NSString * const noteNameColumnIdentifier = @"noteName";
NSString * const noteCreatedColumnIdentifier = @"noteCreated";
NSString * const noteModifiedColumnIdentifier = @"noteModified";

const NSInteger kNotesListContextMenuDuplicateTag = 201;
const NSInteger kNotesListContextMenuOpenSeparateWindowTag = 203;
const NSInteger kNotesListContextMenuDeleteTag = 204;
const NSInteger kNotesListContextMenuRemoveTag = 206;
const NSInteger kNotesListContextMenuExportTag = 208;

@implementation NPNotesArrayController

// text types
//NSString * const kSimpleTextType = @"com.apple.traditional-mac-plain-text";
//NSString * const kWord97Type = @"com.microsoft.word.doc";
//NSString * const kWord2007Type = @"org.openxmlformats.wordprocessingml.document";
//NSString * const kWord2003XMLType = @"com.microsoft.word.wordml";
//NSString * const kOpenDocumentTextType = @"org.oasis-open.opendocument.text";

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {
        // the preferences for type & encoding
//        self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
//        self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
        self.notesToIncludeInFilter = [[NSMutableArray alloc] initWithCapacity:0];
        self.filterPredicate = [NSPredicate predicateWithFormat:@"trashFlag = NO OR (self IN %@)", self.notesToIncludeInFilter];
    }
    
    return self;
    
}

//- (id)initWithContent:(id)content
//{
//    
//    self = [super initWithContent:content];
//    if (self) {
//        // the preferences for type & encoding
//        self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
//        self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
//    }
//    
//    return self;
//    
//}

- (void)awakeFromNib
{
        
    if (!_awaken) {
        
        [super awakeFromNib];
        
        // init drag operation mask
        [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
        // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
        [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSFilenamesPboardType]];
        //	// register to notice row indexes drags, needed for option drag duplication
        //	[self.tableView registerForDraggedTypes:[NSArray arrayWithObject:kRowIndexesDataType]];
        //	// register for files drag
        //	[self.tableView registerForDraggedTypes:[NSArray arrayWithObject:NSFilenamesPboardType]];
        // leave vertical motion to multiple selection
        [self.tableView setVerticalMotionCanBeginDrag:NO];
        // init var with value from nib
        self.lastNameColumnWidth = [[self.tableView tableColumnWithIdentifier:noteNameColumnIdentifier] width];
        // be sure to fit last column width
        [self checkLastColumn];
        
        // observe the Categories controller
        [self.categoriesController addObserver:self
                                    forKeyPath:@"selectionIndexes"
                                       options:0
                                       context:KVO_CONTEXT_CATEGORY_SELECTION_INDEX];
        
        // observe the context for changes in selected categoies
        //            [[NSNotificationCenter defaultCenter] addObserver:self
        //                                                     selector:@selector(contextChanged:)
        //                                                         name:NSManagedObjectContextObjectsDidChangeNotification
        //                                                       object:self.managedObjectContext];
        
    } else {
        
        [super awakeFromNib];
        
    }
    
}

- (void)dealloc
{
    
    // remove context observation
//    [[NSNotificationCenter defaultCenter] removeObserver:self
//                                                    name:NSManagedObjectContextObjectsDidChangeNotification
//                                                  object:self.managedObjectContext];

    // remove observation from previous selected categories notes
//    [self.categoriesController.arrangedObjects removeObserver:self
//                                         fromObjectsAtIndexes:self.categoriesController.selectionIndexes
//                                                   forKeyPath:@"notes"];

    // remove observation for selected categories indexes
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selectionIndexes"
                                      context:KVO_CONTEXT_CATEGORY_SELECTION_INDEX];
    
    // nil the pageController (unsafe_unretained)
    self.pageController = nil;
    
}

//- (void)contextChanged:(NSNotification *)notification
//{
//    
//    BOOL needsRefresh = NO;
//    
//    NSDictionary *info = notification.userInfo;
//    
//    if ([info.allKeys containsObject:NSUpdatedObjectsKey]) {
//        NSSet *updatedObjects = info[NSUpdatedObjectsKey];
//        if ([self.categoriesController.selectedObjects containsAnyObjectInArray:updatedObjects.allObjects]) {
//            needsRefresh = YES;
//        }
//    }
//
//    if (!needsRefresh &&
//        ([info.allKeys containsObject:NSInsertedObjectsKey] || [info.allKeys containsObject:NSDeletedObjectsKey])) {
//        if (![self.categoriesController categorySelected]) {
//            needsRefresh = YES;
//        }
//    }
//    
//    if (needsRefresh) {
//        // force category selection change to update our content
//        NSArray *selectedCategories = self.categoriesController.selectedObjects;
//        self.categoriesController.selectedObjects = nil;
//        self.categoriesController.selectedObjects = selectedCategories;
//    }
//    
//}


//- (void)rearrangeObjects
//{
//    [super rearrangeObjects];
//}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_CATEGORY_SELECTION_INDEX) {
        NSIndexSet *categoryIndexes = self.categoriesController.selectionIndexes;
        if (![self.categorySelectionIndexes isEqualToIndexSet:categoryIndexes]) {
            self.categorySelectionIndexes = categoryIndexes;
            // clear the new notes array
            [self.notesToIncludeInFilter removeAllObjects];
            // remove Add Note undo
            [self.managedObjectContext.undoManager removeAllActionsWithTarget:self];
        }
    } else {

        BOOL callSuper = YES;

        if ([@[@"noteTitle", @"noteText"] containsObject:keyPath]) {
            
            if ([self.delegate respondsToSelector:@selector(tableArrayControllerCanAbortEditing:)]) {
                if (![self.delegate tableArrayControllerCanAbortEditing:self]) {
                    
                    callSuper = NO;
                    
                }
            }
            
        }
        
        if (callSuper) {
            
            // be sure to call super observer
            [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
            
        }
        
        // we are registered as noteTitle observer via bindings, take advantage of it to update the trashFlag
        if ([keyPath isEqualToString:@"noteTitle"]) {
            
            NPNote *note = (NPNote *)object;
            if ([note faultingState] != 0) {
                // we're transitioning state, leave it alone
                return;
            }
            
            // check if note is empty
            BOOL noteEmpty = [note noteEmpty];
            if (note.trashFlag.boolValue != noteEmpty) {
                // set the trashFlag
                note.trashFlag = @(noteEmpty);
            }
            if (noteEmpty) {
                //            [self.notesToIncludeInFilter addObject:note];
                if (!self.emptyNote) {
                    // set it as our empty note with the default style
//                    [note setDefaultStyle];
                    self.emptyNote = note;
                }
            } else {
                if (note == self.emptyNote) {
                    // our empty note is no longer valid
                    self.emptyNote = nil;
                    //                // keep track of it for undos
                    //                self.lastAddedNote = note;
                }
            }
            
            if ([self.selectedObjects containsObject:note]) {
                if ([self.delegate respondsToSelector:@selector(tableArrayController: objectDataChanged:)]) {
                    [self.delegate tableArrayController:self
                                      objectDataChanged:note];
                }
            }
            
        }

    }

    
    
//    if (object == self.categoriesController) {
//        if ([keyPath isEqualToString:@"selectionIndexes"]) {
//            NSIndexSet *categoryIndexes = self.categoriesController.selectionIndexes;
////            NSArray *selectedObjects = self.categoriesController.selectedObjects;
//            if (![self.categorySelectionIndexes isEqualToIndexSet:categoryIndexes]) {
//                // remove observation from previous selected categories notes
////                if (self.selectedCategories) {
////                    // get indexes of previous selection
////                    NSIndexSet *categoryIndexes = [selectedObjects indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
////                        if ([self.selectedCategories containsObject:obj]) {
////                            return YES;
////                        }
////                        return NO;
////                    }];
////                    [self.categoriesController.arrangedObjects removeObserver:self
////                                                         fromObjectsAtIndexes:categoryIndexes
////                                                                   forKeyPath:@"notes"];
////                }
//                self.categorySelectionIndexes = categoryIndexes;
//                // clear the new notes array
//                [self.notesToIncludeInFilter removeAllObjects];
//                // remove Add Note undo
//                [self.managedObjectContext.undoManager removeAllActionsWithTarget:self];
//                // observe selected categories notes
////                [self.categoriesController.arrangedObjects addObserver:self
////                                                    toObjectsAtIndexes:self.categoriesController.selectionIndexes
////                                                            forKeyPath:@"notes"
////                                                               options:NSKeyValueObservingOptionNew
////                                                               context:NULL];
//            }
//        }
//        
//    }
    
//    if ([object isKindOfClass:[Category class]] || [object isKindOfClass:[NPAllNotesCategoryProxy class]]) {
//        if ([keyPath isEqualToString:@"notes"]) {
//            // manually update content
//            [self setContent:[object notes]];
//        }
//    }

}

//** text bound via window controller will not trigger these events here

//- (void)objectDidBeginEditing:(id)editor
//{
//    
//    [super objectDidBeginEditing:editor];
//    NSLog(@"Notes editing with editor %@", editor);
//    
//    if (self.selectedObjects.count == 1) {
//        // make sure the edited note remains in list
//        [self.notesToIncludeInFilter addObject:self.selectedObjects[0]];
//    }
//    
//    NSView *view = [editor object];
//    NSWindow *window = view.window;
//    NSWindowController *windowController = window.windowController;
//    NSDocument *document = windowController.document;
//    [document objectDidBeginEditing:editor];
//
//}
//
//- (void)objectDidEndEditing:(id)editor
//{
//    
//    [super objectDidEndEditing:editor];
//    NSLog(@"Notes end editing with editor %@", editor);
//    
////    if (self.selectedObjects.count == 1) {
////        [self.notesToIncludeInFilter removeLastObject];
////    }
//
//    NSView *view = [editor object];
//    NSWindow *window = view.window;
//    NSWindowController *windowController = window.windowController;
//    NSDocument *document = windowController.document;
//    [document objectDidEndEditing:editor];
//    
//}

- (BOOL)canRemove
{
    
    BOOL yesWeCan = [super canRemove];
    
    if (yesWeCan) {
        yesWeCan = [self.categoriesController categorySelected];
    }
    
    return yesWeCan;
    
}

- (IBAction)remove:(id)sender
{
    
    // remove selected notes from selected category
    
    // Undo
    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // just tell super
    [super remove:sender];

    
}

#pragma mark - NSEditor protocol

//- (void)discardEditing
//{
//    
//    return;
//    
//    [super discardEditing];
//    
//}

//- (BOOL)setSelectionIndexes:(NSIndexSet *)indexes
//{
//    
//    return [super setSelectionIndexes:indexes];
//    
//}

#pragma mark - Interface handling

- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width
{
    
    if (width < 125.0) {
        dateFormatter.dateStyle = NSDateFormatterShortStyle;
    } else if (width < 140.0) {
        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
    } else if (width < 195.0) {
        dateFormatter.dateStyle = NSDateFormatterLongStyle;
    } else {
        dateFormatter.dateStyle = NSDateFormatterFullStyle;
    }
    
}

#pragma mark utility column methods
// private

- (void)checkLastColumn
{
    
	// make sure the last column is correctly sized
	
	BOOL useScroller = NO;
	
	if ([self noteCreatedColumnVisible] || [self noteModifiedColumnVisible]) {
		// if we have more than 1 column use horizontal scroller
		useScroller = YES;
	}
	
    //	// 1st parent is a clip view, 2nd is the ScrollView
    //	NSView *aView = [myTable superview];
    //	while (aView && ![aView isKindOfClass:[NSScrollView class]]) {
    //		aView = [aView superview];
    //	}
    //
    //	if (!aView) {
    //		// something wrong, parent scrollview not found
    //		return;
    //	}
    //
    //	// ok, we got a Scrollview. Let's play with it
    //	NSScrollView *myTableScrollView = (NSScrollView *)aView;
    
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
	NSTableColumn *nameColumn = [self.tableView tableColumnWithIdentifier:noteNameColumnIdentifier];
	if (useScroller) {
		[self.tableView setColumnAutoresizingStyle:NSTableViewNoColumnAutoresizing];
		// retrieve last width of 1st column and use it
		[nameColumn setWidth:self.lastNameColumnWidth];
	} else {
		// remember last width of 1st column
		self.lastNameColumnWidth = [nameColumn width];
		// fit the column into the available size
		[nameColumn setWidth:[tableScrollView contentSize].width - 3.6];  // 3.6 is an arbitrary value that seems to fit well (maybe takes into account tableView's margins)
		[self.tableView setColumnAutoresizingStyle:NSTableViewLastColumnOnlyAutoresizingStyle];
	}
	
}

// public
- (void)toggleNoteCreatedColumn
{
    
	[super toggleVisibilityColumnWithIdentifier:noteCreatedColumnIdentifier];
	[self checkLastColumn];
    if ([self noteCreatedColumnVisible]) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (BOOL)noteCreatedColumnVisible
{
	
	return [super isVisibleColumnWithIdentifier:noteCreatedColumnIdentifier];
	
}

- (void)setNoteCreatedColumnVisible:(BOOL)value
{
    
	[super setVisibleColumn:value withIdentifier:noteCreatedColumnIdentifier];
	[self checkLastColumn];//	NSTableColumn *noteCreatedColumn = [myTable tableColumnWithIdentifier:@"noteCreated"];
    if (value) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (void)toggleNoteModifiedColumn
{
    
	[super toggleVisibilityColumnWithIdentifier:noteModifiedColumnIdentifier];
	[self checkLastColumn];
    if ([self noteModifiedColumnVisible]) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (BOOL)noteModifiedColumnVisible
{
	
	return [super isVisibleColumnWithIdentifier:noteModifiedColumnIdentifier];
	
}

- (void)setNoteModifiedColumnVisible:(BOOL)value
{
	
	[super setVisibleColumn:value withIdentifier:noteModifiedColumnIdentifier];
	[self checkLastColumn];
    if (value) {
        // reload data to trigger row creation where formatting is set
        [self.tableView reloadData];
    }
	
}

- (void)setSortColumn:(NSString *)columnIdentifier toKey:(NSString *)key
{
    
	NSTableColumn *column = [self.tableView tableColumnWithIdentifier:columnIdentifier];
	
	if (column) {
		
		NSSortDescriptor *descriptor = nil;
		NSMutableArray *sortArray = [[NSMutableArray alloc] initWithArray:[self sortDescriptors] copyItems:YES];
		for (descriptor in sortArray) {
			// iterate all descriptors
			if ([[descriptor key] isEqualToString:key]) {
				// remove the descriptor from the array if it uses the same key we need to set
				// we'll just move it to the top of the array
				[sortArray removeObject:descriptor];
				break;
			}
		}
		
		if (!descriptor) {
			// we don't have yet the descriptor we need, so try to get one from prototype
			descriptor = [column sortDescriptorPrototype];
			if (descriptor) {
				// use prototype settings to init our custom sort
				descriptor = [[NSSortDescriptor alloc] initWithKey:[descriptor key]
                                                         ascending:[descriptor ascending]
                                                          selector:[descriptor selector]];
			} else {
				// no prototype found, so use the key passed as argument to init our sorter
				descriptor = [[NSSortDescriptor alloc] initWithKey:key
                                                         ascending:NSOrderedAscending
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
    
//    // undo
//    NSUndoManager *undoManager = self.managedObjectContext.undoManager;
//    
////    if (![undoManager isRedoing]) {
//        [undoManager beginUndoGrouping];
//        [undoManager setActionIsDiscardable:YES];
//        [undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
//        [undoManager registerUndoWithTarget:self
//                                   selector:@selector(newNoteWithName:)  //(undoNewNoteWithName:)
//                                     object:noteName];
////    }
//    
//    if ([undoManager isUndoing]) {
//        [self.notesToIncludeInFilter removeObject:self.emptyNote];
//        [undoManager endUndoGrouping];
//        
//        return self.emptyNote;
//    }

//    // get an array of selected categories
//    NSMutableArray *selectedCategories = [self.categoriesController.selectedObjects mutableCopy];
//    // make sure to remove virtual all notes category from the array passed to the Note creator
//    [selectedCategories removeObject:self.categoriesController.allNotesCategory];

    // first check
    if (self.emptyNote) {
        // make sure to fill it with blank info
        [NPNote blankNote:self.emptyNote
                 withName:nil
            forCategories:nil];
    } else {
        self.emptyNote = [NPNote newEmptyNoteInManagedObjectContext:self.managedObjectContext];
    }
    
//    // double check
//    if (!self.emptyNote) {
//        // set up a new empty note
//        self.emptyNote = [NPNote newEmptyNoteInManagedObjectContext:self.managedObjectContext];
//    }
    
    // make sure to link it to currently selected categories
    self.emptyNote.categories = [NSSet setWithArray:[self selectedCategories]];
    
    // add empty note to the include array
    [self.notesToIncludeInFilter addObject:self.emptyNote];
    
//    if (![undoManager isRedoing]) {
//        [undoManager endUndoGrouping];
//    }
    
    return self.emptyNote;

//    NSMutableArray *selectedCategories = [self.categoriesController.selectedObjects mutableCopy];
//    // make sure to remove virtual all notes category from the array passed to the Note creator
//    [selectedCategories removeObject:self.categoriesController.allNotesCategory];
//    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
//    // create the new note
//    Note *newNote = [Note newNoteInManagedObjectContext:self.managedObjectContext
//                                               withName:noteName
//                                          forCategories:[NSSet setWithArray:selectedCategories]];
    
//    if (self.filterPredicate) {
//        [self.notesToIncludeInFilter addObject:newNote];
//    }
//    
//    //    // add it to the controller, will be selected as set in IB
//    //    [self addObject:newNote];
//    
//    return newNote;
    
}

- (void)undoNewNoteWithName:(NSString *)noteName
{
    
    NSUndoManager *undoManager = self.managedObjectContext.undoManager;
    [undoManager setActionIsDiscardable:YES];
    [undoManager registerUndoWithTarget:self
                               selector:@selector(newNoteWithName:)
                                 object:noteName];

    [self.notesToIncludeInFilter removeObject:self.emptyNote];
    NSMutableArray *pageControllerObjects = [self.pageController.arrangedObjects mutableCopy];
    [pageControllerObjects removeObject:self.emptyNote];
    self.pageController.arrangedObjects = [NSArray arrayWithArray:pageControllerObjects];
    
}

- (NPNote *)noteWithNote:(NPNote *)note;
{
    
	// this method returns a dictionary with note item's custom name and data
	// called by the duplicate note method
	
	if (!note) {
		return nil;
	}
    
    NPNote *newNote = [NPNote newNoteInManagedObjectContext:self.managedObjectContext
                                                   withName:note.noteName
                                              forCategories:[NSSet setWithArray:self.categoriesController.selectedObjects]];
    
    // make sure to add it also to our virtual all notes category
    //    [self.categoriesController.allNotesCategory addNotesObject:newNote];
    
    newNote.noteTitle = note.noteTitle;
    newNote.noteStyles = note.noteStyles;
    newNote.noteText = note.noteText;
    
	return newNote;
	
}

// public
- (void)newNoteEditingName:(BOOL)editName;
{

    // context
    NSManagedObjectContext *context = self.managedObjectContext;
    // undo
    NSUndoManager *undoManager = context.undoManager;

//    NSInteger groupingLevel = [undoManager groupingLevel];
//    for (NSInteger i = 0; i < groupingLevel; i++) {
//        [undoManager endUndoGrouping];
//    }
//    while ([undoManager groupingLevel] > 0) {
//        [undoManager endUndoGrouping];
//    }
    
    //    if (![undoManager isRedoing]) {
//    [undoManager beginUndoGrouping];
    //    }
    
    [undoManager setActionIsDiscardable:YES];
    [[undoManager prepareWithInvocationTarget:self] newNoteEditingName:NO];
    [undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
    
//    [undoManager endUndoGrouping];
    
//    for (NSInteger i = 0; i < groupingLevel; i++) {
//        [undoManager beginUndoGrouping];
//    }
    
    // process changes here since we're about to disable the undo registration
    [context processPendingChanges];
    // disable core data undo registration here, we have already set this method to handle the undo calls
    [undoManager disableUndoRegistration];

    if ([undoManager isUndoing]) {
        
//        if (!self.emptyNote) {
//            self.emptyNote = self.lastAddedNote;
//        }
        
        // we're undoing adding a note, let's check if there's one around
        if (self.emptyNote) {
            
            // disable core data undo registration here, we have already set this method to handle the undo calls
//            [context processPendingChanges];
//            [undoManager disableUndoRegistration];

            // found one, remove it from the list of wanted objects
            [self.notesToIncludeInFilter removeObject:self.emptyNote];
//            if (self.categoriesController.searchScope == searchScopeAll) {
//                [self.tableView reloadData];
//            } else {
                // remove it from the controller
            [self removeObject:self.emptyNote];
//            }
            
//            NSMutableArray *pageControllerObjects = [self.pageController.arrangedObjects mutableCopy];
//            [pageControllerObjects removeObject:self.emptyNote];
//            self.pageController.arrangedObjects = [NSArray arrayWithArray:pageControllerObjects];
            
            //        [undoManager endUndoGrouping];
            
//            [context processPendingChanges];
//            [undoManager enableUndoRegistration];

        }
        
//        double delayInSeconds = 0.1;
//        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//            [undoManager removeAllActionsWithTarget:self];
//        });

//        return;
        
    } else {
        
        // create a note if needed, this method call will handle eventual existing empty notes
        NPNote *newNote = [self newNoteWithName:nil];
        
//        if (self.categoriesController.searchScope == searchScopeAll) {
//            [self.tableView reloadData];
//        } else {
        // add it to the controller, will be selected as set in IB
        [self addObject:newNote];
//        }
    
        
//        [context processPendingChanges];
//        [undoManager enableUndoRegistration];
        
        if (editName) {
            double delayInSeconds = .0;
            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
                [self.tableView editColumn:0
                                       row:self.selectionIndex
                                 withEvent:nil
                                    select:YES];
            });
        }

    }

//    [undoManager endUndoGrouping];

//    [context processPendingChanges];
//    [undoManager disableUndoRegistration];
    
    // reenable undo registration  before leaving
    [context processPendingChanges];
    [undoManager enableUndoRegistration];

}

//- (void)addNotes:(NSArray *)notesToAdd withProgressPanel:(ProgressPanelController *)progressPanel
//{
//
//	// vars needed to handle the progress panel
//	NSUInteger notesCount = [notesToAdd count];
//	NSUInteger count = 1;
//
//	if (notesCount == 0) {
//		// no notes to add
//		return;
//	}
//
//	if (progressPanel) {
//		// we have a progress panel to handle
//		//[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
//		[progressPanel setMessage:NSLocalizedString(@"Importing note:", @"Importing note:")];
//	}
//
////#ifndef XSTORE
////
////	if ([self checkAddNoteRegistrationLimit:[notesToAdd count]]) {
////		// max notes limit for unregistered app
////		return;
////
////	}
////
////#endif
//
//	// check if there's an empty note around
////	[self clearEmptyNewNote];
//
//	NSArray *linkedCategories = self.categoriesController.selectedObjects;
////	if ([tableCategoriesController categorySelected]) {
////		linkedCategories = [NSArray arrayWithObject:[NSNumber numberWithInteger:[tableCategoriesController selectedCategoryID]]];
////	}
//
//	// init an array ready to hold the added note items
////	NSMutableArray *addedNotes = [[[NSMutableArray alloc] initWithCapacity:[notesToAdd count]] autorelease];
//
//	for (Note *note in notesToAdd) {
//
//		// create the note item from the dictionary
//		NSMutableDictionary *noteItem = [self addNoteWithDictionaryData:noteDictionary linkToCategories:linkedCategories];
//		if (noteItem) {
//			// add it to the array
//			[addedNotes addObject:noteItem];
//		}
//
//		if (progressPanel) {
//			// handle the progress panel
//			double delta = (count++ * 100)/notesCount;
//			if (delta > [progressPanel progressBarValue]) {
//				[progressPanel setProgressBarValue:delta];
//			}
//			[progressPanel setDetails:[noteItem objectForKey:@"noteName"]];
//			if ([progressPanel stopped]) {
//				// user stopped the import
//				//					NSLog(@"Stop executed");
//				break;
//			}
//		}
//	}
//
//	if (progressPanel) {
//		// show the barber pole while finalizing the import
//		[progressPanel setProgressBarValue:-1];
//	}
//
//	// time to save on disk
//	[mDB flush];
//
//	// handle the undo
//	ignoreAction = YES;
//	NSUndoManager *undoManager = [self undoManager];
//	[[undoManager prepareWithInvocationTarget:self] deleteNotes:addedNotes];
//	//	NSLog(@"Adding undo for Import");
//	if (![undoManager isUndoing]) {
//		// using this function only to import to date so use the import tag for undo menu
//		NSString *actionName;
//		if ([addedNotes count] == 1) {
//			actionName = NSLocalizedString(@"Add Note", @"Add Note Undo");
//		} else {
//			actionName = NSLocalizedString(@"Add Notes", @"Add Notes Undo");
//		}
//		[undoManager setActionName:actionName];
//	}
//
//	// make sure the adding will be noticed by the binding system
//	NSRange range = NSMakeRange([notesArray count],[addedNotes count]);
//	NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
//	[self willChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
//	[notesArray addObjectsFromArray:addedNotes];
//	[self didChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
//
//	if (progressPanel) {
//		// close the progress panel
//		[progressPanel endProgress];
//		[tableNotesController performSelectorOnMainThread:@selector(rearrangeObjects)
//                                               withObject:nil
//                                            waitUntilDone:NO];
//	} else {
//		[tableNotesController rearrangeObjects];
//	}
//
//	// force change
//	NSInteger selectedRow = [tableNotesController selectedRow];
//	if (selectedRow < 0) {
//		if ([[tableNotesController arrangedObjects] count] > 0) {
//			// make sure to select something
//			[tableNotesController selectRow:0];
//		}
//	} else {
//		[self noteSelected:selectedRow];
//	}
//	
//}

//- (void)removeNotesFromAllNotesCategory:(NSArray *)notes
//{
//    
//    [self.managedObjectContext.undoManager registerUndoWithTarget:self
//                                                         selector:@selector(addNotesToAllNotesCategory:)
//                                                           object:notes];
//    [self.categoriesController.allNotesCategory removeNotes:[NSSet setWithArray:notes]];
//    
//}
//
//- (void)addNotesToAllNotesCategory:(NSArray *)notes
//{
//    
//    [self.managedObjectContext.undoManager registerUndoWithTarget:self
//                                                         selector:@selector(removeNotesFromAllNotesCategory:)
//                                                           object:notes];
//    [self.categoriesController.allNotesCategory addNotes:[NSSet setWithArray:notes]];
//    
//}

- (void)deleteArrangedObjects
{
    
    NSArray *foundObjects = [NSArray arrayWithArray:self.arrangedObjects];
    [self attemptNotesDeletion:foundObjects askForCategoryRemoval:NO];
    
}

- (void)attemptNotesDeletion:(NSArray *)notes askForCategoryRemoval:(BOOL)askForCategoryRemoval
{

    if (![self canDelete]) {
        
        NSBeep();
        if ([self.categoriesController.selection valueForKeyPath:@"categoryName"] == NSMultipleValuesMarker) {
            [NSAlert showSheetModalForWindow:self.tableView.window
                                     message:NSLocalizedString(@"Can't remove notes when more than one category is selected", @"Can't remove notes when more than one category is selected")
                             informativeText:NSLocalizedString(@"Select only one category and try again", @"Select only one category and try again")
                                  alertStyle:NSInformationalAlertStyle
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"Ok", @"Ok")]
                      suppressionButtonTitle:nil
                                   onDismiss:nil
             //                                   onDismiss:^(NSInteger buttonIndex) {
             //                                       NSLog(@"button pressed %li", (long)buttonIndex);
             //                                   }
                                    onCancel:nil];
        }
        return;
        
    }
    
    // warning delete all only if selection count is different from all objects count
    NSUInteger notesToDeleteCount = notes.count;
    NSUInteger allObjectsCount = [self.arrangedObjects count];
    NSUInteger selectedCount = [self.selectedObjects count];
    BOOL deleteAll = ((notesToDeleteCount == allObjectsCount) && (allObjectsCount != selectedCount));

    if ([self.categoriesController categorySelected] && askForCategoryRemoval) {
        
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
            message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the note “%@” or remove it from the selected category?", @"Remove Note from Category Message"), note.noteTitle];
        } else {
            message = NSLocalizedString(@"Do you want to delete the selected notes or remove them from the selected category?", @"Remove Selected from Category Message");
        }
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:message
                         informativeText:selectedCategories
                              alertStyle:NSWarningAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Remove from Category", @"Remove Notes from Category"), NSLocalizedString(@"Delete", @"Delete Notes")]
                  suppressionButtonTitle:nil
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
//                                   NSLog(@"button pressed %li", (long)buttonIndex);
                                   
                                   if (buttonIndex == 0) {
                                       
                                       // remove selected notes from selected categories
                                       
                                       [self removeNotes:notes];
                                       
//                                       // Undo
//                                       NSString *actionName;
//                                       if (self.selectedObjects.count == 1) {
//                                           actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
//                                       } else {
//                                           actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
//                                       }
//                                       [self.managedObjectContext.undoManager setActionName:actionName];
//                                       
//                                       // just tell super
//                                       [super removeObjects:notes];
                                       
                                       
                                   } else {
                                       
                                       // delete notes from the store
                                       [self deleteNotes:notes];
                                       
                                   }
                                   
                               }
                                onCancel:^{
//                                    NSLog(@"cancelled");
                                    // do nothing
                                    
                                }];
        
    } else { //if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
 
        // check for option key pressed
        NSUInteger flags = [[NSApp currentEvent] modifierFlags] & NSDeviceIndependentModifierFlagsMask;
        BOOL optionPressed = (flags == NSAlternateKeyMask);
        
       // warning delete all only if selection count is different from all objects count
//        NSUInteger notesToDeleteCount = notes.count;
//        NSUInteger allObjectsCount = [self.arrangedObjects count];
//        NSUInteger selectedCount = [self.selectedObjects count];
//        BOOL deleteAll = ((notesToDeleteCount == allObjectsCount) && (allObjectsCount != selectedCount));

        if (deleteAll || !optionPressed) {
            
            NSString *message;
            if (deleteAll) {
                message = NSLocalizedString(@"Do you want to delete ALL the found notes?", @"Delete Found Notes Message");
            } else if (notes.count == 1) {
                NPNote *note = notes[0];
                message = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete the note “%@”?", @"Delete Note Message"), note.noteTitle];
            } else {
                message = NSLocalizedString(@"Do you want to delete the selected notes?", @"Delete Selected Notes Message");
            }
            
            // no category is selected and no option key pressed, so user have to decide if really wants to delete them from the database
            [NSAlert showSheetModalForWindow:self.tableView.window
                                     message:message
                             informativeText:nil
                                  alertStyle:NSWarningAlertStyle
                           cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                           otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Notes")]
                      suppressionButtonTitle:nil
                                   onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
//                                       NSLog(@"button pressed %li", (long)buttonIndex);
                                       
                                       // delete notes from the store
                                       [self deleteNotes:notes];
                                       
                                   }
                                    onCancel:^{
//                                        NSLog(@"cancelled");
                                        // do nothing
                                        
                                    }];

        } else {
            
            // no category is selected and option key pressed, so delete notes without asking
            [self deleteNotes:notes];
            
        }
        
    }
    
}

- (void)deleteNotes:(NSArray *)notes
{
    
//    [self.managedObjectContext.undoManager beginUndoGrouping];

    NSString *actionName;
    if (notes.count == 1) {
        actionName = NSLocalizedString(@"Delete Note", @"Delete Note Undo");
    } else {
        actionName = NSLocalizedString(@"Delete Notes", @"Delete Notes Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // kill relationships
//    [self removeNotesFromAllNotesCategory:notes];

//    if ([self.categoriesController categorySelected]) {
    [self removeObjects:notes];
//    }
//    else {
//        [self.categoriesController.allNotesCategory removeNotes:[NSSet setWithArray:notes]];
//    }
    
    if ([self.delegate respondsToSelector:@selector(deleteNotes:)]) {
        
        // leave it to the delegate
        [self.delegate deleteNotes:notes];
    } else {
        // talk to the MOC ourselves
        NSManagedObjectContext *context = self.managedObjectContext;
        for (NSManagedObject *object in notes) {
            [context deleteObject:object];
        }
    }

    // give time to interface update
//    double delayInSeconds = 0.2;
//    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//        if ([self.delegate respondsToSelector:@selector(deleteNotes:)]) {
//            
//            // leave it to the delegate
//            [self.delegate deleteNotes:notes];
//        } else {
//            // talk to the MOC ourselves
//            [self.managedObjectContext performBlockAndWait:^{
//                for (NSManagedObject *object in notes) {
//                    [self.managedObjectContext deleteObject:object];
//                }
//            }];
//        }
//        
//    });
    
//    NSError *error;
//    if (![self.managedObjectContext save:&error]) {
//        NSLog(@"Error saving data: %@", error.localizedDescription);
//    }

//    if ([self.categoriesController.selectionIndexes containsIndex:0]) {
//        [self.categoriesController updateAllNotesCategory];
//    }


//    [self.managedObjectContext.undoManager endUndoGrouping];

}

- (void)removeNotes:(NSArray *)notes
{

    // remove notes from selected categories
    
    // Undo
    NSString *actionName;
    if (notes.count == 1) {
        actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // just tell super
    [self removeObjects:notes];

}

- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories
{

    [self.managedObjectContext.undoManager beginUndoGrouping];

    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];

    for (NPCategory *category in categories) {
        [category removeNotes:[NSSet setWithArray:notes]];
    }

    [self.managedObjectContext.undoManager endUndoGrouping];

}

#pragma mark - Categories handling

- (NSArray *)selectedCategories
{
    
    // get an array of plain selected categories
    return [NSArray arrayWithArray:[self.categoriesController selectedPlainCategories]];

}

#pragma mark - Filter handling

- (BOOL)filterNotes:(NSString *)findString
         searchMode:(searchMode)searchMode
      keepSelection:(BOOL)keepSelection
              error:(NSError * __autoreleasing *)error;
{
    
    // clear the new notes array
    [self.notesToIncludeInFilter removeAllObjects];
    
    // reset the filter
    NSPredicate *filterPredicate = [NSPredicate predicateWithFormat:@"trashFlag = NO OR (self IN %@)", self.notesToIncludeInFilter];
    
    if (findString.length > 0) {
        if (searchMode == searchModeEasy) {
        
            filterPredicate = [NSPredicate predicateWithFormat:@"(trashFlag = NO  AND noteText CONTAINS[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];

        } else {
            
//            NSError *regexError = nil;
            if (![NPGlobalConstants regexValid:findString error:error]) {
//                NSLog(@"Regex Error: %@", *error.localizedDescription);
                NSBeep();
                return NO;
            }
            
            filterPredicate = [NSPredicate predicateWithFormat:@"(trashFlag = NO  AND noteText MATCHES[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];
            
        }
    }
    
    // needed to remember current selection (one would think NSArrayController takes care of this, but seems it does not when filtering, only when changing contents - which really seems odd)
    NSArray *selectedNotes = self.selectedObjects;
    
    // set the new filter
    self.filterPredicate = filterPredicate;
    
    if ([self.arrangedObjects count] > 0) {
        // something found
        
        if (keepSelection) {
            // try to keep selection
            self.selectedObjects = selectedNotes;
            
//            double delayInSeconds = 0.1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                [self findStringInNotes];
//            });
            
            //            [self performSelector:@selector(findStringInNotes) withObject:nil afterDelay:0.1];
        }
        
        if (self.selectionIndex == NSNotFound) {
            // try to avoid empty selection
            self.selectionIndex = 0;
        }
        
    }
    
    return YES;
    
}

//- (void)refresh
//{
//
//    NSLog(@"Linked notes: %@", [self.categoriesController.selection valueForKey:@"notes"]);
////    NSPredicate *predicate = self.filterPredicate;
////    self.filterPredicate = nil;
////    self.filterPredicate = predicate;
//    
//}

#pragma mark - import handling

- (void)importNotes:(NSArray *)notes
{
    
    // create an array of notes holding the note's name and data
    NSMutableArray *notesArray = [NSMutableArray arrayWithCapacity:[notes count]];
    for (NPNote *note in notes) {
        
        // make a copy of the item
        NPNote *noteToAdd = [self noteWithNote:note];
        if (noteToAdd) {
            // add it to the array
            [notesArray addObject:noteToAdd];
        }
        
    }
    
    // add notes to the controller
    [self addObjects:notesArray];

}

- (void)importNotesAtURLs:(NSArray *)URLs
{
	
    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotesAtURLs:intoCategories:completionHandler:)]) {
        [self.delegate tableArrayController:self
                        importNotesAtURLs:URLs
                             intoCategories:[self selectedCategories]
                          completionHandler:NULL];
//         ^(NSArray *importedNotes) {
//                              if (importedNotes && importedNotes.count > 0) {
//                                  [self addObjects:importedNotes];
//                              }
//                          }];
    }
    
//	NSFileManager *fileManager = [[NSFileManager alloc] init];
//	// init the array to contain the flattened URLs
//	NSMutableArray *flattenedURLS = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
//	
//	for (NSURL __strong *noteURL in URLs) {
//		
//		// start assuming it's not a folder
//		BOOL isDirectory = NO;
//		
//		NSString *notePath = [noteURL path];
//		
//		if ([fileManager fileExistsAtPath:notePath isDirectory:&isDirectory]) {
//			// make sure the file exists
//			// this file manager method will tell if it's a folder even if it's actually an alias pointing to ao folder
//			NSError *error = nil;
//			
//			// get the file's attributes
//			NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:notePath error:&error];
//			if (error) {
//				// an error occurred, so skip this item
//				continue;
//			}
//			
//			if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
//				// got some alias so let's get the original item
//				notePath = [fileManager destinationOfSymbolicLinkAtPath:notePath error:&error];
//				if (error) {
//					// an error occurred, so skip this item
//					continue;
//				}
//				// set the URL to original item
//				noteURL = [NSURL URLWithString:[notePath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
//			}
//			
//			if (isDirectory && ![[NSWorkspace sharedWorkspace] isFilePackageAtPath:notePath]) {
//				// scan a directory but not a file package
//				NSArray *directoryContents = [fileManager contentsOfDirectoryAtPath:notePath error:&error];
//				if (error) {
//					// an error occurred, so skip this item
//					continue;
//				}
//				for (NSString __strong *containedNote in directoryContents) {
//					error = nil;
//					isDirectory = NO;
//					containedNote = [notePath stringByAppendingPathComponent:containedNote];
//					if ([fileManager fileExistsAtPath:containedNote isDirectory:&isDirectory]) {
//						if ([NPGlobalConstants fileIsInvisibleAtPath:containedNote]) {
//							continue;
//						}
//						if (!isDirectory
//							|| [[NSWorkspace sharedWorkspace] isFilePackageAtPath:containedNote]) {  // don't go too deep into folders but try to work with packages
//							fileAttributes = [fileManager attributesOfItemAtPath:containedNote error:&error];
//							if (error) {
//								// an error occurred, so skip this item
//								continue;
//							}
//							if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
//								containedNote = [fileManager destinationOfSymbolicLinkAtPath:containedNote error:&error];
//								if (error) {
//									// an error occurred, so skip this item
//									continue;
//								}
//							}
//							
//							// at last add the file to the array to process
//							[flattenedURLS addObject:[NSURL fileURLWithPath:containedNote]];
//                            
//						}
//					}
//				}
//				
//			} else {
//				
//				// at last add the file to the array to process
//				[flattenedURLS addObject:noteURL];
//				
//			}
//			
//		}
//		
//	}
//	
//	// call the designated method
//	[self importNotesAtFlattenedURLs:flattenedURLS];
	
}

//- (void)importNotesWithDictionary:(NSDictionary *)importDictionary
//{
//	
//	// called by progress panel with a dictionary contaning an array of URLs
//	
//	NPProgressPanelController *progressPanel = [importDictionary objectForKey:@"progressPanel"];
//	NSArray *URLs = [importDictionary objectForKey:@"URLs"];
//	
//	// call the importer method with the URLs array
//	[self importNotesAtURLS:URLs
//		  withProgressPanel:progressPanel];
//	
//}
//
//- (void)importNotesAtFlattenedURLs:(NSArray *)URLs
//{
//	
//	// URLs passed by importNotesAtURLs are already flattened, i.e. referring to single files or packages
//	
//	if ([URLs count] > 15) {
//		// if URLs to process are more than 15 , use a progress panel thread
//		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
//		
//		[progressPanel runWithWindow:self.tableView.window
//							  target:self
//							selector:@selector(importNotesWithDictionary:)
//					  userDictionary:[NSDictionary dictionaryWithObject:URLs forKey:@"URLs"]];
//		
//	} else {
//		// process them straight away in main thread
//		[self importNotesAtURLS:URLs
//			  withProgressPanel:nil];
//	}
//    
//}
//
//- (void)importNotesAtURLS:(NSArray *)URLs withProgressPanel:(NPProgressPanelController *)progressPanel
//{
//	
//	if (progressPanel) {
//		// we have a progress panel to handle
//		[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
//		// show the barber pole while reading the files
//		[progressPanel setProgressBarValue:-1];
//		[progressPanel setMessage:NSLocalizedString(@"Importing file:", @"Importing file:")];
//	}
//
//	// vars needed to handle the progress panel
//    NSInteger URLsCount = [URLs count];
//    NSInteger count = 1;
//    
//    if (URLsCount == 0) {
//        // no notes to add
//		return;
//    }
//    
//    NSString *actionName;
//    if (URLsCount == 1) {
//        actionName = NSLocalizedString(@"Add Note", @"Add Note Undo");
//    } else {
//        actionName = NSLocalizedString(@"Add Notes", @"Add Notes Undo");
//    }
//    [self.managedObjectContext.undoManager setActionName:actionName];
//
//    // reset last import flags
//    NSManagedObjectContext *managedObjectContext = self.managedObjectContext;
//    NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:[Note entityName]];
//    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"lastImportFlag = YES"];
//    [fetchRequest setPredicate:predicate];
//    
//    NSError *error;
//    NSArray *lastImportedNotes = [managedObjectContext executeFetchRequest:fetchRequest
//                                                                     error:&error];
//    
//    
//    if (lastImportedNotes) {
//        [lastImportedNotes setValue:@(NO) forKey:@"lastImportFlag"];
////       for (Note *note in lastImportedNotes) {
////            note.lastImportFlag = @(NO);
////        }
//    } else {
//        NSLog(@"Error fetching last imported notes: %@", error.localizedDescription);
//    }
//	
//    NSMutableArray *importNotesArray = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
//	
//	for (NSURL *noteURL in URLs) {
//		
//		if (progressPanel) {
//			// handle the progress panel
//			double delta = (count++ * 100)/URLsCount;
//			if (delta > [progressPanel progressBarValue]) {
//				[progressPanel setProgressBarValue:delta];
//			}
//
//			[progressPanel setDetails:[[noteURL path] lastPathComponent]];
//			if ([progressPanel stopped]) {
//				// user stopped the import
//				//					NSLog(@"Stop executed");
//				break;
//			}
//		}
//		
//		// get the note info into a dictionary
//		Note *newNote = [self noteFromFileURL:noteURL];
//		if (newNote) {
//			// valid note dictionary, add it to the array to process,
//			[importNotesArray addObject:newNote];
//		}
//        
//	}
//	
//	if ([importNotesArray count] > 0) {
//        
//		// add the notes to our array (not sure if actually needed)
//		[self addObjects:importNotesArray];
//        
//	}
//    
//	if (progressPanel) {
//		// close the progress panel
//		[progressPanel endProgress];
//	}
//	
//}
//
//- (Note *)noteFromFileURL:(NSURL *)noteURL
//{
//	
//	if (!noteURL) {
//		// no URL, no party
//		return nil;
//	}
//	
//	// get the URL into an attributed string
//	NSAttributedString *importedString = [[NSAttributedString alloc] initWithURL:noteURL documentAttributes:NULL];
//	
//	if (!importedString) {
//		// no valid string, bail out
//		return nil;
//	}
//	
//	// get the name for the note from the file name
//	NSString *fileName = [[[noteURL path] lastPathComponent] stringByDeletingPathExtension];
////	NSRange allRange = NSMakeRange(0, [importedString length]);
//	
////	// get the style data to be stored into the DB
////	NSData *styleData = ([importedString containsAttachments] ?
////						 [importedString RTFDFromRange:allRange documentAttributes:NULL] :
////						 [importedString RTFFromRange:allRange documentAttributes:NULL]);
//	
//	// set up a note with the imported data
//    Note *newNote = [self newNoteWithName:fileName];
////    newNote.noteName = fileName;
//    [newNote updateAttributedString:importedString];
//    newNote.lastImportFlag = @(YES);
//    
////	NSDictionary *noteDictionary = [NSDictionary dictionaryWithObjectsAndKeys:
////									fileName, @"noteName",
////									[importedString string], @"note",
////									styleData, @"noteStyles",
////									[NSNumber numberWithBool:YES], @"lastImportFlag", nil];
//	
//	// pass it up
//	return newNote;
//	
//}
//

#pragma mark - export handling

//- (BOOL)exportString:(NSAttributedString *)stringToExport toURL:(NSURL *)noteURL asType:(NSString *)type
//{
//	
//	// set up a dictionary for document attributes
//	NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
//	// set up the document type key
//    attributes[NSDocumentTypeDocumentAttribute] = type;
//	
//	if ([type isEqualToString:NSPlainTextDocumentType]) {
//		// for plain text add the encoding key
//        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
//	}
//    
//	if ([stringToExport containsAttachments] &&
//		([type isEqualToString:NSHTMLTextDocumentType] ||
//		 [type isEqualToString:NSMacSimpleTextDocumentType])) {
//			// strip the attachments from the string or the html exporter will add the attachment files into the file wrapper folder
//			NSData *RTFData = [stringToExport RTFFromRange:NSMakeRange(0, [stringToExport length])
//										documentAttributes:attributes];
//			stringToExport = [[NSAttributedString alloc] initWithRTF:RTFData documentAttributes:NULL];
//		}
//	
//	// set up the file wrapper
//	NSFileWrapper *noteFile = [stringToExport fileWrapperFromRange:NSMakeRange(0, [stringToExport length])
//												documentAttributes:attributes
//															 error:NULL];
//	
//	if ([type isEqualToString:NSHTMLTextDocumentType] && [noteFile isDirectory]) {
//		// html exporter will create a folder wrapper with all eventual attachments files in it
//		// this loop should not be necessary as we already have stripped all attachments
//		for (NSFileWrapper *theFile in [[noteFile fileWrappers] allValues]) {
//			if ([[[noteFile keyForFileWrapper:theFile] pathExtension] isEqualToString:@"html"]) {
//				// pick the html file
//				noteFile = theFile;
//				break;
//			}
//		}
//		
//		// this could be enough, but just for safety we use the above loop to retrieve the html
//		//noteFile = [[[noteFile fileWrappers] allValues] objectAtIndex:0];
//		
//	}
//    
//	NSNumber *extensionHidden = [[NSUserDefaults standardUserDefaults] objectForKey:@"NSNavLastUserSetHideExtensionButtonState"];
//	if (extensionHidden) {
//		// if we want to hide the extension we must set up a file attributes dictionary
//		NSMutableDictionary *fileAttributes = [NSMutableDictionary dictionaryWithDictionary:[noteFile fileAttributes]];
//		[fileAttributes setObject:extensionHidden forKey:NSFileExtensionHidden];
//		[noteFile setFileAttributes:fileAttributes];
//	}
//    
//	return [noteFile writeToURL:noteURL
//						options:NSFileWrapperWritingAtomic
//			originalContentsURL:nil
//						  error:NULL];
//	
//}
//
//- (NSString *)exportNote:(Note *)note toURL:(NSURL *)noteURL asType:(NSString *)typeUTI
//{
//	
//	// set up needed vars
//	NSString *type = nil, *ext = nil, *noteName = nil;
//	NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
//	
//	if (typeUTI  && ![typeUTI isEqualToString:@"Auto"]) {
//		
//		// find the proper type and extension to pass for export
//		if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTFD]) {
//			type = NSRTFDTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTF]) {
//			type = NSRTFTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeHTML]) {
//			type = NSHTMLTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeWebArchive]) {
//			type = NSWebArchiveTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:kSimpleTextType]) {
//			type = NSMacSimpleTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:kWord97Type]) {
//			type = NSDocFormatTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:kWord2007Type]) {
//			type = NSOfficeOpenXMLTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:kWord2003XMLType]) {
//			type = NSWordMLTextDocumentType;
//		} else if ([workSpace type:typeUTI conformsToType:kOpenDocumentTextType]) {
//			type = NSOpenDocumentTextDocumentType;
//		} else {
//			type = NSPlainTextDocumentType;
//		}
//		
//		ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:typeUTI];
//		
//	}
//    
//	// set up var for data
//	NSAttributedString *attributedString = nil;
//	
//	if (type && [type isEqualToString:NSPlainTextDocumentType]) {
//		// get the plain text data into an attributed string
//        NSString *noteText = note.noteText;
//        if (!noteText) {
//            noteText = @"";
//        }
//		NSData *data = [noteText dataUsingEncoding:self.encodingForExport allowLossyConversion:YES];
//        
//		if (!data) {
//			return nil;
//		}
//        
//		NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
//        attributes[NSDocumentTypeDocumentAttribute] = type;
//        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
//		
//		attributedString = [[NSAttributedString alloc] initWithData:data
//                                                             options:attributes
//                                                  documentAttributes:NULL
//                                                               error:NULL];
//		
//	}
//    
//	if (!attributedString) {
//		// we got no attributed string yet
//		// try to get one
//
//		id textData = [note noteTextData];
//		
//		if ([textData isKindOfClass:[NSAttributedString class]]) {
//			// we got one!
//			attributedString = (NSAttributedString *)textData;
//			if (!type) {
//				// we don't have a type explicitly set, so use RTF or RFTD as appropriate
//				if ([attributedString containsAttachments]) {
//					type = NSRTFDTextDocumentType;
//					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTFD];
//				} else {
//					type = NSRTFTextDocumentType;
//					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTF];
//				}
//			}
//			
//		} else {
//			// we got only plain text, let's build it into an attributed string
//			attributedString = [[NSAttributedString alloc]
//								 initWithString:(NSString *)textData];
//			if (!type) {
//				// we don't have a type explicitly set, so use TXT
//				type = NSPlainTextDocumentType;
//				ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypePlainText];
//			}
//			
//		}
//		
//	}
//	
//	if (attributedString) {
//		// OK we got something to export
//		
//		NSURL *exportedNoteURL = nil;
//		NSFileManager *fileManager = [[NSFileManager alloc] init];
//		BOOL isDirectory = NO;
//		
//		if ([fileManager fileExistsAtPath:[noteURL path] isDirectory:&isDirectory] && isDirectory) {
//			
//			// get a name for the file
//			noteName = note.noteTitle;
//			
//			// try to avoid overwrite existing files
//			if ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [noteName stringByAppendingPathExtension:ext] : noteName)]]) {
//				NSString *tempName;
//				NSInteger i = 0;
//				do {
//					i++;
//					tempName = [NSString stringWithFormat:@"%@ %ld", noteName, (long)i];
//				} while ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [tempName stringByAppendingPathExtension:ext] : tempName)]]);
//				noteName = tempName;
//			}
//            
//			if (ext) {
//				// add the extension if we got one
//				noteName = [noteName stringByAppendingPathExtension:ext];
//			}
//			
//			// build an URL for the file
//			// replace question mark, why cannnot be done by stringByAddingPercentEscapesUsingEncoding function?
//            CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
//                                                                             (CFStringRef)noteName,
//                                                                             NULL,
//                                                                             CFSTR("?"),
//                                                                             kCFStringEncodingUTF8);
//            
//			exportedNoteURL = [NSURL URLWithString:(__bridge NSString *)escapedURL
//                                     relativeToURL:noteURL];
//            
//            // release the escapedURL
//            CFRelease(escapedURL);
//            
//		} else {
//			
//			// we already have a valid URL for the file
//			noteName = [[noteURL path] lastPathComponent];
//			exportedNoteURL = noteURL;
//			
//		}
//		
//		if (![self exportString:attributedString
//						toURL:exportedNoteURL
//					   asType:type]) {
//			// some better error handling due here
//			NSLog(@"Failed to export note:'%@' to URL: %@", noteName, noteURL);
//		}
//		
//	}
//	
//	return noteName;
//	
//}

- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
	
    if ([self.delegate respondsToSelector:@selector(tableArrayController:exportNotes:toURL:exportedFilesNames:)]) {
        [self.delegate tableArrayController:self
                                exportNotes:notesToExport
                                      toURL:noteURL
                         exportedFilesNames:exportedFilesNames];
    }

//	[self.managedObjectContext save:nil];
//    
//	if ([notesToExport count] > 15) {
//		// use a progress panel thread if exporting more than 15 notes
//		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
//		
//		NSDictionary *userDictionary;
//		if (exportedFilesNames) {
//			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, exportedFilesNames, nil]
//														 forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", @"exportedFilesNames", nil]];
//		} else {
//			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, nil]
//                                                         forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", nil]];
//		}
//		
//		[progressPanel runWithWindow:self.tableView.window
//							  target:self
//							selector:@selector(exportNotesWithDictionary:)
//					  userDictionary:userDictionary];
//		
//	} else {
//		// call the designated method right away on the main thread
//		[self exportNotes:notesToExport
//					toURL:noteURL
//	   exportedFilesNames:exportedFilesNames
//		withProgressPanel:nil];
//	}
	
}

//- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary
//{
//	
//	// this method is called by the Progress Panel controller thread with a dictionary containing necessary info
//	
//	NPProgressPanelController *progressPanel = exportDictionary[@"progressPanel"];  // [exportDictionary objectForKey:@"progressPanel"];
//	NSArray *notesToExport = exportDictionary[@"notesToExport"];  // [exportDictionary objectForKey:@"notesToExport"];
//	NSURL *noteURL = exportDictionary[@"noteURL"];  // [exportDictionary objectForKey:@"noteURL"];
//	NSMutableArray *exportedFilesNames = exportDictionary[@"exportedFilesNames"];  // [exportDictionary objectForKey:@"exportedFilesNames"];
//	
//	// call the designated method
//	[self exportNotes:notesToExport
//				toURL:noteURL
//   exportedFilesNames:exportedFilesNames
//	withProgressPanel:progressPanel];
//	
//}
//
//- (void)exportNotes:(NSArray *)notesToExport
//			  toURL:(NSURL *)noteURL
// exportedFilesNames:(NSMutableArray *)exportedFilesNames
//  withProgressPanel:(NPProgressPanelController *)progressPanel
//{
//    
//	if (progressPanel) {
//		// we have a progress panel to handle
//		[progressPanel setWindowTitle:NSLocalizedString(@"Export", @"Export")];
//		[progressPanel setMessage:NSLocalizedString(@"Exporting to file:", @"Exporting to file:")];
//	}
//	
//	// vars needed to handle the progress panel
//	NSUInteger notesCount = [notesToExport count];
//	NSUInteger count = 1;
//	
//	for (Note *note in notesToExport) {
//		
//		// call the designated method that will return the name of exported file if successful
//		NSString *noteName = [self exportNote:note
//                                        toURL:noteURL
//                                       asType:self.formatForExport];
//		
//		if (noteName) {
//			// export succeeded
//			if (progressPanel) {
//				// handle the progress panel
//				double delta = (count++*100)/notesCount;
//				if (delta > [progressPanel progressBarValue]) {
//					// progress bar needs update
//					[progressPanel setProgressBarValue:delta];
//				}
//				[progressPanel setDetails:noteName];
//				if ([progressPanel stopped]) {
//					// user stopped the export
//					//					NSLog(@"Stop executed");
//					break;
//				}
//				
//			}
//			
//			if (exportedFilesNames) {
//				// we have an array to fill with file names
//				[exportedFilesNames addObject:noteName];
//			}
//			
//		}
//		
//	}
//	
//	if (progressPanel) {
//		// handle the progress panel
//		[progressPanel endProgress];
//	}
//	
//	// reset props that may have been changed in the save panel to default
//	self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
//	self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
//	
//}
#pragma mark - Actions

- (IBAction)deleteSelection:(id)sender
{
    
    // ask for category removal if not called from menu
    [self attemptNotesDeletion:self.selectedObjects askForCategoryRemoval:![sender isKindOfClass:[NSMenuItem class]]];

}

- (IBAction)deleteClicked:(id)sender
{
    
    NSInteger clickedRow = [self clickedRow];
    
    NSArray *notes = self.arrangedObjects;
    if ([NPGlobalConstants indexValid:clickedRow inArray:notes]) {
        [self attemptNotesDeletion:[notes objectsAtIndexes:[NSIndexSet indexSetWithIndex:clickedRow]]
             askForCategoryRemoval:NO];
    }

}

- (IBAction)UnlinkSelectedNotes:(id)sender
{
    
    [self remove:self];
    
}

- (IBAction)unlinkClickedNote:(id)sender
{
    
    NSInteger clickedRow = [self clickedRow];
    
    NSArray *notes = self.arrangedObjects;
    if ([NPGlobalConstants indexValid:clickedRow inArray:notes]) {
        [self removeObject:self.arrangedObjects[clickedRow]];
    }
    
}

- (IBAction)unlinkAllNotes:(id)sender
{
    
    [self removeNotes:self.arrangedObjects];
    
}

#pragma mark - Table View Datasource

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
            return NSDragOperationCopy;
            
        } else if (sourceController == self) {
            // source is our own table
            // accept row indexes only for duplication
            if ([info draggingSourceOperationMask] != NSDragOperationCopy) {
                return NSDragOperationNone;
            } else {
                // accept the drop on a whole table level
                [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                return [info draggingSourceOperationMask];
            }
        }
        
    } else {
        // must be files, accept the drop on a whole table level
        
        // check for files using Filenames pasteboard type, using URL pasteboard type will get only 1 item
        NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
        
        // get them into a set
        NSSet *filePathsSet = [NSSet setWithArray:filePaths];
        filePathsSet = [filePathsSet objectsPassingTest:^BOOL(id obj, BOOL *stop) {
            
            // check for aliases
            NSNumber __autoreleasing *value = nil;
            
            if ([[NSURL fileURLWithPath:obj] getResourceValue:&value
                                                       forKey:NSURLIsAliasFileKey
                                                        error:NULL]) {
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
            [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
            [info setNumberOfValidItemsForDrop:filePaths.count];
            return NSDragOperationCopy;
        }
        
    }

    return NSDragOperationNone;
    
//	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
//	if (data) {
//		
//		// accept row indexes only for duplication
//		if ([info draggingSourceOperationMask] != NSDragOperationCopy) {
//			return NSDragOperationNone;
//		} else {
//			// accept the drop on a whole table level
//			[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
//			return [info draggingSourceOperationMask];
//		}
//		
//	} else {
//		// must be files, accept the drop on a whole table level
//		[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
//		return NSDragOperationCopy;
//        
//	}

}

// Invoked by aTableView when the mouse button is released over a table view that previously decided to allow a drop.
- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
    
	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
	if (data) {
        
        // get dragged notes indexes
		NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        
        // get the dragging source
        id dragSource = [info draggingSource];
        if ([dragSource isKindOfClass:[NSTableView class]]) {
            // dragging source is one of our application tables, cast it properly and get its controller
            NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
            
            // get the dragged objects in an array
            NSArray *draggedObjects = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];

            if ([sourceController isKindOfClass:[NPCategoriesArrayController class]]) {
                
                for (NPCategory *category in draggedObjects) {
                    
                    [self importNotes:category.notes.allObjects];
                    
                }
                
            } else {
                
                [self importNotes:draggedObjects];
                
            }
            
//            // create an array of notes holding the note's name and data
//            NSMutableArray *notesArray = [NSMutableArray arrayWithCapacity:[draggedNotes count]];
//            for (NPNote *note in draggedNotes) {
//                
//                // make a copy of the item
//                NPNote *noteToAdd = [self noteWithNote:note];
//                if (noteToAdd) {
//                    // add it to the array
//                    [notesArray addObject:noteToAdd];
//                }
//                
//            }
//            
//            // add notes to the controller
//            [self addObjects:notesArray];
            
//            } else {
//
//                // duplicate our notes
//                [owner duplicateNotesAtIndexes:rowIndexes];
//                
//            }
            
            return YES;
            
        }
        
	}
    
	NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
		
		[self importNotesAtURLs:URLs];
		
		return YES;
		
	}
	
	return NO;
	
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
	
    // declare valid types for our drag
	[pboard declareTypes:@[kRowIndexesDataType, NSFilesPromisePboardType] owner:nil];
//	[pboard declareTypes:[NSArray arrayWithObjects:kRowIndexesDataType, NSFilesPromisePboardType, nil] owner:nil];
    
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
	[pboard setData:data forType:kRowIndexesDataType];
    
//    // drag notes objects !!NSMANAGEDOBJECT IS NOT NSCODING CONFORMANT !!
//    data = [NSKeyedArchiver archivedDataWithRootObject:[self.arrangedObjects objectsAtIndexes:rowIndexes]];
//    [pboard setData:data forType:kNotesDataType];
	
	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
					forType:NSFilesPromisePboardType];
	
	return YES;
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
{
	
	NSMutableArray *exportedFilesNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
	
	[self exportNotes:[[self arrangedObjects] objectsAtIndexes:indexSet]
                toURL:dropDestination
   exportedFilesNames:exportedFilesNames];
	
	return exportedFilesNames;
	
}

#pragma mark - Table View Delegate

- (void)tableViewColumnDidResize:(NSNotification *)aNotification
{
    
    NSTableView *theTable = aNotification.object;
    NSAssert([theTable isEqualTo:self.tableView], @"The ColumnDidResize notification comes not from our tableView");
    
    NSTableColumn *theColumn = aNotification.userInfo[@"NSTableColumn"];
    NSNumber *oldWidth = aNotification.userInfo[@"NSOldWidth"];
    NSNumber *newWidth = @(theColumn.width);
    
//    NSLog(@"Tableview %@ resized column %@. Old size was %@, new size is %@", theTable, theColumn, oldWidth, newWidth);
    
    if ([oldWidth isEqualToNumber:newWidth]) {
        return;
    }
    
    if ([theColumn.identifier isEqual: @"noteCreated"]) {
        [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
    }
    if ([theColumn.identifier isEqual: @"noteModified"]) {
        [self updateDateFormatter:self.modifiedDateFormatter forWidth:newWidth.doubleValue];
    }
    
    [self.tableView reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:[self.tableView rowsInRect:self.tableView.superview.bounds]]
                              columnIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange([theTable columnWithIdentifier:theColumn.identifier], 1)]];
    
    if ([self.delegate respondsToSelector:@selector(tableViewColumnDidResize:)]) {
        [self.delegate tableViewColumnDidResize:aNotification];
    }

    
}

- (void)tableViewColumnDidMove:(NSNotification *)notification
{
    
    if ([self.delegate respondsToSelector:@selector(tableViewColumnDidMove:)]) {
        [self.delegate tableViewColumnDidMove:notification];
    }
    
}

- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
{
    
    NSAssert([tableView isEqualTo:self.tableView], @"The didAddRowView call comes not from our tableView");

    NSInteger index = [tableView columnWithIdentifier:@"noteCreated"];
    NSTableCellView *createdCell = [rowView viewAtColumn:index];
    createdCell.textField.formatter = self.createdDateFormatter;
    index = [tableView columnWithIdentifier:@"noteModified"];
    createdCell = [rowView viewAtColumn:index];
    createdCell.textField.formatter = self.modifiedDateFormatter;
    
}

// NPTableview delegate methods
//- (void)deleteSelection
//{
//    
//    [self attemptNotesDeletion:self.selectedObjects askForCategoryRemoval:YES];
//    
////    return;
////    
////    if (![self canRemove]) {
////
////        NSBeep();
////        if ([self.categoriesController.selection valueForKeyPath:@"categoryName"] == NSMultipleValuesMarker) {
////            [NSAlert showSheetModalForWindow:self.tableView.window
////                                     message:NSLocalizedString(@"Can't remove notes when more than one category is selected", @"Can't remove notes when more than one category is selected")
////                             informativeText:NSLocalizedString(@"Select only one category and try again", @"Select only one category and try again")
////                                  alertStyle:NSInformationalAlertStyle
////                           cancelButtonTitle:nil
////                           otherButtonTitles:@[NSLocalizedString(@"Ok", @"Ok")]
////                      suppressionButtonTitle:nil
////                                   onDismiss:nil
//////                                   onDismiss:^(NSInteger buttonIndex) {
//////                                       NSLog(@"button pressed %li", (long)buttonIndex);
//////                                   }
////                                    onCancel:nil];
////        }
////        return;
////        
////    }
////    
////    if ([self.categoriesController categorySelected]) {
////
////		// if a category is selected user have to decide if remove notes from category or delete them from the database
////        NSString *selectedCategories = [NSString stringWithFormat:@"%@: %@",
////                                        (self.categoriesController.selectedObjects.count == 1 ? NSLocalizedString(@"Selected category is", @"Selected category is") :
////                                         NSLocalizedString(@"Selected categories are", @"Selected categories are")),
////                                        [self.categoriesController selectedCategoryNames]];
////        
////        [NSAlert showSheetModalForWindow:self.tableView.window
////                                 message:NSLocalizedString(@"Do you want to delete the selected notes or remove them from the selected categories?", @"Remove Selected from Category Message")
////                         informativeText:selectedCategories
////                              alertStyle:NSWarningAlertStyle
////                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
////                       otherButtonTitles:@[NSLocalizedString(@"Remove from Category", @"Remove Notes from Category"), NSLocalizedString(@"Delete", @"Delete Notes")]
////                  suppressionButtonTitle:nil
////                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
////                                   NSLog(@"button pressed %li", (long)buttonIndex);
////                                   
////                                   if (buttonIndex == 0) {
//// 
////                                       // remove selected notes from selected categories
////                                       
////                                       // Undo
////                                       NSString *actionName;
////                                       if (self.selectedObjects.count == 1) {
////                                           actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
////                                       } else {
////                                           actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
////                                       }
////                                       [self.managedObjectContext.undoManager setActionName:actionName];
////                                       
////                                       // just tell super
////                                       [super deleteSelection];
////                                       
////
////                                   } else {
////                                       
////                                       // delete notes from the store
////                                       [self deleteNotes:self.selectedObjects];
////
////                                  }
////                                   
////                               }
////                                onCancel:^{
////                                    NSLog(@"cancelled");
////                                    // do nothing
////                                    
////                                }];
////        
////    } else if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
////
////        // no category is selected and no option key pressed, so user have to decide if really wants to delete them from the database
////        [NSAlert showSheetModalForWindow:self.tableView.window
////                                 message:NSLocalizedString(@"Do you want to delete the selected notes?", @"Delete Selected Notes Message")
////                         informativeText:nil
////                              alertStyle:NSWarningAlertStyle
////                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
////                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Notes")]
////                  suppressionButtonTitle:nil
////                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
////                                   NSLog(@"button pressed %li", (long)buttonIndex);
////                                   
////                                   // delete notes from the store
////                                   [self deleteNotes:self.selectedObjects];
////                                   
////                               }
////                                onCancel:^{
////                                    NSLog(@"cancelled");
////                                    // do nothing
////                                    
////                                }];
////
////	} else {
////		
////		// no category is selected and option key pressed, so delete notes without asking
////        [self deleteNotes:self.selectedObjects];
////		
////	}
//    
//}

#pragma mark Menu Delegate
// we're the delegate of our contextual menu
- (void)menuNeedsUpdate:(NSMenu *)menu {
	
	NSInteger clickedRow = [self clickedRow];
	
	if (clickedRow == -1) {
		// disable most items
		NSArray *items = [menu itemArray];
		for (NSMenuItem *item in items) {
			if ([item tag] > 200) {
				[item setEnabled:NO];
			}
		}
		
		return;
		
	}
	
	NSIndexSet *selectedRows = [self selectionIndexes];
	NSMenuItem *item = nil;  //[menu itemWithTag:kNotesListContextMenuDeleteTag];
	
	if ([selectedRows containsIndex:clickedRow]) {
		item = [menu itemWithTag:kNotesListContextMenuDuplicateTag];
		[item setTitle:NSLocalizedString(@"Duplicate Selected Notes", @"Duplicate Selected Notes")];
		[item setAction:@selector(duplicateSelectedNotes:)];
		
		item = [menu itemWithTag:kNotesListContextMenuOpenSeparateWindowTag];
		[item setTitle:NSLocalizedString(@"Open Selected Notes in Separate Window", @"Open Selected Notes in Separate Window")];
		[item setAction:@selector(openSelectedNotesInSeparateWindow:)];
		
		item = [menu itemWithTag:kNotesListContextMenuDeleteTag];
		[item setTitle:NSLocalizedString(@"Delete Selected Notes…", @"Delete Selected Notes")];
		[item setAction:@selector(deleteSelectedNotes:)];
		
		item = [menu itemWithTag:kNotesListContextMenuRemoveTag];
		[item setTitle:NSLocalizedString(@"Remove Selected Notes From Category", @"Remove Selected Notes")];
		[item setAction:@selector(unlinkSelectedNotes:)];
		//		[item setEnabled:[self isCategorySelected]];
		
		item = [menu itemWithTag:kNotesListContextMenuExportTag];
		[item setTitle:NSLocalizedString(@"Export Selected Notes…", @"Export Selected Notes")];
		[item setAction:@selector(exportSelectedNotes:)];
		
	} else {
		item = [menu itemWithTag:kNotesListContextMenuDuplicateTag];
		[item setTitle:NSLocalizedString(@"Duplicate Note", @"Duplicate Note")];
		[item setAction:@selector(duplicateClickedNote:)];
		
		item = [menu itemWithTag:kNotesListContextMenuOpenSeparateWindowTag];
		[item setTitle:NSLocalizedString(@"Open Note in Separate Window", @"Open Note in Separate Window")];
		[item setAction:@selector(openClickedNoteInSeparateWindow:)];
		
		item = [menu itemWithTag:kNotesListContextMenuDeleteTag];
		[item setTitle:NSLocalizedString(@"Delete Note…", @"Delete Note")];
		[item setAction:@selector(deleteClickedNote:)];
		
		item = [menu itemWithTag:kNotesListContextMenuRemoveTag];
		[item setTitle:NSLocalizedString(@"Remove Note From Category", @"Remove Note")];
		[item setAction:@selector(unlinkClickedNote:)];
		//		[item setEnabled:[self isCategorySelected]];
		
		item = [menu itemWithTag:kNotesListContextMenuExportTag];
		[item setTitle:NSLocalizedString(@"Export Note…", @"Export Note")];
		[item setAction:@selector(exportClickedNote:)];
	}
	
}


@end
