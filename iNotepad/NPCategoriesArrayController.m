//
//  NPCategoriesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArrayController.h"
#import "NPCategoriesArraySortDescriptor.h"
//#import "NPCategoryProxy.h"
//#import "NPAllNotesCategoryProxy.h"
#import "NPCategoriesTableRowView.h"
#import "FetchedNotesCategory.h"

//#import "NPCategoryObserver.h"

@interface NPCategoriesArrayController ()

//pragma mark events handling
- (void)notesToCheckChanged;
//- (void)selectionChanged;
//- (void)notesChanged;
- (void)searchScopeChanged;
- (void)triggerSelectionObserving;

// categories handling
- (BOOL)isCategoryAtIndex:(NSInteger)index;
- (Category *)newCategory;

// data handling
- (void)addCategories:(NSArray *)categories;
- (void)removeCategories:(NSArray *)categories;
- (void)complainForAttemptingAllCategoriesDeletion:(NSArray *)categories;

// import handling
- (void)importNotesAtURLs:(NSArray *)URLs intoCategories:(NSArray *)categories;

// export handling
- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
           exportedFoldersNames:(NSMutableArray *)exportedFoldersNames;
- (NSString *)exportNotesInCategory:(Category *)category
                              toURL:(NSURL *)categoryURL;
- (void)exportNotes:(NSArray *)notesToExport
              toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// notes change observing
- (void)contextChanged:(NSNotification *)notification;
//@property NSArray *observedCategories;

@end

//static void* const KVO_CONTEXT_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_SELECTION_CHANGED";
//static void* const KVO_CONTEXT_NOTES_CHANGED = (void *)@"KVO_CONTEXT_NOTES_CHANGED";
static void* const KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED = (void *)@"KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED";
static void* const KVO_CONTEXT_SEARCH_SCOPE_CHANGED = (void *)@"KVO_CONTEXT_SEARCH_SCOPE_CHANGED";

@implementation NPCategoriesArrayController

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {
//        // observe selection
//        [self addObserver:self
//               forKeyPath:@"selection"
//                  options:0
//                  context:KVO_CONTEXT_SELECTION_CHANGED];

        // observe notes to check
        [self addObserver:self
               forKeyPath:@"notesToCheckIfContained"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED];
        
        // observe search scope changes
        [self addObserver:self
               forKeyPath:@"searchScope"
                  options:NSKeyValueObservingOptionNew
                  context:KVO_CONTEXT_SEARCH_SCOPE_CHANGED];
        
        // observe context
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(contextChanged:)
                                                     name:NSManagedObjectContextObjectsDidChangeNotification
                                                   object:self.managedObjectContext];

   }
    
    return self;
    
}

- (void)dealloc
{
    
//    [self.observedCategories removeObserver:self
//                       fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                 forKeyPath:@"notes"
//                                    context:KVO_CONTEXT_NOTES_CHANGED];
//    
//    [self removeObserver:self
//              forKeyPath:@"selection"];
    
    [self removeObserver:self
              forKeyPath:@"notesToCheckIfContained"];

    [self removeObserver:self
              forKeyPath:@"searchScope"];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    // remove reference to context, may be alrady dealloced when reaching here thus breaking observation removing mechanism!!!
//                                                    name:NSManagedObjectContextObjectsDidChangeNotification
//                                                  object:self.managedObjectContext];

}

- (void)awakeFromNib
{

    @synchronized(self) {
        
        if (!_awaken) {
            
            [super awakeFromNib];

            // init drag operation mask
            [self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
            // register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
           [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSFilenamesPboardType]];
            
        } else {
            
            [super awakeFromNib];

        }
        
    }

}

//- (void)addObserver:(NSObject *)anObserver forKeyPath:(NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void *)context
//{
//
//    [super addObserver:anObserver
//            forKeyPath:keyPath
//               options:options
//               context:context];
//    
//}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTES_TO_CHECK_IF_CONTAINED) {
        
        [self notesToCheckChanged];
        
    }
 
