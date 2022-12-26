//
//  NPTagsController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPTagsController.h"
#import "NPCategoryToken.h"
#import "NPNotesArrayController.h"
#import "NPCategoriesArrayController.h"
#import "NPNote.h"
#import "NPDocumentController.h"

@interface NPTagsController ()

/*!
 The managed object context to which the represented Category objects pertain. Can't use the managedObjectContext property of NSController to store this since it's reserved to core data controller mode.
 */
- (NSManagedObjectContext *)tagsManagedObjectContext;

/*!
 Private utility method to set up the contents dictionary with the passed Category objects.
 */
- (void)setContentForCategories:(NSArray *)categories;

/*!
 Private utility method to set up the observation on the passed Note objects.
 */
- (void)observeNotes:(NSArray *)notes;

/*!
 Private utility method to clear the observation on the Note objects.
 */
- (void)removeNotesObservation;

/*!
 Private utility method to retrieve a proper Category object from its tag token representation.
 */
- (NPCategory *)categoryFromToken:(NPCategoryToken *)categoryToken;

/*!
 Private utility method to build a category token object from a string.
 */
- (NPCategoryToken *)tokenForString:(NSString *)string;

/*!
 Private utility method to display a popover to confirm the creation of a new category.
 */
- (void)showAddCategoryPopover;

/*!
 Method called when the tokenMenu's menuWillSendAction notification is received.
 */
- (void)menuWillSendAction:(NSNotification *)notification;

/*!
 Method called when the categoryNameChanged notification is received.
 */
- (void)categoryNameChanged:(NSNotification *)notification;

/*!
 The Note objects we're observing.
 */
@property (strong, nonatomic) NSArray *observedNotes;

/*!
 The popover controller to handle category creation from the tags token field.
 */
@property (strong, nonatomic) NPAddCategoryPopoverViewController *addCategoryPopoverViewController;

/*!
 Keep track of how many new Category objects we're going to add.
 */
@property (readwrite) NSUInteger addCategoryCount;

/*!
 The tag items we're going to add.
 */
@property (strong, nonatomic) NSMutableArray *addCategoryPopoverItems;

/*!
 The Category object we represent in the token menu.
 */
@property (strong, nonatomic) NPCategory *tokenMenuCategory;

/*!
 The menu to be displayed when the token down arrow is clicked.
 */
@property (strong, nonatomic) NSMenu *tokenMenu;

/*!
 Flag keeping track of editing in progress to avoid unnecessary processing.
 */
@property (readwrite) BOOL editingBegun;

/*!
 A copy of object value array of the token field, to avoid unnecessary processing.
 */
@property (strong, readwrite) NSArray *initialObjectValue;

/*!
 @var registeredEditors
 
 An array storing the current editors in controller, the Token field will register here whenever user is editing it.
 */
@property (strong, nonatomic) NSMutableArray *registeredEditors;

@end

static void* const KVO_CONTEXT_NOTE_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTE_SELECTION_CHANGED";
static void* const KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED";
static void* const KVO_CONTEXT_NOTE_CATEGORIES_CHANGED = (void *)@"KVO_CONTEXT_NOTE_CATEGORIES_CHANGED";
//#define IGNORE_TOKEN @"<-IGNORE_TOKEN->"

@implementation NPTagsController

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    self.registeredEditors = [NSMutableArray array];
    
    self.addCategoryPopoverItems = [NSMutableArray array];
    
    // the token menu template, will be reused for every token
    self.tokenMenu = [[NSMenu alloc] init];
    NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Select Tag", @"Select Tag")
                                                      action:@selector(selectTag:)
                                               keyEquivalent:@""];
    
    [self.tokenMenu addItem:menuItem];
    
//#ifdef REG_REQUIRED
//    NPDocumentController *controller = (NPDocumentController *)[NSDocumentController sharedDocumentController];
//    if (controller.isCool) {
//#endif
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Tag…", @"Edit Tag…")
                                          action:@selector(editTag:)
                                   keyEquivalent:@""];
    menuItem.tag = 1;
    
    [self.tokenMenu addItem:menuItem];
        
