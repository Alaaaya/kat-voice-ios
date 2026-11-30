Kat Voice is an experimental iOS 17+ offline Arabic system speech provider.

It registers an AVSpeechSynthesisProviderAudioUnit named Kat, using Nabra 82M INT8 through sherpa-onnx. The voice is Modern Standard Arabic, not a clone, not Kat's cloud voice, and not guaranteed to resemble it. No cloud credentials, network synthesis, paid services, production systems or Apple account credentials are used.

Open the app once after installation, refresh voices, then open Settings, Accessibility, Spoken Content, Voices. Look for Kat under custom voices. Apple's documentation says system discovery may take about 30 seconds. VoiceOver is another useful test.

The container includes a diagnostic list obtained from AVSpeechSynthesisVoice.speechVoices(). This deliberately tests the public consumer API instead of assuming that Settings visibility guarantees third-party compatibility. Apple documents system accessibility use. Whether Blitzer.de PRO enumerates, filters, caches or can actually render this provider voice must be tested on an iPhone. We have not verified that app. There is no universal force-default hook.

The unsigned IPA must be re-signed with its nested KatSpeech.appex intact, signed with a compatible identity and provisioning profile. Preserve the app-extension parent bundle relationship and the ausp AudioComponent declaration. No App Group entitlement is needed because the model and voice registration are static in the extension bundle. Re-signing tools may strip extensions or alter identifiers; discovery is not guaranteed after sideloading.

All synthesis and Arabic phonemization are local, using the bundled model, tokens, style vectors and espeak-ng-data. There is no AVSpeechSynthesizer recursion inside the provider. The app uses that API only to test the installed provider.

Prototype constraints include synthesis latency before the first audio buffer, extension memory limits and no physical-device validation. Nabra is a single MSA speaker at 24 kHz. Text is split into roughly 100-character word chunks to reduce the model's 510-token context risk; pathological long words can still exceed it. Requests are bounded to roughly two minutes of generated audio and longer text can be cut short. SSML text is decoded using XMLParser with external entities disabled. SSML pitch, rate, volume, timed breaks, word markers and phonetic markup are not implemented. Cancellation takes effect between chunks and cannot interrupt a currently running inference. The render callback uses try-lock and emits silence under contention rather than waiting. This is a prototype, not production VoiceOver software.

The CI workflow compiles for arm64 devices without signing, checks that the nested extension executable and offline model exist, and uploads Mirsa.ipa. Compilation is not proof of runtime synthesis, voice registration, pronunciation quality or third-party compatibility. No simulator tests or device tests are claimed.

Build on macOS with Xcode, XcodeGen, curl and unzip. Run bash scripts/prepare.sh, xcodegen generate, then use the same xcodebuild command as the workflow. Dependency downloads are SHA256 pinned. Large binary dependencies are fetched during CI rather than committed.

Licensing and sources

Original glue code is GPL-3.0-or-later to accommodate linked eSpeak NG. Nabra model authors declare Apache-2.0, sherpa-onnx uses Apache-2.0 and ONNX Runtime uses MIT. eSpeak NG is GPL-3.0-or-later; the combined static distribution is NOT an Apache-only or unrestricted commercial binary. Preserve license notices and satisfy corresponding-source requirements for distribution. The repository provides the original glue source and dependency source locations; review GPL compliance before distributing beyond this prototype.

Nabra model and license declaration are at https://huggingface.co/marwanelamami/nabra-82m-sherpa-onnx and base model https://huggingface.co/oddadmix/Nabra-82M-v0.1 .
The packaged model is at https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models .
Runtime source and iOS build scripts are at https://github.com/k2-fsa/sherpa-onnx/tree/v1.13.8 .
ONNX Runtime source is at https://github.com/microsoft/onnxruntime .
eSpeak NG source is at https://github.com/espeak-ng/espeak-ng .
Apple provider documentation is at https://developer.apple.com/documentation/avfaudio/creating-a-custom-speech-synthesizer .
Apple WWDC explanation is at https://developer.apple.com/videos/play/wwdc2023/10033/ .
