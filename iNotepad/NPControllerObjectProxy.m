//
//  NPControllerObjectProxy.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPControllerObjectProxy.h"

@interface NPCounter : NSObject

@end

@implementation NPCounter

- (id)valueForKeyPath:(NSString *)keyPath
{
    
    if ([keyPath isEqualToString:@"@count"]) {
        return @(1);
    }
    
    return [super valueForKeyPath:keyPath];
    
}

@end

@interface NPControllerObjectProxy ()

- (NPCounter *)counter;

@end

@implementation NPControllerObjectProxy

- (id)initWithManagedObject:(NSManagedObject *)object
{
    
    if (![object isKindOfClass:[NSManagedObject class]]) {
        
        self = nil;
        
    } else {
    
        self.managedObject = object;
    
    }
    
    return self;
    
}

- (void)forwardInvocation:(NSInvocation *)invocation
{
    
    SEL selector = [invocation selector];
    
    if (selector == @selector(valueForKeyPath:)) {
        
        NSString *key;
        [invocation getArgument:&key atIndex:2];
        
        if ([key isEqualToString:@"@count"]) {
         
            [invocation invokeWithTarget:[self counter]];
            
        } else {
            
            [invocation invokeWithTarget:self.managedObject];
            
        }
        
    } else if ([self.managedObject respondsToSelector:selector]) {
        
        [invocation invokeWithTarget:self.managedObject];
    
    }

    [invocation invokeWithTarget:nil];
    
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel
{

    if ([self.managedObject respondsToSelector:sel]) {
        
        return [self.managedObject methodSignatureForSelector:sel];
        
    } else if ([self respondsToSelector:sel]) {
        
        return [self methodSignatureForSelector:sel];
        
    }

    return nil;
    
}

- (NPCounter *)counter
{
    
    static NPCounter *counter;
    
    if (!counter) {
        counter = [[NPCounter alloc] init];
    }
    
    return counter;
    
}

@end
