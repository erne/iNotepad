//
//  NPImagePanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <Quartz/Quartz.h>

@class NPDocument;

@interface NPImagePanelController : NSWindowController 

//+ (NPImagePanelController *)sharedImagePanelController;

@property (weak) IBOutlet IKImageView *imageView;

//@property NPDocument *currentDocument;
@property (strong, nonatomic) NSImage *image;

- (IBAction)cancelAction:(id)sender;
- (IBAction)okAction:(id)sender;
//- (IBAction)cropAction:(id)sender;

@end
