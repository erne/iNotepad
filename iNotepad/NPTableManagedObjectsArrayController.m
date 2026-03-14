//
//  NPTableManagedObjectsArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 23-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableManagedObjectsArrayController.h"
#import "NPMainWindow.h"

@interface NPTableManagedObjectsArrayController ()

- (void)deleteRow:(NSInteger)row;

@end

@implementation NPTableManagedObjectsArrayController
NSString * const kDropOperation = @"DropOperation";
NSString * const kDropExternal = @"DropExternal";
NSString * const kDropCount = @"DropCount";

- (void)awakeFromNib
{
    
    // be sure to call super
    [super awakeFromNib];

    @synchronized(self) {
        
        if (!_awaken) {

            // set awaken flag
            _awaken = YES;
            
            // set up tab behaviour
            self.tableView.disableTabEditing = YES;
            
        }
        
    }
    
}

- (void)dealloc
{
    self.tableView = nil;
}

- (BOOL)isTableEditing
{
    
    // get the first responder
    id firstResponder = [[self.tableView window] firstResponder];
    // check its class
    if ([firstResponder isKindOfClass:[NSView class]]) {
        // it's a view, check if it's contained in a row of our tableView
        NSInteger row = [self.tableView rowForView:firstResponder];
        // returns YES if a row was found
        return [self indexValid:row];
    }

    return NO;
	
}

- (BOOL)endEditing
{
	
	if ([self isTableEditing]) {
        // user is editing a row in our tableView, end it by making the tableView the first responder
		return [[self.tableView window] makeFirstResponder:self.tableView];
	}
    
	return YES;
	
}

- (BOOL)selectRow:(NSUInteger)row
{
	
    // no-op if the passed row is already selected
    if (self.selectionIndex == row) {
        return YES;
    }
    
    // make sure we got a valid row
    if ([self.arrangedObjects indexValid:row]) {
        // make sure we actually can set the new selection, maybe some editing in progress could prevent it
        if ([self setSelectionIndex:row]) {
            // scroll our table to show the selected row
            [self.tableView scrollRowToVisible:row];
            return YES;
        }
    }
    
    return NO;
    
}

- (BOOL)canEdit
{

    // ask the delegate
    if ([self.delegate respondsToSelector:@selector(tableArrayController:canEditObject:)]) {
        return [self.delegate tableArrayController:self
                                     canEditObject:self.selection];
    }

    return YES;
    
}

- (void)editRow:(NSUInteger)row
{
	
    // we want make sure to edit the selected row
    if ([self selectRow:row] &&
        [self canEdit]) {
        [self.tableView editColumn:0 row:row withEvent:nil select:YES];
    }
	
}

- (void)deleteRow:(NSInteger)row
{
    
    if (![self canRemove]) {
        // complain with a beep
        NSBeep();
        
    } else {
        
        if ([self.arrangedObjects indexValid:row]) {
            // valid index
            
            // ask the delegate
            if ([self.delegate respondsToSelector:@selector(tableArrayController:canDeleteObjects:)]) {
                if (![self.delegate tableArrayController:self
                                        canDeleteObjects:@[self.arrangedObjects[row]]]) {
                    // the delegate denied the operation
                    return;
                }
            }
            
            // remove the object associated with it
            [self removeObjectAtArrangedObjectIndex:row];
            
        }
    }
}

- (BOOL)selectObjects:(NSArray *)objects scrollingToSelection:(BOOL)scrollToSelection
{

    BOOL objectsAvailable = [self containsObjects:objects];
    
    if (objectsAvailable) {
        // controller may abort the selection change
        objectsAvailable = [self setSelectedObjects:objects];
    }
 
    if (objectsAvailable && scrollToSelection) {
        // caller wants the selection to be visible in table
        [self scrollToSelection];
    }

    return objectsAvailable;
    
}

- (void)scrollToSelection
{
    
    [self.tableView scrollRowToVisible:self.tableView.selectedRow];
    
}

- (BOOL)containsObjects:(NSArray *)objects
{
    
    return [self.arrangedObjects containsObjects:objects];
    
}

- (NSInteger)clickedRow
{
	
	return [self.tableView clickedRow];
	
}

- (void)toggleVisibilityColumnWithIdentifier:(NSString *)identifer
{
    
	NSTableColumn *tableColumn = [self.tableView tableColumnWithIdentifier:identifer];
	if (tableColumn) {
        // toggle visible state
		[tableColumn setHidden:![tableColumn isHidden]];
	}
	
}

