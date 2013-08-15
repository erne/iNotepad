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

// Token properties
@property (nonatomic) BOOL editing;
@property (strong, nonatomic) NSTextField *editedField;


@end

@implementation NPTableManagedObjectsArrayController

//- (void)dealloc
//{
//
//    self.tableView.delegate = nil;
//
//}

- (void)awakeFromNib
{
    
    @synchronized(self) {
        
        if (!_awaken) {
            
            [super awakeFromNib];

            _awaken = YES;
            
            // set up tab behaviour
            self.tableView.disableTabEditing = YES;
            
        } else {
            
            [super awakeFromNib];

        }
        
    }
    
}

//- (void)rearrangeObjects
//{
//
//    [super rearrangeObjects];
//    
//    if (self.editing) {
//        
//        self.editing = NO;
//
////        [self.editedField textDidEndEditing:nil];
//        
////        double delayInSeconds = .1;
////        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
////        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
////            [self.tableView.window makeFirstResponder:self.tableView];
////        });
//        
//        //        [self.window performSelector:@selector(makeFirstResponder:) withObject:self.editedView afterDelay:.1];
//        
//    }
//
//}

- (BOOL)selectObjects:(NSArray *)objects scrollingToSelection:(BOOL)scrollToSelection
{

    BOOL objectsAvailable = [self containsObjects:objects];
    
    if (objectsAvailable) {
        // controller may abort the selection change
        objectsAvailable = [self setSelectedObjects:objects];
    }
 
    if (objectsAvailable && scrollToSelection) {
        // caller wants the selection to be visible in table
        [self.tableView scrollRowToVisible:self.tableView.selectedRow];
    }

    return objectsAvailable;
    
}

- (BOOL)containsObjects:(NSArray *)objects
{
    
    return [self.arrangedObjects containsObjects:objects];
    
}

#pragma mark - Tableview delegate

// NPTableview delegate methods
- (void)deleteSelection
{
    
    if (![self canRemove]) {
        
        NSBeep();
        
    } else {
        
        [self remove:self];

    }

}

#pragma mark - Text Field delegate

- (void)controlTextDidBeginEditing:(NSNotification *)aNotification
{
    
    NSLog(@"editor begun %@", aNotification.userInfo);
    
    NPMainWindow *window = (NPMainWindow *)self.tableView.window;
    window.editingTableView = self.tableView;
    
//    self.editing = YES;
//    
//    id object = aNotification.object;
////    NSView *aView = [object superview];
////    while (aView && ![aView isKindOfClass:[NSTextField class]]) {
////        aView = [aView superview];
////    }
//    
//    self.editedField = (NSTextField *)object;
    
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
    
    [self deleteSelection];
    
}

@end
