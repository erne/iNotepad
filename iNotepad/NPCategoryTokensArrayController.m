//
//  NPCategoryTokensArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoryTokensArrayController.h"
#import "NPCategoryToken.h"
#import "NPNotesArrayController.h"
#import "NPCategoriesArrayController.h"

@interface NPCategoryTokensArrayController ()

- (NPCategoriesArrayController *)categoriesController;

/*!
 The popover controller to handle category creation from the tags token field.
 */
@property (strong, nonatomic) NPAddCategoryPopoverViewController *addCategoryPopoverViewController;

@property (strong, nonatomic) NPCategory *tokenMenuCategory;

@property (strong, nonatomic) NSMenu *tokenMenu;

@end

static void* const KVO_CONTEXT_NOTE_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTE_SELECTION_CHANGED";


@implementation NPCategoryTokensArrayController

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    //    [self setFilterPredicate:[NSPredicate predicateWithFormat:@"isPlainCategory = TRUE"]];
    
    self.tokenMenu = [[NSMenu alloc] init];
    NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Select Tag", @"Select Tag")
                                                      action:@selector(selectTag:)
                                               keyEquivalent:@""];
    
    [self.tokenMenu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Tag…", @"Edit Tag…")
                                          action:@selector(editTag:)
                                   keyEquivalent:@""];
    
    [self.tokenMenu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Remove Tag", @"Remove Tag")
                                          action:@selector(removeTag:)
                                   keyEquivalent:@""];
    
    [self.tokenMenu addItem:menuItem];
    
    
    [self.notesController addObserver:self
                           forKeyPath:@"selection"
                              options:NSKeyValueObservingOptionNew
                              context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
}

- (void)dealloc
{
    
    [self.notesController removeObserver:self
                              forKeyPath:@"selection"
                                 context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTE_SELECTION_CHANGED) {
        
        id content = nil;
        
        NSUInteger selectedCount = self.notesController.selectionIndexes.count;
        
        if (selectedCount > 0) {
            
            NSArray *categories;
            
            if (selectedCount > 1) {
                
                // get all linked categories (@distinctUnionOfSets is supposed to return a NSSet, but returns an array instead)
                categories = [self.notesController.selection valueForKeyPath:
                              @"@distinctUnionOfSets.categories"];
                
            } else if (selectedCount == 1) {
                
                categories = [[self.notesController.selection valueForKey:@"categories"] allObjects];
                
            }
            
            categories = [categories filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"isPlainCategory == TRUE"]];
            NSArray *categoryNames = [categories valueForKey:@"categoryName"];
            
            
            
            content = [NSMutableDictionary dictionaryWithDictionary:@{@"categories": categoryNames}];
            
        }
        
        [self setContent:content];
        
    }
    
}

#pragma mark - Utility methods

- (NSArrayController *)categoriesController
{
    
    return self.notesController.categoriesController;
    
}

#pragma mark - Token Field delegate

- (NSString *)tokenField:(NSTokenField *)tokenField displayStringForRepresentedObject:(id)representedObject
{
    
    // get category names
    NSArray *selectedCategoriesNames = [self.categoriesController.selectedObjects valueForKey:@"categoryName"];
    
    if ([selectedCategoriesNames containsObject:representedObject]) {
        
        // category with this name is selected, mark it
        NSString *mark = @"◆ ";
        return [NSString stringWithFormat:@"%@%@", mark, representedObject];
        
    }
    
    // reutrn the name unchanged
    return representedObject;
    
}

- (NSArray *)tokenField:(NSTokenField *)tokenField
completionsForSubstring:(NSString *)substring
           indexOfToken:(NSInteger)tokenIndex
    indexOfSelectedItem:(NSInteger *)selectedIndex
{
    
    NSArray *objects = [self.categoriesController plainCategories];
    
    objects = [objects filteredArrayUsingPredicate:
               [NSPredicate predicateWithFormat:@"categoryName BEGINSWITH[cd] %@", substring]];
    
    return [objects valueForKey:@"categoryName"];
    
}

- (NSString *)tokenField:(NSTokenField *)tokenField editingStringForRepresentedObject:(id)representedObject
{
    
    // disable token editing
    return nil;
    
}