//#ifdef REG_REQUIRED
//    }
//#endif
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Remove Tag", @"Remove Tag")
                                          action:@selector(removeTag:)
                                   keyEquivalent:@""];
    
    menuItem.target = self;
    [self.tokenMenu addItem:menuItem];
    
    // observe relevant changes and events
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(categoryNameChanged:)
                                                 name:@"NPCategoryNameChanged"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(menuWillSendAction:)
                                                 name:NSMenuWillSendActionNotification
                                               object:self.tokenMenu];
    
    [self.notesController addObserver:self
                           forKeyPath:@"selection"
                              options:NSKeyValueObservingOptionNew
                              context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
    [self.categoriesController addObserver:self
                                forKeyPath:@"selection"
                                   options:NSKeyValueObservingOptionNew
                                   context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];
    
}

- (NSManagedObjectContext *)tagsManagedObjectContext
{
    
    // use the managed object context of the Categories controller
    return self.categoriesController.managedObjectContext;
    
}

- (void)setUpWithNoteItem:(NPNote *)note categoryController:(NPCategoriesArrayController *)categoryController
{
    
    // just in case
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selection"
                                      context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];

    self.noteItem = note;
    self.categoriesController = categoryController;
    
    [self observeNotes:@[self.noteItem]];
    
    NSArray *categories = [self.noteItem.categories allObjects];
    
    [self setContentForCategories:categories];
    
    [self.categoriesController addObserver:self
                                forKeyPath:@"selection"
                                   options:NSKeyValueObservingOptionNew
                                   context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];

}

- (void)refreshContents
{

    // the categories we're going to represent
    NSArray *categories;
    
    if (self.notesController) {
        // we're in multiple notes mode, get our info from the Notes controller property
        
        [self observeNotes:self.notesController.selectedObjects];
        
        NSUInteger selectedCount = self.notesController.selectionIndexes.count;
        
        if (selectedCount > 0) {
            
            if (selectedCount > 1) {
                
                // get all linked categories (@distinctUnionOfSets is supposed to return a NSSet, but returns an array instead)
                categories = [self.notesController.selection valueForKeyPath:
                              @"@distinctUnionOfSets.categories"];
                
            } else if (selectedCount == 1) {
                
                categories = [[self.notesController.selection valueForKey:kCategories] allObjects];
                
            }
            
        }
        
    } else {
        // we're in single note window mode, get our info from the noteItem property
        
        categories = [self.noteItem.categories allObjects];
        
    }
    
    [self setContentForCategories:categories];
    
}

- (void)setContentForCategories:(NSArray *)categories
{
    
    // make sure the categories are not of the fetched category type
    NSArray *filteredCategories = [categories filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"isPlainCategory == TRUE"]];
    
    NSMutableArray *categoryTokens = [NSMutableArray arrayWithCapacity:filteredCategories.count];
    
    for (NPCategory *category in filteredCategories) {
        // build an array of tag tokens
        NPCategoryToken *token = [[NPCategoryToken alloc] initWithCategory:category];
        [categoryTokens addObject:token];
    }
    
    // the content dictionary with only one "categories" key will hold the tokens array
    id content = [NSMutableDictionary dictionaryWithDictionary:@{kCategories: [NSArray arrayWithArray:categoryTokens]}];
    
    // force content change observing
//    [self setContent:nil]; //][NSDictionary dictionary]];
//     dispatch_async(dispatch_get_main_queue(), ^{
    [self setContent:content];
//    });

}

- (void)observeNotes:(NSArray *)notes
{
    
    // remove previus obervations
    [self removeNotesObservation];
    
    // set our ivar
    self.observedNotes = notes;
    
    // observe the category property of our notes so we can refresh our interface when some change occurs
    NSIndexSet *allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.observedNotes count])];
    [self.observedNotes addObserver:self
                 toObjectsAtIndexes:allIndexes
                         forKeyPath:kCategories
                            options:NSKeyValueObservingOptionNew
                            context:KVO_CONTEXT_NOTE_CATEGORIES_CHANGED];
    
}