//    if (context == KVO_CONTEXT_SELECTION_CHANGED) {
//        
//        [self selectionChanged];
//        
//    }

//    if (context == KVO_CONTEXT_NOTES_CHANGED) {
//  
//        [self notesChanged];
//
//    }

    if (context == KVO_CONTEXT_SEARCH_SCOPE_CHANGED) {
        
        [self searchScopeChanged];
        
    }

}

- (void)contextChanged:(NSNotification *)notification
{
    
    NSLog(@"Categories Controller - Context changed: %@", notification);
    
    for (Category *category in self.selectedObjects) {
        [category contextChanged:notification];
    }
    
}

//- (void)updateAllNotesCategory{
// 
//    static NSManagedObjectModel *model;
//    static NSFetchRequest *fetchAllNotes;
//
//    if (!model) {
//        model = [NSManagedObjectModel mergedModelFromBundles:nil];
//    }
//    if (!fetchAllNotes) {
//        fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
//    }
//    
//    // clear relations
//    [self.allNotesCategory removeNotes:self.allNotesCategory.notes];
//    
//    NSError *error;
//    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
//    if (allNotesArray && allNotesArray.count > 0) {
//        [self.allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
//    } else {
//        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
//    }   
//    
//}

- (void)prepareContent
{
    
//    NSManagedObjectModel *model = [NSManagedObjectModel mergedModelFromBundles:nil];
//    NSFetchRequest *fetchAllCategories = [model fetchRequestTemplateForName:@"FetchAllCategories"];
//    NSError * __autoreleasing error;
//    NSArray *allCategoriesArray = [self.managedObjectContext executeFetchRequest:fetchAllCategories error:&error];
//    if (!allCategoriesArray) {
//        NSLog(@"Error fetching all categories: %@", error.localizedDescription);
//    }
//    
//    self.allNotesCategory = [[NPAllNotesCategoryProxy alloc]
//                             initWithDictionary:@{@"identifier" : kAllNotesCategoryIdentifier,
//                             @"categoryName" : NSLocalizedString(@"All Notes", @"All Notes"),
//                             @"position" : @(-1)}
//                             inManagedObjectContext:self.managedObjectContext];
//        
//    NSMutableArray *contentArray = [allCategoriesArray mutableCopy];
////    [contentArray addObject:[[NPCategoryProxy alloc] initWithCategory:self.allNotesCategory]];
//    [contentArray addObject:self.allNotesCategory];
//    
//    [self setContent:contentArray];

    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kAllNotesCategoryIdentifier]];
    
    NSError *error;
    NSArray *fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        FetchedNotesCategory *allNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                             inManagedObjectContext:self.managedObjectContext];
        allNotesCategory.categoryID = kAllNotesCategoryIdentifier;
        
        // this will be overridden by Calculated Category subclass
        allNotesCategory.categoryName = NSLocalizedString(@"All Notes", @"All Notes");
        
        self.allNotesCategory = allNotesCategory;
        
    } else {
        
        self.allNotesCategory = fetchResult[0];
        
    }
    
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"FetchedNotesCategory"];
    [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"categoryID = %@", kRecentNotesCategoryIdentifier]];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    if (fetchResult.count == 0) {
        FetchedNotesCategory *recentNotesCategory = [NSEntityDescription insertNewObjectForEntityForName:@"FetchedNotesCategory"
                                                                                  inManagedObjectContext:self.managedObjectContext];
        recentNotesCategory.categoryID = kRecentNotesCategoryIdentifier;
        recentNotesCategory.categoryName = NSLocalizedString(@"Recent Notes", @"Recent Notes");
        
        recentNotesCategory.predicate = [NSPredicate predicateWithFormat:@"noteModified >= $dateBeforeNow"];
        
    } else {
        
        self.recentNotesCategory = fetchResult[0];
        
    }
    
    fetchRequest = [[NSFetchRequest alloc] initWithEntityName:@"Category"];
    [fetchRequest setIncludesSubentities:YES];
    
    fetchResult = [self.managedObjectContext executeFetchRequest:fetchRequest error:&error];
    
    [self setContent:[fetchResult mutableCopy]];

    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];

}

