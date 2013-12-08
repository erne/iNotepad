//
//  NPPreferencesWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWindowControllerDelegate.h"

//// setup some public constants to be used across the app
//extern NSString * const kRulerUnitsKey;
//extern NSString * const kRulerUnitsChangeNotification;
//extern NSString * const kDefaultFontKey;
//extern NSString * const kDefaultFontColorKey;
//extern NSString * const kDefaultFontChangeNotification;
//extern NSString * const kSelectedPaneKey;
//extern NSString * const kExportFileTypeKey;
//extern NSString * const kExportFileEncodingKey;
//extern NSString * const kExportAddExtensionKey;


@interface NPPreferencesWindowController : NSWindowController

@property (weak) id<NPWindowControllerDelegate> delegate;

@property (weak) IBOutlet NSBox *contentBox;

@property (strong) IBOutlet NSView *generalPane;
@property (weak) IBOutlet NSTextField *defaultFontText;
@property (weak) IBOutlet NSColorWell *defaultFontColorWell;
@property (weak) IBOutlet NSPopUpButton *unitsPopup;
@property (weak) IBOutlet NSPopUpButton *formatsPopup;

@property (strong, nonatomic) NSArray *unitsArray;
@property (strong, nonatomic) NSArray *fontsArray;
@property (strong, nonatomic) NSArray *fontSizesArray;
@property (strong, nonatomic) NSArray *formatsArray;

- (IBAction)panelSelected:(id)sender;

- (IBAction)fontsPanelAction:(id)sender;
- (IBAction)fontColorAction:(id)sender;
- (IBAction)unitsPopupAction:(id)sender;
@end
