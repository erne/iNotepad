//
//  NPBackgroundColorView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-11-20.
//  Copyright © 2020 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
IB_DESIGNABLE
NS_ASSUME_NONNULL_BEGIN

@interface NPBackgroundColorView : NSView

- (instancetype)initWithBackgroundColor:(NSColor *)backgroundColor;

@property (copy, nonatomic) IBInspectable NSColor * _Nullable backgroundColor;

@end

NS_ASSUME_NONNULL_END