//- (BOOL)setSelectedObjects:(NSArray *)objects
//{
//    
//    BOOL success;
//    
//    success = [super setSelectedObjects:objects];
//    
//    if (success) {
//        // remove observation on previous selection
//        [self.observedCategories removeObserver:self
//                           fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                     forKeyPath:@"notes"
//                                        context:(__bridge void *)(KVO_CONTEXT_NOTES_CHANGED)];
//        // add observation on current selection
//        [objects addObserver:self
//          toObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, objects.count)]
//                  forKeyPath:@"notes"
//                     options:NSKeyValueObservingOptionNew
//                     context:(__bridge void *)(KVO_CONTEXT_NOTES_CHANGED)];
//        self.observedCategories = objects;
//    }
//    
//    return success;
//    
//}

- (void)rearrangeObjects
{
    
    NSArray *selectedObjects = self.selectedObjects;
    
    [super rearrangeObjects];
    
    [self setSelectedObjects:selectedObjects];
    
}

// binding tweak
- (id)selection
{
    
    if (self.searchScope == 1 || [self.selectedObjects containsObject:self.allNotesCategory]) {
        return self.allNotesCategory;
    }
    
    return [super selection];
    
}

#pragma mark events handling

- (void)notesToCheckChanged
{
    
    [self.tableView enumerateAvailableRowViewsUsingBlock:^(NSTableRowView *rowView, NSInteger row) {
        if (row > 0) {
            NPCategoriesTableRowView *myRowView = (NPCategoriesTableRowView *)rowView;
            BOOL hilite = NO;
            
            if (self.notesToCheckIfContained) {
                if (![self.selectionIndexes containsIndex:row]) {
                    Category *category = self.arrangedObjects[row];
                    hilite = [category.notes.allObjects containsObjects:self.notesToCheckIfContained];
                }
            }
            
            if (myRowView.hilite != hilite) {
                myRowView.hilite = hilite;
            }
        }
    }];

}

//- (void)selectionChanged
//{
//    
//    if ([self.observedCategories isEqualToArray:self.selectedObjects]) {
//        // Nothing to do here, move one
//        return;
//    }
//    
//    // remove observation on previous selection
//    [self.observedCategories removeObserver:self
//                       fromObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                                 forKeyPath:@"notes"
//                                    context:KVO_CONTEXT_NOTES_CHANGED];
//    
//    // add observation on current selection
//    self.observedCategories = self.selectedObjects;
//    [self.observedCategories addObserver:self
//                      toObjectsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, self.observedCategories.count)]
//                              forKeyPath:@"notes"
//                                 options:NSKeyValueObservingOptionNew
//                                 context:KVO_CONTEXT_NOTES_CHANGED];
//
//}

//- (void)notesChanged
//{
//
//    [self triggerSelectionObserving];
//
//}

- (void)searchScopeChanged
{
    
    [self triggerSelectionObserving];
        
}

- (void)triggerSelectionObserving
{
    
    // force category selection change to update our content
    for (Category *category in self.selectedObjects) {
        [self.managedObjectContext refreshObject:category mergeChanges:YES];
    }
//    [self willChangeValueForKey:@"selection"];
//    [self didChangeValueForKey:@"selection"];
  
}

#pragma mark data handling

- (void)addCategories:(NSArray *)categories
{
    
    // Undo
    NSUndoManager *undo = self.managedObjectContext.undoManager;
    if (![undo isUndoing]) {
        NSString *actionName;
        if (self.selectedObjects.count == 1) {
            actionName = NSLocalizedString(@"Add Category", @"Add Category Undo");
        } else {
            actionName = NSLocalizedString(@"Add Categories", @"Add Categories Undo");
        }
        [self.managedObjectContext.undoManager setActionName:actionName];
    }
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(removeCategories:)
                                                            object:categories];
    [self addObjects:categories];
    
}

