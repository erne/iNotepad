//
//  RVNReceiptValidation.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 05-01-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

//#ifndef iNotepad_RVNReceiptValidation_h
//#define iNotepad_RVNReceiptValidation_h
//
//
//
//#endif

int RVNValidateAndRunApplication(int argc, char *argv[]);

NSDictionary* RVNReceiptInfo(void);

extern NSString * const kRVNReceiptInfoKeyBundleID;
extern NSString * const kRVNReceiptInfoKeyBundleIDData;
extern NSString * const kRVNReceiptInfoKeyApplicationVersion;
extern NSString * const kRVNReceiptInfoKeyApplicationVersionData;
extern NSString * const kRVNReceiptInfoKeyOpaqueValue;
extern NSString * const kRVNReceiptInfoKeySHA1Hash;
extern NSString * const kRVNReceiptInfoKeyInAppPurchaseReceipt;

extern NSString * const kRVNReceiptInfoKeyOriginalApplicationVersion;

extern NSString * const kRVNReceiptInfoKeyInAppProductID;
extern NSString * const kRVNReceiptInfoKeyInAppTransactionID;
extern NSString * const kRVNReceiptInfoKeyInAppOriginalTransactionID;
extern NSString * const kRVNReceiptInfoKeyInAppPurchaseDate;
extern NSString * const kRVNReceiptInfoKeyInAppOriginalPurchaseDate;
extern NSString * const kRVNReceiptInfoKeyInAppQuantity;