- (void)removeNotesObservation
{
    
    NSIndexSet *allIndexes = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [self.observedNotes count])];
    [self.observedNotes removeObserver:self
                  fromObjectsAtIndexes:allIndexes
                            forKeyPath:kCategories
                               context:KVO_CONTEXT_NOTE_CATEGORIES_CHANGED];
    
    // clear the ivar
    self.observedNotes = nil;

}


- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    [self removeNotesObservation];
    
    [self.notesController removeObserver:self
                              forKeyPath:@"selection"
                                 context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
    [self.categoriesController removeObserver:self
                                   forKeyPath:@"selection"
                                      context:KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED];

    
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTE_SELECTION_CHANGED ||
        context == KVO_CONTEXT_NOTE_CATEGORIES_CHANGED ||
        context == KVO_CONTEXT_CATEGORIES_SELECTION_CHANGED) {
        
        // when some relevant event or change occurs, refresh our interface
        [self refreshContents];
    
    }
    
}

- (void)menuWillSendAction:(NSNotification *)notification
{
    
    // a token menu was selected
    
    if (self.editingBegun) {
        // we were editing
        NSMenuItem *menuItem = [notification.object highlightedItem];
        if (menuItem.target != self) {
            // so need our changes to be noticed, let's trigger the action mechanism
            [[NSApp keyWindow] makeFirstResponder:nil];
        }
    }
    
}

- (void)categoryNameChanged:(NSNotification *)notification
{
    
    // maybe the category is in our contents
    [self refreshContents];
    
}

#pragma mark - Utility methods

- (NPCategory *)categoryFromToken:(NPCategoryToken *)categoryToken
{
    
    NPCategory *category = categoryToken.category;
    
    if (!category) {
        // try to resolve the category by its URI representation
        NSManagedObjectID *objectID = [[self tagsManagedObjectContext].persistentStoreCoordinator managedObjectIDForURIRepresentation:categoryToken.categoryURIRepresentation];
        if (objectID && !objectID.temporaryID) {
            // get the object from the context, but only if it actually exists
            NSError __autoreleasing *error = nil;
            NSManagedObject *object = [[self tagsManagedObjectContext] existingObjectWithID:objectID error:&error];
            if (error) {
                NSLog(@"ID error: %@", error);
            }
            
            if ([object isKindOfClass:[NPCategory class]]) {
                // make sure the object is of the right type
                category = (NPCategory *)object;
            }
            
        }
//        else {
//            // object is not yet registered in context, check if it has been just added.
////            category = self.addedCategories[categoryToken.categoryURIRepresentation.absoluteString];
//        }
    }

    return category;
    
}

