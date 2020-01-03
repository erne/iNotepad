//
//  NPNoteTableCellView.h
//  iNotepad
//
//  Created by Erne on 30-12-19.
//  Copyright © 2019 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface NPNoteTableCellView : NSTableCellView

@property (readonly) NSArray<NSDraggingImageComponent *> *draggingImageComponents;

@end

NS_ASSUME_NONNULL_END