- (BOOL)isVisibleColumnWithIdentifier:(NSString *)identifer
{
    
	NSTableColumn *tableColumn = [self.tableView tableColumnWithIdentifier:identifer];
	if (tableColumn) {
        // get visible state by inverting the hidden value
		return ![tableColumn isHidden];
	}
	
	return NO;
	
}

- (void)setVisibleColumn:(BOOL)value withIdentifier:(NSString *)identifer
{
	NSTableColumn *tableColumn = [self.tableView tableColumnWithIdentifier:identifer];
	if (tableColumn && [tableColumn isHidden] == value) {
        // set visible state by inverting value and setting the hidden state
		[tableColumn setHidden:!value];
	}	
	
}

- (NSScrollView *)tableScrollView
{
	
	// 1st parent is a clip view, 2nd is the ScrollView
	NSView *aView = [self.tableView superview];
	while (aView && ![aView isKindOfClass:[NSScrollView class]]) {
		aView = [aView superview];
	}
	
	if (!aView) {
		// something wrong, parent scrollview not found
		return nil;
	}
	
	// ok, we got a Scrollview. Let's play with it
	return (NSScrollView *)aView;
	
}

#pragma mark - Tableview delegate

// NPTableview delegate methods

- (NSArray<NSTableViewRowAction *> *)tableView:(NSTableView *)tableView
                              rowActionsForRow:(NSInteger)row
                                          edge:(NSTableRowActionEdge)edge
{
    if (edge == NSTableRowActionEdgeTrailing
        && !tableView.enclosingScrollView.hasHorizontalScroller) {
        
        NSTableViewRowAction *deleteAction = [NSTableViewRowAction rowActionWithStyle:NSTableViewRowActionStyleDestructive
                                                                                title:NSLocalizedString(@"Delete", @"Delete")
                                                                              handler:^(NSTableViewRowAction *action, NSInteger row) {
            
            [self deleteRow:row];
        }];
        deleteAction.image = [NSImage imageNamed:@"Delete_Template"];
        
        return @[deleteAction];
        
    }
    
    return @[];
    
}

- (void)deleteSelectionInTableView:(NPTableView *)tableView
{
    
    [self deleteSelection:tableView];

}

#pragma mark - Text Field delegate

- (void)controlTextDidBeginEditing:(NSNotification *)aNotification
{
    
    // We're the delegate of a view based tableview's text field cell
    // when edit begins we store our tablebiew into a variable in our custom window
    // then when the window's makeFirstResponder is called with that window as argument
    // it checks if it has a tableview stored in the editingTableView variable
    // and set it as firstResponder.
    // This is due to core data removing the focus from binded tableview values after updating
    
//    NSLog(@"editor begun %@", aNotification.userInfo);
    
    // since we can also be the delegate of a tokenField and God knows what else, make sure the notification comes from the tableview
    if ([[[[aNotification.object superview] superview] superview] isEqualTo: self.tableView]) {
        
        NPMainWindow *window = (NPMainWindow *)self.tableView.window;
        window.editingObject = self.tableView;
        
    }
    
}

//// PLAIN BROKEN FOR VIEW BASED TABLEVIEWS
//- (void)controlTextDidEndEditing:(NSNotification *)obj
//{
//    
//    NSLog(@"editor ended %@", obj);
//    
//}

#pragma mark - Actions

- (IBAction)deleteSelection:(id)sender
{
    
    if (![self canRemove]) {
        // complain with a beep
        NSBeep();
        
    } else {
        
        // ask the delegate
        if ([self.delegate respondsToSelector:@selector(tableArrayController:canDeleteObjects:)]) {
            if (![self.delegate tableArrayController:self
                                    canDeleteObjects:self.selectedObjects]) {
                // the delegate denied the operation
                return;
            }
        }

        // let's super do the job
        [self remove:self];
        
    }
    
}

- (IBAction)deleteClicked:(id)sender
{
    
    // get the clicked row
    NSInteger clickedRow = [self clickedRow];
    [self deleteRow:clickedRow];
    
//    if (![self canRemove]) {
//        // complain with a beep
//        NSBeep();
//
//    } else {
//        // get the clicked row
//        NSInteger clickedRow = [self clickedRow];
//
//        if ([self.arrangedObjects indexValid:clickedRow]) {
//            // valid index
//
//            // ask the delegate
//            if ([self.delegate respondsToSelector:@selector(tableArrayController:canDeleteObjects:)]) {
//                if (![self.delegate tableArrayController:self
//                                        canDeleteObjects:@[self.arrangedObjects[clickedRow]]]) {
//                    // the delegate denied the operation
//                    return;
//                }
//            }
//
//            // remove the object associated with it
//            [self removeObjectAtArrangedObjectIndex:clickedRow];
//
//        }
//
//    }
    
}

@end