- (NPCategoryToken *)tokenForString:(NSString *)string
{
    
    NPCategoryToken *token = nil;

    // filter the plain categories whose name matches the passed editingString
    NSArray *objects = [[self.categoriesController plainCategories] filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", string]];
    
    // get first matching item, does not handle duplicate category names
    NPCategory *category = objects.firstObject;
    if (category) {
        // create a token tag
        token = [[NPCategoryToken alloc] initWithCategory:category];
    }
    
    return token;
    
}

- (void)showAddCategoryPopover
{

    // pick the first item on our tags to add array
    NSDictionary *addCategoryPopoverItem = self.addCategoryPopoverItems.firstObject;
    
    // sanity check
    if (addCategoryPopoverItem) {
        // remove the item we're processing from the array
        [self.addCategoryPopoverItems removeObjectAtIndex:0];
        
        // the item is a dictionary with 2 keys:
        // the token field we're acting upon
        NSTokenField *tokenField = addCategoryPopoverItem[kTokenField];
        // the name of the category we want to add
        NSString *categoryName = addCategoryPopoverItem[kCategoryName];
        
        // get a fallback frame in case we're not able to calculate the exact spot where the token is located
//        NSRect tokenFrame = tokenField.bounds;

        // get the frame of the token we want to add as new tag
        NSRect tokenFrame = [self frameOfToken:categoryName
                                         inTokenField:tokenField
                             selectingToken:YES];
        if (NSEqualRects(tokenFrame, NSZeroRect)) {
            tokenFrame = tokenField.bounds;
        }
        
//        // try to make sure the token field is the first responder since we need its field editor to get the token geometry
//        BOOL getTokenGeometry = [tokenField isFirstResponder];
//
//        if (!getTokenGeometry) {
//            if ([tokenField.window makeFirstResponder:tokenField]) {
//                getTokenGeometry = YES;
//            };
//        }
//
//        if (getTokenGeometry) {
//            // get the current editor text view
//            NSTextView *tokenEditor = (NSTextView *)[tokenField currentEditor];
//            // get the index of the token we want to add as new tag
//            NSUInteger tokenIndex = [tokenField.objectValue indexOfObject:categoryName];
//            // infer a range
//            NSRange tokenRange = NSMakeRange(tokenIndex, 1);
//            if (!NSEqualRanges(tokenRange, NSNotFoundRange)) {
//                // range is valid
////            if (tokenRange.location != NSNotFound) {
//                // get the frame of the token in the view
//                tokenFrame = [[tokenEditor layoutManager] boundingRectForGlyphRange:tokenRange
//                                                                    inTextContainer:tokenEditor.textContainer];
//                // select the token
//                [tokenEditor setSelectedRange:tokenRange];
//            }
//            
//        }

        // make sure to give up the first responder status
        [tokenField.window makeFirstResponder:nil];
        
        // display the popover
        [self.addCategoryPopoverViewController showPopoverForCategoryDictionary:@{@"categoryName": categoryName}
                                                                       fromView:tokenField
                                                                        inFrame:tokenFrame
                                                                    contextInfo:@{@"tokenField": tokenField}];

    }

}

- (NSRect)frameOfToken:(NSString *)token
          inTokenField:(NSTokenField *)tokenField
        selectingToken:(BOOL)select
{
    
    // try to make sure the token field is the first responder since we need its field editor to get the token geometry
    BOOL getTokenGeometry = [tokenField isFirstResponder];
    
    if (!getTokenGeometry) {
        if ([tokenField.window makeFirstResponder:tokenField]) {
            getTokenGeometry = YES;
        };
    }

    
    if (getTokenGeometry) {
        // get the current editor text view
        NSTextView *tokenEditor = (NSTextView *)[tokenField currentEditor];
        // get the index of the token
        NSUInteger tokenIndex = [tokenField.objectValue indexOfObject:token];
       // infer a range
        NSRange tokenRange = NSMakeRange(tokenIndex, 1);
        if (!NSEqualRanges(tokenRange, NSNotFoundRange)) {
            // range is valid
            // get the frame of the token in the view
            NSRect tokenFrame = [[tokenEditor layoutManager] boundingRectForGlyphRange:tokenRange
                                                                inTextContainer:tokenEditor.textContainer];
            if (select) {
                // select the token
                [tokenEditor setSelectedRange:tokenRange];
            }
            
            return tokenFrame;
            
        }
        
    }

    return NSZeroRect;
    
}

#pragma mark - Editing support

- (void)discardEditing
{
    
    NSControl *control = self.registeredEditors.lastObject;
    if (control) {
        [self.delegate objectDidEndEditing:self];
        [self.registeredEditors removeLastObject];
        [self refreshContents];
    }
    
}

- (BOOL)commitEditing
{
    
    NSControl *control = self.registeredEditors.lastObject;
    if (control) {
        BOOL didCommit = [[control window] makeFirstResponder:nil];
        if (didCommit) {
            [self.delegate objectDidEndEditing:self];
            [self.registeredEditors removeLastObject];
        }
        return didCommit;
    }
    
    return YES;
    
}

- (BOOL)commitEditingAndReturnError:(NSError * _Nullable __autoreleasing *)error
{
    
    if (![self commitEditing]) {
        // commit failed
        if (error != NULL) {
            // fill error object
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain
                                         code:1
                                     userInfo:@{NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Couldn't commit the tag change", @"Commit Tag Error")}];
        }
        
        return NO;
        
    };

    return YES;
}

- (void)commitEditingWithDelegate:(id)delegate
                didCommitSelector:(SEL)didCommitSelector
                      contextInfo:(void *)contextInfo
{
    
    void (*didCommitBlock)(id, SEL, id, BOOL, void*);
    didCommitBlock = (void (*)(id, SEL, id, BOOL, void*))[delegate methodForSelector:didCommitSelector];
    if (didCommitBlock) {
        while (self.registeredEditors.count > 0) {
            BOOL didCommit = [self commitEditing];
            didCommitBlock(delegate, didCommitSelector, self, didCommit, contextInfo);
        }
    }
    
}

#pragma mark - Token Field delegate

- (BOOL)control:(NSControl *)control textShouldBeginEditing:(NSText *)fieldEditor
{
    
    [self.registeredEditors addObject:control];
    
    // inform the delegate
    [self.delegate objectDidBeginEditing:self];
    
    // set the editing flag
    self.editingBegun = YES;
    
    // store a copy of the current object value
    self.initialObjectValue = [[self.content valueForKey:kCategories] copy];
    
    return YES;
    
}

- (BOOL)control:(NSControl *)control textShouldEndEditing:(NSText *)fieldEditor
{
    
    // inform the delegate
    [self.delegate objectDidEndEditing:self];

    return YES;

}

- (NSString *)tokenField:(NSTokenField *)tokenField displayStringForRepresentedObject:(id)representedObject
{

    

    if ([representedObject isKindOfClass:[NPCategoryToken class]]) {
        // get category name

        // cast the proper object
        NPCategoryToken *categoryToken = (NPCategoryToken *)representedObject;
        return categoryToken.categoryName;
        
//        NSString *mark = @"";
//
//        // work with objects
//        NPCategory *category = [self categoryFromToken:categoryToken];
//        if ([self.categoriesController.selectedObjects containsObject:category]) {
//
//            // category with this name is selected, mark it
//            mark = @"◆ ";
//
//        }
//
//        return [NSString stringWithFormat:@"%@%@", mark, categoryToken.categoryName];

    }
    
    // return the object unchanged
    return representedObject;
    
}

- (NSArray *)tokenField:(NSTokenField *)tokenField
completionsForSubstring:(NSString *)substring
           indexOfToken:(NSInteger)tokenIndex
    indexOfSelectedItem:(NSInteger *)selectedIndex
{
    
    // get only the plain categories
    NSArray *objects = [self.categoriesController plainCategories];
    
    // get current linked categories
    NSArray *tokenCategories = [self.content[kCategories] valueForKey:@"categoryName"];
    
    // filter the ones not currently linked and whose name begins with the passed substring
    objects = [objects filteredArrayUsingPredicate:
               [NSPredicate predicateWithFormat:@"(NOT categoryName IN %@) AND (categoryName BEGINSWITH[cd] %@)", tokenCategories, substring]];
    
    return [objects valueForKey:@"categoryName"];
    
}

- (NSString *)tokenField:(NSTokenField *)tokenField editingStringForRepresentedObject:(id)representedObject
{
    
    // disable token editing
    return nil;
    
}

- (id)tokenField:(NSTokenField *)tokenField representedObjectForEditingString:(NSString *)editingString
{
    
    if (!self.editingBegun) {
        return nil;
    }

    id representedObject = [self tokenForString:editingString];

    if (representedObject) {
        // got a valid one, check if it is a duplicate

        // get its current object value array
        NSArray *objectValue = self.content[kCategories];
      
        // get the index of the item in the array that matches the name of the tag to be added
//        NSUInteger tokenIndex = [objectValue indexOfObject:editingString];
        
        if ([objectValue containsObject:representedObject]) {
            // try to select it
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self frameOfToken:representedObject
                             inTokenField:tokenField
                           selectingToken:YES];
            });
            
            // bail out
            return nil;
        }
        
    }

    if (!representedObject) {
        // we ain't got a matching category, ask if a new one should be added
        
#ifndef TIME_TRIAL
#ifdef REG_REQUIRED
        NPDocumentController *controller = (NPDocumentController *)[NSDocumentController sharedDocumentController];
        if (!controller.isCool) {
            
            self.editingBegun = NO;
            
            if (![controller checkAddCategoryRegistrationLimit:1 showWarning:NO]) {
                
                // delay action until the new token has been created
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                    // get its current object value array
                    NSMutableArray *objectValue = [NSMutableArray arrayWithArray:[tokenField objectValue]];
                    // get the index of just added token
                    NSUInteger tokenIndex = [objectValue indexOfObject:editingString];
                    if (tokenIndex != NSNotFound) {
                        // remove the corresponding string object from the array
                        [objectValue removeObjectAtIndex:tokenIndex];
                        
                        // refresh our content
                        NSMutableDictionary *content = [NSMutableDictionary dictionaryWithDictionary:@{kCategories: [NSArray arrayWithArray:objectValue]}];
                        
                        // force content change observing
                        [self setContent:nil];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self setContent:content];
                        });

                        // force the insertion point after the added token
                        [tokenField.window makeFirstResponder:tokenField];
                        NSText *fieldEditor = [tokenField currentEditor];
                        [fieldEditor setSelectedRange:NSMakeRange([[fieldEditor string] length], 0)];
                        
                    }
                    
                    // time to show the warning
                    [controller unregisteredFeatureWarning:addCategoryFeature];

                });
          
                return nil;

            }
        
        }