- (void)complainForAttemptingAllCategoriesDeletion:(NSArray *)categories
{

    if (categories.count == 1) {
        // can't delete All Notes Category, complain with a beep
        NSBeep();
        
    } else {
        // can't delete All Notes Category, ask user if he wants to delete the other selected ones
        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self selectedcategoryNames]];
        
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:NSLocalizedString(@"Cannot delete the category “All Notes”, do you want to delete the other selected categories?",@"Cannot Delete All Notes Category Message")
                         informativeText:selectedCategories
                              alertStyle:NSInformationalAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete Others", @"Delete Other Selected Categories")]
                               onDismiss:^(NSInteger buttonIndex) {
                                   
                                   // get indexes of valid categories
                                   NSIndexSet *indexSet = [categories indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                                       return (obj != self.allNotesCategory);
                                   }];
                                   
                                   // try to delete purged categories array
                                   [self removeCategories:[categories objectsAtIndexes:indexSet]];
                                   
                               }
                                onCancel:^{
                                    // do nothing
                                }];
        
    }

}

- (void)removeCategories:(NSArray *)categories
{
    
    if ([categories containsObject:self.allNotesCategory]) {
        
        [self complainForAttemptingAllCategoriesDeletion:categories];
        
//        if (categories.count == 1) {
//            // can't delete All Notes Category, complain with a beep
//            NSBeep();
//
//        } else {
//            // can't delete All Notes Category, ask user if he wants to delete the other selected ones
//            [NSAlert showSheetModalForWindow:self.tableView.window
//                                     message:NSLocalizedString(@"Cannot delete the category “All Notes”",@"Cannot Delete All Notes Category Message")
//                             informativeText:NSLocalizedString(@"Do you want to delete the other selected categories?",@"Cannot Delete All Notes Category Informative Text")
//                                  alertStyle:NSInformationalAlertStyle
//                           cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
//                           otherButtonTitles:NSLocalizedString(@"Delete Others", @"Delete Other Selected Categories")
//                                   onDismiss:^(NSInteger buttonIndex) {
//                                       
//                                       // get indexes of valid categories
//                                       NSIndexSet *indexSet = [categories indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
//                                           return (obj != self.allNotesCategory);
//                                       }];
//                                       
//                                       // call self recursively
//                                       [self removeCategories:[categories objectsAtIndexes:indexSet]];
//                                       
//                                   }
//                                    onCancel:^{
//                                        // do nothing
//                                    }];
//            
//        }
        
        return;
        
    }
    
    
    // Undo
    NSUndoManager *undo = self.managedObjectContext.undoManager;
    if (![undo isUndoing]) {
        NSString *actionName;
        if (self.selectedObjects.count == 1) {
            actionName = NSLocalizedString(@"Delete Category", @"Delete Category Undo");
        } else {
            actionName = NSLocalizedString(@"Delete Categories", @"Delete Categories Undo");
        }
        [self.managedObjectContext.undoManager setActionName:actionName];
    }
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(addCategories:)
                                                           object:categories];

    [self removeObjects:categories];
    
}

- (Category *)newCategory{
    
    NSString *categoryName = NSLocalizedString(@"New Category", @"New Category Name");
    
    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
	// Create new category
	Category *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
                                                          inManagedObjectContext:self.managedObjectContext];
    newCategory.categoryName = categoryName;
//    newCategory.position = @(0);  position is 0 by default
	
	// add new object to controller, will be selected as set in IB
    [self addCategories:@[newCategory]];
//    [self addObjectWithUndo:newCategory];
    
    return newCategory;
    
}

- (BOOL)isCategoryAtIndex:(NSInteger)index
{
    
    return (self.arrangedObjects[index] != self.allNotesCategory);
    
}

#pragma mark - import handling