- (id)tokenField:(NSTokenField *)tokenField representedObjectForEditingString:(NSString *)editingString
{
    
    id representedObject = nil;
    
    NPCategoriesArrayController *categoriesController = self.categoriesController;
    
    NSArray *objects = [categoriesController plainCategories];
    
    objects = [categoriesController.arrangedObjects filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", editingString]];
    
    // get first matching item, does not handle duplicate category names
    representedObject = [objects.firstObject categoryName];
    
    if (!representedObject) {
        
        // make changes here go unnoticed
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager disableUndoRegistration];
        
        if (!self.addCategoryPopoverViewController) {
            self.addCategoryPopoverViewController = [[NPAddCategoryPopoverViewController alloc] init];
            self.addCategoryPopoverViewController.delegate = self;
        }
        
        if (![self.addCategoryPopoverViewController popoverVisible]) {
            
            // delay action until the new token has been created
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                NSRect tokenFrame = tokenField.bounds;
                BOOL getTokenGeometry = [tokenField isFirstResponder];
                BOOL addDelay = NO;
                
                // try to make sure the token field is the first responder since we need its field editor to get the token geometry
                if (!getTokenGeometry) {
                    if ([tokenField.window makeFirstResponder:tokenField]) {
                        getTokenGeometry = YES;
                        addDelay = YES;
                    };
                }
                
                if (getTokenGeometry) {
                    
                    NSTextView *tokenEditor = (NSTextView *)[tokenField currentEditor];
                    NSUInteger tokenIndex = [tokenField.objectValue indexOfObject:editingString];
                    NSRange tokenRange = NSMakeRange(tokenIndex, 1);
                    tokenFrame = [[tokenEditor layoutManager] boundingRectForGlyphRange:tokenRange
                                                                        inTextContainer:tokenEditor.textContainer];
                    
                }
                
                if (addDelay){
                    
                    // delay further the popover
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        
                        //                        [tokenField bind:NSValueBinding toObject:bindingInfo[NSObservedObjectKey] withKeyPath:bindingInfo[NSObservedKeyPathKey] options:bindingInfo[NSOptionsKey]];
                        
                        [self.addCategoryPopoverViewController showPopoverForCategoryDictionary:@{@"categoryName": editingString}
                                                                                       fromView:tokenField
                                                                                        inFrame:tokenFrame
                                                                                    contextInfo:@{@"tokenField": tokenField}];
                        
                    });
                    
                } else {
                    
                    [self.addCategoryPopoverViewController showPopoverForCategoryDictionary:@{@"categoryName": editingString}
                                                                                   fromView:tokenField
                                                                                    inFrame:tokenFrame
                                                                                contextInfo:@{@"tokenField": tokenField}];
                }
                
            });
            
        }
        
    }
    
    return representedObject;
    
}

- (BOOL)tokenField:(NSTokenField *)tokenField hasMenuForRepresentedObject:(id)representedObject
{
    
    NSArray *categories = self.categoriesController.arrangedObjects;
    categories = [categories filteredArrayUsingPredicate:
                  [NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", representedObject]];
    self.tokenMenuCategory = [categories firstObject];
    
    return (self.tokenMenuCategory != nil);
    
}

- (NSMenu *)tokenField:(NSTokenField *)tokenField menuForRepresentedObject:(id)representedObject
{
    
    NSArray *objects = [self.categoriesController.arrangedObjects filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"categoryName LIKE[cd] %@", representedObject]];
    
    if (objects.count > 0) {
        representedObject = objects[0];
    }
    
    for (NSMenuItem *menuItem in [self.tokenMenu itemArray]) {
        menuItem.representedObject = representedObject;
    }
    
    NSMenu *menu = [[NSMenu alloc] init];
    NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Select Tag", @"Select Tag")
                                                      action:@selector(selectTag:)
                                               keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Edit Tag…", @"Edit Tag…")
                                          action:@selector(editTag:)
                                   keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];
    
    menuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Remove Tag", @"Remove Tag")
                                          action:@selector(removeTag:)
                                   keyEquivalent:@""];
    menuItem.representedObject = representedObject;
    
    [menu addItem:menuItem];
    
    return menu;
    
}

#pragma mark - AddCategoryPopover View delegate

- (void)addCategoryPopoverViewControllerDidClose:(NPAddCategoryPopoverViewController *)controller
                                     contextInfo:(NSDictionary *)contextInfo
{
    
    NSTokenField *tokenField = contextInfo[@"tokenField"];
    NSArray *objectValue = [tokenField objectValue];
    
    if (controller.canceled) {
        
        objectValue = [objectValue filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", controller.categoryDictionary[@"categoryName"]]];
        
        // first assign the tokens array
        [tokenField setObjectValue:objectValue];
        
        // re-enable here undo registration
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
        
        
    } else {
        
        // re-enable here undo registration
        [self.managedObjectContext processPendingChanges];
        [self.managedObjectContext.undoManager enableUndoRegistration];
        
        // set undo name for the action
        [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Category", @"Add Category Undo")];
        
        NPCategory *category = [self.categoriesController newCategoryWithName:controller.categoryDictionary[@"categoryName"]];
        
        // binding does not triggers when setting the object value of the token field
        // workaround to set the binding manually here:
        // -- disabled -- using observation in note window controller instead
        //        NSDictionary *bindingInfo = [tokenField infoForBinding:NSValueBinding];
        //        id observedObject = bindingInfo[NSObservedObjectKey];
        //        NSString *key = [bindingInfo[NSObservedKeyPathKey] stringByDeletingPathExtension];
        //
        //        NPNote *note = [observedObject valueForKey:key];
        //
        //        [category addNotesObject:note];
        
        //        objectValue = [objectValue arrayByAddingObject:category];
        //
        //        // then assign the tokens array
        //        [tokenField setObjectValue:objectValue];
        
    }
    
    // force the insertion point after the added token
    [tokenField.window makeFirstResponder:tokenField];
	NSText *fieldEditor = [tokenField currentEditor];
	[fieldEditor setSelectedRange:NSMakeRange([[fieldEditor string] length], 0)];
    //    [tokenField.window makeFirstResponder:nil];
    
    // kill our add category view controller
    self.addCategoryPopoverViewController = nil;
    
}

#pragma mark - Actions

- (IBAction)tagsAction:(id)sender {
    
    NSLog(@"Tags action: %@", self.content);
    
    NSEvent *event = [NSApp currentEvent];
    
    if (event.type == NSLeftMouseDown || event.type == NSRightMouseDown) {
        NSPoint clickPoint = event.locationInWindow;
        NSRect senderFrameInWindow = [sender convertRect:[sender frame] toView:nil];
        if (NSPointInRect(clickPoint, senderFrameInWindow)) {
            NSLog(@"Ignore click action");
        }
    }
    
}


@end