#endif // REG_REQUIRED
#endif //!TIME_TRIAL
        
        // try to avoid duplicates
       
        // get the last tag we added to the array of items to be added
        NSString *lastString = [self.addCategoryPopoverItems.lastObject valueForKey:@"categoryName"];
        if (![editingString isEqualToString:lastString]) {

            // no item with this name exists, add one to the array
            [self.addCategoryPopoverItems addObject:@{kCategoryName: editingString,
                                                      kTokenField: tokenField}];
            
            // update the count of items to be added
            self.addCategoryCount += 1;
            
            // create the popover if needed
            if (!self.addCategoryPopoverViewController) {
                self.addCategoryPopoverViewController = [[NPAddCategoryPopoverViewController alloc] init];
                self.addCategoryPopoverViewController.delegate = self;
            }
            
            if (self.addCategoryCount == 1) {
                // delay action until the new token has been created
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self showAddCategoryPopover];
                });
            }

        }

    }
    
    return representedObject;
    
}

- (BOOL)tokenField:(NSTokenField *)tokenField hasMenuForRepresentedObject:(id)representedObject
{
 
    // menus available for our tokens
    return [representedObject isKindOfClass:[NPCategoryToken class]];
    
}

- (NSMenu *)tokenField:(NSTokenField *)tokenField menuForRepresentedObject:(id)representedObject
{
    
    // get the real thing
    id object = [self categoryFromToken:representedObject];
    
    if (object) {
        // set appropriate represented object to the menu items
        for (NSMenuItem *menuItem in [self.tokenMenu itemArray]) {
            
#ifdef REG_REQUIRED
            NPDocumentController *controller = (NPDocumentController *)[NSDocumentController sharedDocumentController];
            if (menuItem.tag == 1) {
                [menuItem setHidden:!controller.isCool];
            }
#endif
            
            if (menuItem.target == self) {
                // we deal with a dictionary
                menuItem.representedObject = @{@"tokenField": tokenField,
                                               @"categoryToken": representedObject};
            } else {
                // others deal with Category objects
                menuItem.representedObject = object;
            }
        }

    }
    
    return self.tokenMenu;
    
}


