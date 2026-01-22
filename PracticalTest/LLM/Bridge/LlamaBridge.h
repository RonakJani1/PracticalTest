//
//  LlamaBridge.h
//  PracticalTest
//
//  Created by RonakJani on 22/01/26.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LlamaBridge : NSObject

/// Loads GGUF once. Safe to call multiple times.
+ (BOOL)loadModelAtPath:(NSString *)modelPath error:(NSError **)error;


/// Generates one short response string.
+ (NSString * _Nullable)generate:(NSString *)prompt
                       maxTokens:(int)maxTokens
                           error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