- (void)importNotesAtURLs:(NSArray *)URLs
           intoCategories:(NSArray *)categories
{
	
    if ([self.delegate respondsToSelector:@selector(tableArrayController:importNotesAtURLs:intoCategories:completionHandler:)]) {
        [self.delegate tableArrayController:self
                          importNotesAtURLs:URLs
                             intoCategories:categories
                          completionHandler:NULL];
    }
    
}

#pragma mark - export handling

- (void)exportNotesInCategories:(NSArray *)categoriesToExport
                          toURL:(NSURL *)categoryURL
             exportedFoldersNames:(NSMutableArray *)exportedFoldersNames
{
    
//    NSMutableArray *exportedFilesNames = [NSMutableArray arrayWithCapacity:categoriesToExport.count];
    
    for (Category *category in categoriesToExport) {

        NSString *categoryFolderName = [self exportNotesInCategory:category toURL:categoryURL];
        
        if (categoryFolderName) {
            [exportedFoldersNames addObject:categoryFolderName];
        }
        
    }
    
}

- (NSString *)exportNotesInCategory:(Category *)category
                              toURL:(NSURL *)categoryURL
{

    NSString *categoryFolderName = nil;
    
    NSURL *exportedCategoryURL = nil;
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    BOOL isDirectory = NO;

    if ([fileManager fileExistsAtPath:categoryURL.path isDirectory:&isDirectory] && isDirectory) {
        
        // get a name for the file
        categoryFolderName = category.categoryName;
        
        // try to avoid overwrite existing folders
        if ([fileManager fileExistsAtPath:[categoryURL.path stringByAppendingPathComponent:categoryFolderName]]) {
            
            NSString *tempName;
            NSInteger i = 0;
            do {
                i++;
                tempName = [NSString stringWithFormat:@"%@ %ld", categoryFolderName, (long)i];
            } while ([fileManager fileExistsAtPath:[categoryURL.path stringByAppendingPathComponent:tempName]]);
            categoryFolderName = tempName;
            
        }
        
        // build an URL for the folder
        // replace question mark, why cannnot be done by stringByAddingPercentEscapesUsingEncoding function?
        CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                         (CFStringRef)categoryFolderName,
                                                                         NULL,
                                                                         CFSTR("?"),
                                                                         kCFStringEncodingUTF8);
        
        exportedCategoryURL = [NSURL URLWithString:(__bridge NSString *)escapedURL
                                 relativeToURL:categoryURL];
        
        // release the escapedURL
        CFRelease(escapedURL);
        
        // create the folder
        NSError * __autoreleasing error;
        if ([fileManager createDirectoryAtURL:exportedCategoryURL
                  withIntermediateDirectories:NO
                                   attributes:nil
                                        error:&error]) {
            
            [self exportNotes:category.notes.allObjects
                        toURL:exportedCategoryURL
           exportedFilesNames:nil];

        } else {
            
            NSLog(@"Couldn't create folder “%@” for export, error: %@", categoryFolderName, error.localizedDescription);
            
        }
        
    }
    
    return categoryFolderName;

}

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
    
}

#pragma mark - Table View Delegate

//- (NSTableRowView *)tableView:(NSTableView *)tableView rowViewForRow:(NSInteger)row
//{
//    
//    NPCategoriesTableRowView *rowView = [tableView rowViewAtRow:row makeIfNecessary:YES];
//    if (!rowView) {
//        rowView = [[NPCategoriesTableRowView alloc] initWithFrame:NSMakeRect(0, 0, 10, 10)];
//    }
//
//    if ([self isCategoryAtIndex:row]) {
//		if (self.notesToCheckIfContained) {
//			if (!(row == [self selectionIndex])) {
//                Category *category = self.arrangedObjects[row];
//				if ([category.notes.allObjects containsObjects:self.notesToCheckIfContained]) {
//					// use selected text background color to hilite linked categories
//                    rowView.hilite = YES;
////					rowView.emphasized = YES;
////                    rowView.selected = YES;
////                    rowView.backgroundColor = [NSColor selectedTextBackgroundColor];
//				}
//			}
//		}
//	}
//
//    return rowView;
//    
//}