- (NSArray *)tokenField:(NSTokenField *)tokenField readFromPasteboard:(NSPasteboard *)pboard
{
    
    // get the pasteboard string object
    NSString *objectsString = [pboard stringForType:NSPasteboardTypeString];
    
    if (objectsString) {
        
        // build a suitable array
        NSArray *stringsArray = [objectsString componentsSeparatedByString:@"\n"]; //@","];
        
        // init an array to be modified inside a block
        __block NSMutableArray *representedObjects = [NSMutableArray arrayWithCapacity:stringsArray.count];
        
        [stringsArray enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
            
            // try to get a token from the string
            NPCategoryToken *categoryToken = [self tokenForString:obj];
            if (categoryToken) {
                // got a valid one, check if it is a duplicate
                NSArray *tokenCategories = [self.content valueForKey:kCategories];
                if (![tokenCategories containsObject:categoryToken]) {
                    // add it to the array
                    [representedObjects addObject:categoryToken];
                }
                
            }
            
        }];
        
        if (representedObjects.count > 0) {
            
            return representedObjects;
            
        }
        
    }
    
    return nil;
    
}

#pragma mark - AddCategoryPopover View delegate

- (void)addCategoryPopoverViewControllerDidClose:(NPAddCategoryPopoverViewController *)controller
                                     contextInfo:(NSDictionary *)contextInfo
{
    
    // decrement the count
    self.addCategoryCount -= 1;
    
    // get the token field passed with the context dictionary
    NSTokenField *tokenField = contextInfo[@"tokenField"];
    // get its current object value array
    NSMutableArray *objectValue = [NSMutableArray arrayWithArray:[tokenField objectValue]];
    // get the index of the item in the array that matches the name of the tag to be added
    NSUInteger tokenIndex = [objectValue indexOfObject:controller.categoryDictionary[@"categoryName"]];
    
    if (controller.canceled) {
        // user canceled the add
        if (tokenIndex != NSNotFound) {
            // remove the corresponding string object from the array
            [objectValue removeObjectAtIndex:tokenIndex];
        }
        
    } else {
        
        // set undo name for the action
        [[self tagsManagedObjectContext].undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
        
        // create a new category here
        NPCategory *category = [self.categoriesController newCategoryWithName:controller.categoryDictionary[@"categoryName"] selectIt:NO];
        
        // be sure to save the document here
//        [NSDocumentController.sharedDocumentController.currentDocument saveDocument:self];
//        [[self tagsManagedObjectContext] save:nil];
        
        if (tokenIndex != NSNotFound) {
            // replace the corresponding string with a proper token object
            NPCategoryToken *categoryToken = [[NPCategoryToken alloc] initWithCategory:category];
            // store here the just created category, we may need it when trying to resolve the token if context has not yet registered it
//            self.addedCategories[categoryToken.categoryURIRepresentation.absoluteString] = category;
            // update the token object
            [objectValue replaceObjectAtIndex:tokenIndex withObject:categoryToken];
        }
        
        // make sure this editing gets noticed
        self.editingBegun = YES;
        
    }
    
    // refresh our content
    NSMutableDictionary *content = [NSMutableDictionary dictionaryWithDictionary:@{kCategories: [NSArray arrayWithArray:objectValue]}];

    // force content change observing
    [self setContent:nil];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self setContent:content];
        // force the insertion point after the added token
        [tokenField.window makeFirstResponder:tokenField];
        NSText *fieldEditor = [tokenField currentEditor];
        [fieldEditor setSelectedRange:NSMakeRange([[fieldEditor string] length], 0)];
        //    [tokenField.window makeFirstResponder:nil];
        
        if (self.addCategoryPopoverItems.count > 0) {
            // other items ask to be added, show the popover again
            [self showAddCategoryPopover];
        } else {
            // kill our add category view controller
            self.addCategoryPopoverViewController.delegate = nil;
            self.addCategoryPopoverViewController = nil;
        }
    });

