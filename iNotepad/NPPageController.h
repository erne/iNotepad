//
//  NPPageController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 Protocol for a NSPageControllerDelegate delegate.
 */
@protocol NPPageControllerDelegate <NSPageControllerDelegate>

@optional
/*!
 Optional delegate method to ask if a given item is still available.
 */
- (BOOL)itemAvailable:(id)item;

/*!
 Optional delegate method to ask for the title of a given item.
 */
- (NSString *)itemTitle:(id)item;

@end

/*!
 NSPageController subclass to handle swiping notes navigation. Conforms to the NSMenuDelegate protocol to handle a navigation menu and to the NSUserInterfaceValidations to handle navigation buttons.
 */
@interface NPPageController : NSPageController <NSMenuDelegate, NSUserInterfaceValidations>

/*!
 An object conforming to the NPPageControllerDelegate protocol.
 */
@property (weak) id<NPPageControllerDelegate> delegate;

// public methods
/*!
 Returns the object currently selected in the page controller.
 */
- (id)selectedItem;

/*!
 Returns YES if the page controller selected index is greater than 0.
 */
- (BOOL)canSelectPrevious;

/*!
 Returns YES if the page controller selected index is lower than the number of its objects minus 1.
 */
- (BOOL)canSelectNext;

/*!
 Creates a navigation menu for the passed toolbar item. This implementation assumes an NSSegmented control to be passed.
 */
- (void)setUpMenuForItem:(NSToolbarItem *)toolItem;

/*!
 Method to delete all the items managed by the page controller. This implementation will keep the current selected item, if any.
 */
- (void)clearHistory:(id)sender;

// interface handlers
/*!
 Returns how many items are to be shown in the history menu. This implementation adds 2 to the count of the objects managed by the page controller, one for a separator and another for the Clear menu item.
 */
- (NSInteger)numberOfItemsInHistoryMenu:(NSMenu *)menu;

/*!
 Builds an appropriate history menu using the passed menu item as root.
 */
- (void)buildMenu:(NSMenu *)menu;

- (void)setUnderpageVibrancyState:(NSVisualEffectState)state;

/*!
 *The navigation action will rely on proper tag of the sender.
 *
 * -3 = do nothing
 *
 * -2 = back
 *
 * -1 = forward
 *
 * >=0 = index
 */
- (IBAction)navigate:(id)sender;

@end
