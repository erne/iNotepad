//
//  NPControllerObjectProxy.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 17-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPControllerObjectProxy.h"

@implementation NPControllerObjectProxy

- (id)initWithManagedObject:(NSManagedObject *)object
{
    
    if (self = [super init]) {
        
        if (![object isKindOfClass:[NSManagedObject class]]) {
            // not a fitting object, abort the init
            self = nil;
            
        } else {
            // store the represented managed object
            self.managedObject = object;
            
        }
        
    }
    
    return self;
    
}

- (id)valueForKeyPath:(NSString *)keyPath
{
    
    if ([keyPath isEqualToString:@"@count"]) {
        // proxy is asked for count, always return 1
        return @(1);
    }
    
    // proxy is asked for some keyed value, ask the represented object for it
    return [self.managedObject valueForKeyPath:keyPath];
    
}

- (id)valueForKey:(NSString *)key
{
    // proxy is asked for some keyed value, ask the represented object for it
    return [self.managedObject valueForKey:key];
    
}

- (void)setValue:(id)value forKeyPath:(NSString *)keyPath
{
    // proxy is asked to set some keyed value, set it in the represented object
    [self.managedObject setValue:value forKeyPath:keyPath];
    
}

- (void)setValue:(id)value forKey:(NSString *)key
{
    // proxy is asked to set some keyed value, set it in the represented object
    [self.managedObject setValue:value forKey:key];
    
}

- (void)forwardInvocation:(NSInvocation *)invocation
{
    
    // get the selector of the invocation
    SEL selector = [invocation selector];
    
    if (selector == @selector(valueForKeyPath:)) {
        // the selector is a demand for keyed value
        // get the key
        NSString *key;
        [invocation getArgument:&key atIndex:2];
        
        if ([key isEqualToString:@"@count"]) {
            // proxy is asked for count, set ourself as target
            [invocation invokeWithTarget:self];
            
        } else {
            // proxy is asked for some other keyed value, ask the represented object for it
            [invocation invokeWithTarget:self.managedObject];
            
        }
        
    } else if ([self.managedObject respondsToSelector:selector]) {
        // the represented object can handle the invocation, let's pass it to it
        [invocation invokeWithTarget:self.managedObject];
        
    } else {
        // don't know how to handle the invocation, let it slip to the void
        [super forwardInvocation:invocation];
        
    }
    
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel
{
    
    if ([self.managedObject respondsToSelector:sel]) {
        // the represented object can handle the selector, return the method signature for it
        return [self.managedObject methodSignatureForSelector:sel];
        
    }
    
    return nil;
    
}

@end