//    [tokenField setObjectValue:[NSArray arrayWithArray:objectValue]];
    
    
}

#pragma mark - Actions

- (IBAction)tagsAction:(id)sender {
    
    if (!self.editingBegun) {
//        NSLog(@"Ignore action, editing not yet begun");
        return;
    }
   
    if (self.addCategoryPopoverViewController) {
//        NSLog(@"Ignore action while popover is alive");
        return;
    }
    
//    NSEvent *event = [NSApp currentEvent];
//    
//    if (event.type == NSLeftMouseDown || event.type == NSRightMouseDown) {
//        NSPoint clickPoint = event.locationInWindow;
//        NSRect senderFrameInWindow = [sender convertRect:[sender frame] toView:nil];
//        if (NSPointInRect(clickPoint, senderFrameInWindow)) {
//            NSLog(@"Ignore click action");
//            return;
//        }
//    }
     
//    NSLog(@"Tags action: %@", self.content);
    
    // reset the editing flag
    self.editingBegun = NO;
    
    // get our current content
    NSArray *categoryTokens = [self.content valueForKey:kCategories];
    
    // compare it to our stored array value
    BOOL valueUnchanged = [categoryTokens isEqualToArray:self.initialObjectValue];
    
    if (valueUnchanged) {
//        NSLog(@"Ignore action, value unchanged");
        return;
    }
    
    // clear the stored array value
    self.initialObjectValue = nil;
    
    // build a set with the current tags
    NSMutableSet *categoriesSet = [NSMutableSet setWithCapacity:categoryTokens.count];
    for (id token in categoryTokens) {
        
        if ([token isKindOfClass:[NPCategoryToken class]] ) {
            
            NPCategoryToken *categoryToken = token;
            
            NPCategory *category = [self categoryFromToken:categoryToken];
            if (category) {
                [categoriesSet addObject:category];
            }

        }
        
    }
    
    // set undo name for the action
    [[self tagsManagedObjectContext].undoManager setActionName:NSLocalizedString(@"Set Tags", @"Set Tags Undo")];

    // update here the core data
    [self.noteItem setCategories:categoriesSet];
    
    for (NPNote *note in self.notesController.selectedObjects) {
        
//        NSSet *noteCategoriesSet = [NSSet setWithSet:note.categories];
//        
//        if (![categoriesSet isEqualToSet:noteCategoriesSet]) {
    
        [note setCategories:categoriesSet];
   
//        }
        
    }

}

