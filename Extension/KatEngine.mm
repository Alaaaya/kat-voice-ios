#import "KatEngine.h"
#import <SherpaOnnxC/sherpa-onnx/c-api/c-api.h>
#include <mutex>
@implementation KatEngine {
  const SherpaOnnxOfflineTts *_tts;
  std::mutex _engineLock;
}
- (NSData *)synthesize:(NSString *)text modelRoot:(NSString *)root {
  std::lock_guard<std::mutex> guard(_engineLock);
  if (!_tts) {
    NSString *model = [root stringByAppendingPathComponent:@"model.int8.onnx"];
    NSString *voices = [root stringByAppendingPathComponent:@"voices.bin"];
    NSString *tokens = [root stringByAppendingPathComponent:@"tokens.txt"];
    NSString *data = [root stringByAppendingPathComponent:@"espeak-ng-data"];
    SherpaOnnxOfflineTtsConfig c = {};
    c.model.kokoro.model = model.UTF8String;
    c.model.kokoro.voices = voices.UTF8String;
    c.model.kokoro.tokens = tokens.UTF8String;
    c.model.kokoro.data_dir = data.UTF8String;
    c.model.kokoro.length_scale = 1;
    c.model.num_threads = 2;
    c.model.provider = "cpu";
    c.max_num_sentences = 1;
    c.silence_scale = 0.2;
    _tts = SherpaOnnxCreateOfflineTts(&c);
  }
  if (!_tts || text.length == 0) return nil;
  const SherpaOnnxGeneratedAudio *audio = SherpaOnnxOfflineTtsGenerate(_tts, text.UTF8String, 0, 1.0f);
  if (!audio) return nil;
  NSData *result = nil;
  if (audio->sample_rate == 24000 && audio->n > 0)
    result = [NSData dataWithBytes:audio->samples length:audio->n * sizeof(float)];
  SherpaOnnxDestroyOfflineTtsGeneratedAudio(audio);
  return result;
}
- (void)dealloc { if (_tts) SherpaOnnxDestroyOfflineTts(_tts); }
@end
