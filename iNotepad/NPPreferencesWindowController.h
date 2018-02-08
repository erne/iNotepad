//
//  NPPreferencesWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"
#import "NPRolloverButton.h"

#ifdef XSTORE_LITE

#import "NPStoreKitManager.h"
#import "SKProduct+Additions.h"
/*!
 NSWindowController subclass to handle a preferences window.
 */
@interface NPPreferencesWindowController : NSWindowController <NSWindowDelegate, NPStoreKitManagerRequestDelegate, NPStoreKitManagerTransactionDelegate, NPRolloverButtonDelegate>

#else

/*!
 NSWindowController subclass to handle a preferences window.
 */
@interface NPPreferencesWindowController : NSWindowController <NSWindowDelegate>

#endif // XSTORE_LITE

//@interface NPPreferencesWindowController : NSWindowController <NPStoreKitManagerDelegate>

/*!
 An object conforming to the NPWindowControllerDelegate protocol.
 */
@property (weak) id<NPWindowControllerDelegate> delegate;

/*!
 Hook to the box containing the current pane with controls.
 */
@property (weak) IBOutlet NSBox *contentBox;

/*!
 Hook to the view containing the General Prefs pane controls.
 */
@property (strong) IBOutlet NSView *generalPane;

/*!
 Hook to the view containing the Updates Prefs pane controls.
 */
@property (strong) IBOutlet NSView *updatesPane;

/*!
 Hook to the view containing the Registration Prefs pane controls.
 */
@property (strong) IBOutlet NSView *registrationPane;

/*!
 Hook to the view containing the In App Purchase pane controls.
 */
@property (strong) IBOutlet NSView *appStorePane;

/*!
 Hook to the view displaying the font to be used as default on any new note.
 */
@property (weak) IBOutlet NSTextField *defaultFontText;

/*!
 Hook to the color well used to set default font color.
 */
@property (weak) IBOutlet NSColorWell *defaultFontColorWell;

/*!
 Hook to the popup used to set ruler units.
 */
@property (weak) IBOutlet NSPopUpButton *unitsPopup;

/*!
 Hook to the popup used to set the preferred file format for export.
 */
@property (weak) IBOutlet NSPopUpButton *formatsPopup;

/*!
 Public method to select a toolbar item having the passed identifier.
 @param paneIdentifier
 A string to identify which toobar item must be selected, will default to first item if no matching identifier is found.
 */
- (void)selectPane:(NSString *)paneIdentifier;

// updates pane

@property (strong, nonatomic) NSAttributedString *updateDetails;

// registration pane

/*!
 Hook to the field where the user name is typed.
 */
@property (weak) IBOutlet NSTextField *nameTextField;

/*!
 Hook to the field where the registration code is typed.
 */
@property (weak) IBOutlet NSTextField *codeTextField;

/*!
 Hook to the field where the price is displayed.
 */
@property (weak) IBOutlet NSTextField *priceTag;

///*!
// Hook to the label used to display status of IAP requests.
// */
//@property (weak) IBOutlet NSTextField *requestStatusLabel;

///*!
// Hook to the button used to register or unregister the app.
// */
//@property (weak) IBOutlet NSButton *registrationButton;

/*!
 Action method to handle the selection of a different preferences panel.
 */
- (IBAction)panelSelected:(id)sender;

/*!
 Action method to handle the toggling of the font panel.
 */
- (IBAction)fontsPanelAction:(id)sender;

/*!
 Action method to handle changes in the default font color well.
 */
- (IBAction)fontColorAction:(id)sender;

/*!
 Action method to handle changes in the ruler units popup.
 */
- (IBAction)unitsPopupAction:(id)sender;

// registration pane methods

- (NSString *)appName;

/*!
 Property observed by the registration tab pane to set the tab index.
 */
@property (readwrite) NSUInteger registrationTabIndex;

/*!
 Property observed by the registration pane to set the register button availability.
 */
@property (readonly) BOOL registrationButtonEnabled;

/*!
 Property observed by the registration pane to set the register button title.
 */
@property (readonly) NSString *registrationButtonTitle;

/*!
 Property observed by the registration pane to set the register button title.
 */
@property (readonly) NSString *registrationButtonTip;

/*!
 Property observed by the registration pane to set the animation of the activity indicator.
 */
@property (readonly) BOOL animateActivity;

@property (readwrite) NSString *purchaseButtonLabel;

@property (readwrite) NSString *userNameLabel;

/*!
 Property observed by the registration pane to set the transaction status.
 */
@property (readwrite) NSString *transactionStatusLabelText;

/*!
 Property observed by the registration pane to set the transaction status.
 */
@property (readwrite) NSString *transactionResultLabelText;

///*!
// Property observed by the registration pane to set the name for the product.
// */
//@property (readonly) NSString *productName;
//
///*!
// Property observed by the registration pane to set the price for the product.
// */
//@property (readonly) NSNumber *productPrice;

/*!
 Action method to open the Apimac Store Web page in the default browser.
 */
- (IBAction)buy:(id)sender;

#ifndef XSTORE_LITE
// dummy product var to silence binding warning
@property (strong) NSDictionary *product;
#endif  // !XSTORE_LITE

#ifndef XSTORE

/*!
 Action method to register/unregister the app.
 */
- (IBAction)toggleCool:(id)sender;

// updates pane methods

//- (IBAction)checkVersion:(id)sender;

#elif defined XSTORE_LITE

@property (strong, nonatomic) SKProduct *product;

/*!
 Action method to restore the app purchases.
 */
- (IBAction)restorePurchase:(id)sender;

#endif // !XSTORE

@end