- (void)tableView:(NSTableView *)aTableView willDisplayCell:(id)aCell forTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex
{
	
	if ([self isCategoryAtIndex:rowIndex]) {
		if (self.notesToCheckIfContained) {
			if (!(rowIndex == [self selectionIndex])) {
				if ([self.arrangedObjects[rowIndex] containsObjects:self.selectedObjects]) {
					// use selected text background color to hilite linked categories
					[[NSColor selectedTextBackgroundColor] set];
					NSRectFill([aTableView rectOfRow:rowIndex]);
				}
			}
		}
	}
	
}

// NPTableViewDelegate
- (void)deleteSelection
{
    
	if (([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {
		// option key pressed so don't bother with the dialog
		[self removeCategories:self.selectedObjects];
        
	} else {
        
        NSArray *categories = self.selectedObjects;
        
        if ([categories containsObject:self.allNotesCategory]) {
            
            [self complainForAttemptingAllCategoriesDeletion:categories];
                        
            return;
            
        }

		// show a dialog to confirm deletion
        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self selectedcategoryNames]];
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:NSLocalizedString(@"Do you want to delete the selected categories?",@"Delete Selected Categories Message")
                         informativeText:selectedCategories
                              alertStyle:NSInformationalAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Categories")]
                               onDismiss:^(NSInteger buttonIndex) {
                                
                                   [self removeCategories:self.selectedObjects];
                                   
                               }
                                onCancel:^{
                                    // do nothing
                                }];
		
	}

}

#pragma mark - Table View Datasource

// Drag & drop
- (NSDragOperation)tableView:(NSTableView *)aTableView
				validateDrop:(id < NSDraggingInfo >)info
				 proposedRow:(NSInteger)row
	   proposedDropOperation:(NSTableViewDropOperation)operation
{
    
    if (row < aTableView.numberOfRows) {
        
        // get the dragging source
        id dragSource = [info draggingSource];
        if ([dragSource isKindOfClass:[NSTableView class]]) {
            // dragging source is one of our application tables, cast it properly and get its controller
            NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
            if (sourceController.managedObjectContext != self.managedObjectContext) {
                // source comes from another document, not supported currently
                return NSDragOperationNone;
            }
            
            if (![self.selectionIndexes containsIndex:row] && [self isCategoryAtIndex:row]) {
                // can't drop on current or default category
                [aTableView setDropRow:row dropOperation:NSTableViewDropOn];
                return NSDragOperationLink;
            }
            
        } else {
            // should be files
            [aTableView setDropRow:row dropOperation:NSTableViewDropOn];
            return NSDragOperationCopy;
        }
 
    }
	
	return NSDragOperationNone;
    
}

- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
	if (data) {
		
		// data passed by drag was an index set, the notes list dragged rows want to be linked to category
		NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        // get the dragging source
        id dragSource = [info draggingSource];
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        // get the dragged notes in an array
        NSArray *draggedNotes = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];
        // Undo handling
        NSString *actionName;
        if (draggedNotes.count == 1) {
            actionName = NSLocalizedString(@"Add note to Category", @"Add note to Category Undo");
        } else {
            actionName = NSLocalizedString(@"Add notes to Category", @"Add notes to Category Undo");
        }
        [self.managedObjectContext.undoManager setActionName:actionName];
        // link them to category
        [self.arrangedObjects[row] addNotes:[NSSet setWithArray:draggedNotes]];

		return YES; //[owner linkCategoryAtIndex:row toNotesIndexes:rowIndexes];
		
	}
	
    // check for files
    NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
		
        NSArray *categories = nil;
        if ([self isCategoryAtIndex:row]) {
            categories = @[self.arrangedObjects[row]];
        }
        
		[self importNotesAtURLs:URLs
         intoCategories:categories];
		
		return YES;
		
	}

	return NO;
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
	
    // declare valid types for our drag
	[pboard declareTypes:@[kRowIndexesDataType, NSFilesPromisePboardType] owner:nil];
    
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
	[pboard setData:data forType:kRowIndexesDataType];
    
	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
					forType:NSFilesPromisePboardType];
	
	return YES;
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
{
	
	NSMutableArray *exportedFoldersNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
	
	[self exportNotesInCategories:[self.arrangedObjects objectsAtIndexes:indexSet]
                            toURL:dropDestination
             exportedFoldersNames:exportedFoldersNames];
	
	return exportedFoldersNames;
	
}

