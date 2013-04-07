//
//  NPTableDateFormatter.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableDateFormatter.h"

@implementation NPTableDateFormatter

- (void)awakeFromNib
{
    
    [self.dateColumn addObserver:self
                      forKeyPath:@"width"
                         options:(NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew)
                         context:nil];
    
}

- (void)dealloc
{
    
    [self.dateColumn removeObserver:self
                         forKeyPath:@"width"];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    NSLog(@"Old width: %@, New width: %@", change[NSKeyValueChangeOldKey], change[NSKeyValueChangeNewKey]);
    
}

@end
