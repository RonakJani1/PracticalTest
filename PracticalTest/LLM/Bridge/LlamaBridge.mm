//
//  LlamaBridge.mm
//  PracticalTest
//
//  Created by RonakJani on 22/01/26.
//

#import "LlamaBridge.h"
#import <llama/llama.h>
#ifdef __cplusplus
#include <string>
#include <vector>
#include <algorithm>
#endif



static struct llama_model *g_model = NULL;
static struct llama_context *g_ctx = NULL;
static struct llama_sampler *g_sampler = NULL;


@implementation LlamaBridge

+ (BOOL)loadModelAtPath:(NSString *)modelPath error:(NSError **)error {
    if (g_model && g_ctx) return YES;

    llama_backend_init();

    struct llama_model_params mparams = llama_model_default_params();
    g_model = llama_model_load_from_file(modelPath.UTF8String, mparams);
    NSLog(@"[LLAMA] loadModelAtPath = %@", modelPath);

    if (!g_model) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:1
                                     userInfo:@{NSLocalizedDescriptionKey:@"Failed to load model"}];
        }
        return NO;
    }
    NSLog(@"[LLAMA] model loaded OK: %p", g_model);

    struct llama_context_params cparams = llama_context_default_params();
    cparams.n_ctx = 2048; // keep small for memory
    g_ctx = llama_new_context_with_model(g_model, cparams);

    if (!g_ctx) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:2
                                     userInfo:@{NSLocalizedDescriptionKey:@"Failed to create context"}];
        }
        return NO;
    }
    NSLog(@"[LLAMA] ctx created OK: %p", g_ctx);
    NSLog(@"[LLAMA] n_ctx = %d", llama_n_ctx(g_ctx));
    NSLog(@"[LLAMA] n_threads = %d", llama_n_threads(g_ctx));
    NSLog(@"[LLAMA] vocab size = %d", llama_vocab_n_tokens(llama_model_get_vocab(g_model)));


    return YES;
}

+ (NSString * _Nullable)generate:(NSString *)prompt
                       maxTokens:(int)maxTokens
                           error:(NSError * _Nullable * _Nullable)error{
    if (!g_model || !g_ctx) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:3
                                     userInfo:@{NSLocalizedDescriptionKey:@"Model not loaded"}];
        }
        return nil;
    }

    //  Get vocab (new API)
    const struct llama_vocab * vocab = llama_model_get_vocab(g_model);
    if (!vocab) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:30
                                     userInfo:@{NSLocalizedDescriptionKey:@"Failed to get vocab"}];
        }
        return nil;
    }

    std::string input = prompt.UTF8String;

    // Tokenize (new API)
    std::vector<llama_token> tokens(input.size() + 32);
    int n = llama_tokenize(
        vocab,
        input.c_str(),
        (int)input.size(),
        tokens.data(),
        (int)tokens.size(),
        true,   // add_special
        false   // parse_special
    );

    if (n <= 0) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:4
                                     userInfo:@{NSLocalizedDescriptionKey:@"Tokenization failed"}];
        }
        return nil;
    }
    tokens.resize(n);

    //  Decode prompt
    if (llama_decode(g_ctx, llama_batch_get_one(tokens.data(), n)) != 0) {
        if (error) {
            *error = [NSError errorWithDomain:@"LlamaBridge"
                                         code:5
                                     userInfo:@{NSLocalizedDescriptionKey:@"Decode failed"}];
        }
        return nil;
    }

    //  Create sampler chain (CORRECT WAY)
    struct llama_sampler_chain_params chain_params =
        llama_sampler_chain_default_params();

    struct llama_sampler * chain =
        llama_sampler_chain_init(chain_params);

    uint32_t seed = (uint32_t)time(NULL);

    llama_sampler_chain_add(chain, llama_sampler_init_temp(0.8f));
    llama_sampler_chain_add(chain, llama_sampler_init_top_p(0.9f, 1));
    llama_sampler_chain_add(chain, llama_sampler_init_dist(seed));

    std::string output;

    for (int i = 0; i < maxTokens; i++) {

        llama_token next = llama_sampler_sample(chain, g_ctx, -1);
        llama_sampler_accept(chain, next);

        //  Stop at EOS
        if (next == llama_vocab_eos(vocab)) {
            break;
        }

        //  Convert token → text
        char buf[1024];
        int len = llama_token_to_piece(
            vocab,
            next,
            buf,
            sizeof(buf),
            0,
            false
        );

        if (len > 0) {
            output.append(buf, len);
        }

        //  Decode next token
        llama_token t = next;
        if (llama_decode(g_ctx, llama_batch_get_one(&t, 1)) != 0) {
            break;
        }
    }

    llama_sampler_free(chain);

    return output.empty() ? @"" : [NSString stringWithUTF8String:output.c_str()];
}






@end