#pragma mark - public methods

- (void)newCategoryEditingName:(BOOL)editName;
{
    
    [self newCategory];
    
	if (editName) {
		// edit the newly added category
        [self.tableView editColumn:0
                               row:self.selectionIndex
                         withEvent:nil
                            select:YES];
	}

}

//- (void)newCategoryWithDictionaryData:(NSDictionary *)inCategoryDictionary
//{
//    
//    NSString *categoryName;
//	NSArray *linkedNotes = nil;
//    
//	BOOL editName = YES;  // new category likely wants to be edited
//                           // handle category data
//	if (inCategoryDictionary) {
//		categoryName = [inCategoryDictionary objectForKey:@"categoryName"];
//		linkedNotes = [inCategoryDictionary objectForKey:@"linkedNotes"];
//		editName = NO;  // don't select existing category
//	} else {
//		categoryName = NSLocalizedString(@"New Category", @"New Category Name");
//	}
//    
//    // Undo
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
//	// Create new category
//	Category *newCategory = [NSEntityDescription insertNewObjectForEntityForName:@"Category"
//                                                          inManagedObjectContext:self.managedObjectContext];
//    newCategory.categoryName = categoryName;
//    newCategory.position = 0;
//	
//	// handle category data
//	if (linkedNotes) {
//		// handle linked notes
//        newCategory.notes = [NSSet setWithArray:linkedNotes];
//	}
//	
//	// add new object to controller, will be selected as set in IB
//    [self addObject:newCategory];
//		
//	if (editName) {
//		// edit the newly added category
//        [self.tableView editColumn:0
//                               row:self.selectionIndex
//                         withEvent:nil
//                            select:YES];
//	}
//	    
//}

- (BOOL)categorySelected
{
    
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"ANY fixedCategory == YES"];
    
    return ![predicate evaluateWithObject:self.selectedObjects];
    
//    return ![self.selectedObjects containsObject:self.allNotesCategory];
    
}

- (NSString *)selectedcategoryNames
{
    
    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:self.selectedObjects.count];
    
    for (Category *category in self.selectedObjects) {
        if (category != self.allNotesCategory) {
            [categoryNames addObject:category.categoryName];
        }
    }
    
    return [categoryNames componentsJoinedByString:@", "];
    
}

//- (NSArray *)selectedObjectsIDURIRepresentations
//{
//    
//    NSArray *selectedObjects = self.selectedObjects;
//    NSMutableArray *IDURIs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
//    for (id obj in selectedObjects) {
//        [IDURIs addObject:[obj identifier]];
////        if ([obj isEqual:self.allNotesCategory]) {
////            [IDURIs addObject:kAllNotesCategoryIdentifier];
////        } else {
////            [IDURIs addObject:obj.objectID.URIRepresentation];            
////        }
//    }
//    
//    // make sure to return an immutable array
//    return [NSArray arrayWithArray:IDURIs];   
//    
//}

// !!BROKEN MECHANISM FOR CONTROLLERS!!
//+ (NSSet *)keyPathsForValuesAffectingValueForKey:(NSString *)key
//{
//    
//    NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
//    
//    if ([key isEqualToString:@"selection"]) {
//        keyPaths = [keyPaths setByAddingObject:@"searchScope"];
//    }
//    
//    return keyPaths;
//    
//}

@end
