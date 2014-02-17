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
    
    if (self = [super init]) {
        
        if (![object isKindOfClass:[NSManagedObject class]]) {
            
            self = nil;
            
        } else {
            
            self.managedObject = object;
            
        }
        
    }
    
    return self;
    
}

//- (NSManagedObject *)managedObject
//{
//
//    return _managedObject;
//
//}

- (id)valueForKeyPath:(NSString *)keyPath
{
    
    if ([keyPath isEqualToString:@"@count"]) {
        return @(1); //[self.counter valueForKeyPath:keyPath];
    }
    
    return [self.managedObject valueForKeyPath:keyPath];
    
}

- (id)valueForKey:(NSString *)key
{
    
    return [self.managedObject valueForKey:key];
    
}

- (void)setValue:(id)value forKeyPath:(NSString *)keyPath
{
    
    [self.managedObject setValue:value forKeyPath:keyPath];
    
}

- (void)setValue:(id)value forKey:(NSString *)key
{
    
    [self.managedObject setValue:value forKey:key];
    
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
        
    } else {
        
        [invocation invokeWithTarget:nil];
        
    }
    
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel
{
    
    if ([self.managedObject respondsToSelector:sel]) {
        
        return [self.managedObject methodSignatureForSelector:sel];
        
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
