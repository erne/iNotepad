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

/*!
 * Enum type defining the store status.
 *
 * addNoteFeature = 1
 *
 * addFileFeature = 2
 */
typedef NS_ENUM(NSUInteger, StoreKitStatus) {
    idle = 0,  // waiting for action
    requesting = 1,   // request in progress
    purchasing = 2,   // transaction in progress
};


@interface NPStoreKitManager : NSObject <SKProductsRequestDelegate, SKPaymentTransactionObserver, NPStoreKitManagerRequestDelegate>

/*!
 A delegate object conforming to the NPStoreKitManagerDelegate protocol.
 */
@property (weak) id<NPStoreKitManagerRequestDelegate> requestDelegate;
/*!
 A delegate object conforming to the NPStoreKitManagerDelegate protocol.
 */
@property (weak) id<NPStoreKitManagerTransactionDelegate> transactionDelegate;


@property (readonly) StoreKitStatus status;

+ (NPStoreKitManager *)sharedInstance;
+ (BOOL)canMakePurchases;
+ (void)purchase;

- (BOOL)purchased;
- (void)checkAvailableProducts:(id<NPStoreKitManagerRequestDelegate>)requestDelegate;
- (void)purchaseProduct:(SKProduct *)product withDelegate:(id<NPStoreKitManagerTransactionDelegate>)transactionDelegate;
- (void)restorePurchasesWithDelegate:(id<NPStoreKitManagerRequestDelegate>)requestDelegate;
- (BOOL)paymentQueue:(SKPaymentQueue *)queue
shouldAddStorePayment:(SKPayment *)payment
          forProduct:(SKProduct *)product;

@end
