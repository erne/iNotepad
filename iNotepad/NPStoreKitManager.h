//
//  NPStoreKitManager.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 26-07-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
@import StoreKit;

@protocol NPStoreKitManagerRequestDelegate <NSObject>

@required
- (void)requestComplete:(NSDictionary *)result;

@end

@protocol NPStoreKitManagerTransactionDelegate <NSObject>

@required
- (void)transactionUpdate:(SKPaymentTransaction *)transaction;

@end

@interface NPStoreKitManager : NSObject <SKProductsRequestDelegate, SKPaymentTransactionObserver, NPStoreKitManagerRequestDelegate>

/*!
 A delegate object conforming to the NPStoreKitManagerDelegate protocol.
 */
@property (weak) id<NPStoreKitManagerRequestDelegate> requestDelegate;
/*!
 A delegate object conforming to the NPStoreKitManagerDelegate protocol.
 */
@property (weak) id<NPStoreKitManagerTransactionDelegate> transactionDelegate;

+ (NPStoreKitManager *)sharedInstance;
+ (void)purchase;

- (BOOL)purchased;
- (void)checkAvailableProducts:(id<NPStoreKitManagerRequestDelegate>)requestDelegate;
- (void)purchaseProduct:(SKProduct *)product withDelegate:(id<NPStoreKitManagerTransactionDelegate>)transactionDelegate;
- (void)restorePurchasesWithDelegate:(id<NPStoreKitManagerRequestDelegate>)requestDelegate;


@end
