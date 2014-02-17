//
//  NPEditor.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 29-12-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPEditor.h"

//@interface NPEditor ()
//
//@property BOOL committing;
//
//@end

@implementation NPEditor


- (BOOL)commitEditing
{

//    if (self.isCommitting) {
//        return NO;
//    }
    
//    self.isCommitting = YES;
    
    if (!self.isCommitted) {
        
        NSLog(@"Committing %@ to %@", self.objectPath, self.controllerPath);
        
        [self.controller setValue:[self.object valueForKeyPath:self.objectPath] forKeyPath:self.controllerPath];
        
        self.isCommitted = YES;
        
    }
    
    if (self.isEditing) {
        
        self.isEditing = NO;
        
        [self.controller objectDidEndEditing:self];
        
    }
    
//    self.isCommitting = NO;
    
    return YES;
    
}

- (BOOL)commitEditingAndReturnError:(NSError *__autoreleasing *)error
{

    if (![self commitEditing]) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain
                                         code:1
                                     userInfo:@{NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Couldn't commit the note", @"Couldn't commit editor")}];
        }
        
        return NO;
        
    };

    return YES;
    
}

//- (void)commitEditingWithDelegate:(id)delegate didCommitSelector:(SEL)didCommitSelector contextInfo:(void *)contextInfo
//{
//
//    [self.controller setValue:[self.object valueForKeyPath:self.objectPath] forKeyPath:self.controllerPath];
//
//    NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:[delegate methodSignatureForSelector:didCommitSelector]];
//    [invocation setSelector:didCommitSelector];
//    [invocation setTarget:delegate];
//    void *editor = (__bridge void *)(self);
//    [invocation setArgument:&editor atIndex:2];
//    BOOL didCommit = YES;
//    [invocation setArgument:&didCommit atIndex:3];
//    [invocation setArgument:&contextInfo atIndex:4];
//    
//    [invocation invoke];
//    
//    
//    
////    SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(
////        [delegate performSelector:didCommitSelector withObject:(__bridge id)(contextInfo)];
////    )
//    
//}

- (void)discardEditing
{
    
    [self.object setValue:[self.controller valueForKeyPath:self.controllerPath] forKeyPath:self.objectPath];
    
}


@end
