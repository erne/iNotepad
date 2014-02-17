//
//  NPEditor.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-12-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

#define SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(code)                    \
_Pragma("clang diagnostic push")                                        \
_Pragma("clang diagnostic ignored \"-Warc-performSelector-leaks\"")     \
code;                                                                   \
_Pragma("clang diagnostic pop")                                         \

@interface NPEditor : NSObject

@property (strong, nonatomic) id object;
@property (strong, nonatomic) NSString *objectPath;
@property (strong, nonatomic) id controller;
@property (strong, nonatomic) NSString *controllerPath;

@property BOOL isEditing;
@property BOOL isCommitted;

//- (BOOL)commitEditing;
//- (BOOL)commitEditingAndReturnError:(NSError *__autoreleasing *)error;
//- (void)commitEditingWithDelegate:(id)delegate didCommitSelector:(SEL)didCommitSelector contextInfo:(void *)contextInfo;
//
//- (void)discardEditing;

@end