- (IBAction)removeTag:(id)sender
{
    
    // get the token dictionary in the represented object
    NSDictionary *tokenDictionary = [sender representedObject];
    
    // get the token field
    NSTokenField *tokenField = tokenDictionary[@"tokenField"];
    // get the category token
    NPCategoryToken *categoryToken = tokenDictionary[@"categoryToken"];
    
    // check if the item is already in our content
    NSMutableArray *tokenCategories = [NSMutableArray arrayWithArray:[self.content valueForKey:kCategories]];
    NSUInteger objectIndex = [tokenCategories indexOfObject:categoryToken];
    
    if (objectIndex != NSNotFound) {
        // set our content and trigger the token field binding
        [tokenCategories removeObjectAtIndex:objectIndex];
        id content = [NSMutableDictionary dictionaryWithDictionary:@{kCategories: [NSArray arrayWithArray:tokenCategories]}];
        // force content change observing
        [self setContent:nil];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self setContent:content];
        });

        // make sure the action will be noticed
        self.editingBegun = YES;
        // trigger action right now
        [self tagsAction:self];
        
    } else {
        // just update the token field
        NSArray *objectValue = [tokenField objectValue];
        
        objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", categoryToken]];
        
        [tokenField setObjectValue:objectValue];
        
    }
    
}

@end
