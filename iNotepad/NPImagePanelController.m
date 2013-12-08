//
//  NPImagePanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPImagePanelController.h"
#import "NPDocument.h"

@interface NPImagePanelController ()

@end

@implementation NPImagePanelController

- (NSString *)windowNibName
{
    
    return @"NPImagePanel";
    
}

//+ (NPImagePanelController *)sharedImagePanelController
//{
//    
//    static NPImagePanelController *_sharedImagePanelController;
//    
//    static dispatch_once_t onceToken;
//    dispatch_once(&onceToken, ^{
//        _sharedImagePanelController = [[[self class] alloc] init];
//        _sharedImagePanelController.currentDocument = [[NSDocumentController sharedDocumentController] currentDocument];
//        
//        // watch for document switches
//        NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
//        
//        [notificationCenter addObserver:_sharedImagePanelController
//                               selector:@selector(documentActivateNotification:)
//                                   name:NPDocumentActivateNotification
//                                 object:nil];
//        
//        [notificationCenter addObserver:_sharedImagePanelController
//                               selector:@selector(documentDeactivateNotification:)
//                                   name:NPDocumentDeactivateNotification
//                                 object:nil];
//        
//    });
//    
//    return _sharedImagePanelController;
//        
//}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    double delayInSeconds = .1;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        
        CGImageRef imageRef = [self.image CGImageForProposedRect:NULL
                                                    context:[NSGraphicsContext currentContext]
                                                      hints:nil];
                
        [self.imageView setImage:imageRef
                 imageProperties:@{(id)kCGImageSourceShouldCache : (id)kCFBooleanTrue}];
        
        CGImageRelease(imageRef);
        
        self.imageView.currentToolMode = IKToolModeSelect;
        
        NSRect windowRect = self.window.frame;
        NSRect bounds = self.imageView.bounds;
        
        CGFloat verticalMargin = windowRect.size.height - bounds.size.height;
        
        NSSize size = self.image.size;
        size.height += verticalMargin + 1;
        windowRect.size = size;
        
        [self.window setFrame:windowRect display:NO];

        size.height -= 1;
        windowRect.size = size;

        [self.window setFrame:windowRect display:YES];

    });

}

- (IBAction)cancelAction:(id)sender {
    
//    if (self.editPanel) {
//        [self.editPanel orderOut:sender];
//    }
  
    [NSApp endSheet:self.window returnCode:NSRunAbortedResponse];
    
//    [self close];
//    [NSApp abortModal];
    
}

- (IBAction)okAction:(id)sender {
    
    CGImageRef imageRef = self.imageView.image;
//    NSSize oldSize = self.image.size;
//    NSSize sourceSize = NSMakeSize(CGImageGetWidth(imageRef), CGImageGetHeight(imageRef));
//    CGFloat ratio = fmin((oldSize.width / sourceSize.width), (oldSize.height / sourceSize.height)) ;
//    NSSize size = NSMakeSize(sourceSize.width*ratio, sourceSize.height*ratio);
//    NSImage *image = [[NSImage alloc] initWithCGImage:imageRef size:size];
//    NSData *data = image.TIFFRepresentation;
//
//    NSFileWrapper *fileWrapper = [[NSFileWrapper alloc] initRegularFileWithContents:data];
//    
//    NSURL *desktopURL = [[NSFileManager defaultManager] URLForDirectory:NSApplicationSupportDirectory
//                                                               inDomain:NSUserDomainMask
//                                                      appropriateForURL:nil
//                                                                 create:NO
//                                                                  error:NULL];
//    
//    NSTextAttachment *attachment = self.attachmentCell.attachment;
//    fileWrapper.preferredFilename = attachment.fileWrapper.preferredFilename;
//    
//    NSError *error;
//    NSURL *fileURL = [NSURL fileURLWithPath:[desktopURL.path
//                                             stringByAppendingPathComponent:fileWrapper.preferredFilename]];
//    
//    if (![fileWrapper writeToURL:fileURL
//                         options:NSFileWrapperWritingWithNameUpdating
//             originalContentsURL:nil
//                           error:&error]) {
//        NSLog(@"Error writing image :%@", error.localizedDescription);
//    };
//    
//    [attachment setFileWrapper:fileWrapper];
//    
//    self.attachmentCell.image = image;
    
    NSSize size = self.imageView.imageSize;
    size = [self.imageView convertImageRectToViewRect:NSMakeRect(0, 0, size.width, size.height)].size;

    NSBitmapImageRep *bitmap = [[NSBitmapImageRep alloc] initWithCGImage:imageRef];
    bitmap.size = size;
    
    self.image = [[NSImage alloc] initWithData:bitmap.TIFFRepresentation];
    
//    self.image = [[NSImage alloc] initWithCGImage:self.imageView.image size:NSZeroSize];

    [NSApp endSheet:self.window returnCode:NSRunStoppedResponse];
    
//    [self close];
//    
//    [NSApp stopModal];
    
}

//- (IBAction)cropAction:(id)sender {
//    
//    [self.imageView crop:sender];
//    
//}

//- (IBAction)showWindow:(id)sender
//{
//    
//    self.attachmentCell = sender;
//
//    [super showWindow:sender];
//    
//}



@end
