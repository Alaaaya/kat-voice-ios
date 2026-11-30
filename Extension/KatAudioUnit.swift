import AVFoundation
import Foundation

// Text only. XML external entity loading is disabled. SSML prosody is not yet implemented.
private final class SpeechText: NSObject, XMLParserDelegate {
    var text = ""
    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?,
                attributes attributeDict: [String: String] = [:]) {
        if ["break", "p", "s"].contains(elementName) { text += " " }
    }
    static func read(_ xml: String) -> String {
        let delegate = SpeechText()
        let parser = XMLParser(data: Data(xml.utf8))
        parser.shouldResolveExternalEntities = false
        parser.delegate = delegate
        guard parser.parse() else { return "" }
        return delegate.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

public final class KatAudioUnit: AVSpeechSynthesisProviderAudioUnit {
    private let engine = KatEngine()
    private let state = NSLock()
    private var pcm = [Float]()
    private var cursor = 0
    private var generation: UInt64 = 0
    private var synthesizing = false
    private let bus: AUAudioUnitBus
    private var buses: AUAudioUnitBusArray!
    public override init(componentDescription: AudioComponentDescription,
                         options: AudioComponentInstantiationOptions = []) throws {
        bus = try AUAudioUnitBus(format: AVAudioFormat(standardFormatWithSampleRate: 24000, channels: 1)!)
        try super.init(componentDescription: componentDescription, options: options)
        buses = AUAudioUnitBusArray(audioUnit: self, busType: .output, busses: [bus])
        maximumFramesToRender = 4096
    }
    public override var outputBusses: AUAudioUnitBusArray { buses }
    public override var speechVoices: [AVSpeechSynthesisProviderVoice] {
        get { [AVSpeechSynthesisProviderVoice(name: "Kat", identifier: "app.mirsa.katvoice.ar",
                                              primaryLanguages: ["ar-SA"], supportedLanguages: ["ar", "ar-SA"])] }
        set {}
    }
    public override func synthesizeSpeechRequest(_ speechRequest: AVSpeechSynthesisProviderRequest) {
        state.lock()
        generation &+= 1
        let ticket = generation
        synthesizing = true
        pcm = []
        cursor = 0
        state.unlock()
        let text = SpeechText.read(speechRequest.ssmlRepresentation)
        let root = Bundle(for: KatAudioUnit.self).bundleURL.appendingPathComponent("Voice").path
        // Chunk by words well below Nabra's 510-phoneme window.
        var chunks = [String]()
        var chunk = ""
        for word in text.split(whereSeparator: { $0.isWhitespace }) {
            if chunk.count + word.count > 100 && !chunk.isEmpty { chunks.append(chunk); chunk = "" }
            chunk += String(word) + " "
        }
        if !chunk.isEmpty { chunks.append(chunk) }
        var output = [Float]()
        // Prototype bounded utterance, rather than unbounded extension memory.
        for part in chunks {
            state.lock(); let cancelled = generation != ticket; state.unlock()
            if cancelled { return }
            if let data = engine.synthesize(part, modelRoot: root) {
                data.withUnsafeBytes { bytes in output.append(contentsOf: bytes.bindMemory(to: Float.self)) }
            }
            if output.count > 24000 * 120 { break }
        }
        state.lock()
        if generation == ticket { pcm = output; cursor = 0; synthesizing = false }
        state.unlock()
    }
    public override func cancelSpeechRequest() {
        state.lock()
        generation &+= 1
        synthesizing = false
        pcm = []
        cursor = 0
        state.unlock()
    }
    public override var internalRenderBlock: AUInternalRenderBlock {
        { [weak self] flags, _, count, _, list, _, _ in
            let buffers = UnsafeMutableAudioBufferListPointer(list)
            for buffer in buffers {
                if let data = buffer.mData { memset(data, 0, min(Int(buffer.mDataByteSize), Int(count) * 4)) }
            }
            guard let self else { flags.pointee.insert(.offlineUnitRenderAction_Complete); return noErr }
            // Never wait for the synthesis worker on the audio callback.
            guard self.state.try() else { return noErr }
            defer { self.state.unlock() }
            let n = min(Int(count), max(0, self.pcm.count - self.cursor))
            if n > 0 {
                self.pcm.withUnsafeBufferPointer { source in
                    for buffer in buffers {
                        if let destination = buffer.mData {
                            memcpy(destination, source.baseAddress! + self.cursor,
                                   min(n * MemoryLayout<Float>.size, Int(buffer.mDataByteSize)))
                        }
                    }
                }
                self.cursor += n
            }
            if !self.synthesizing && self.cursor >= self.pcm.count { flags.pointee.insert(.offlineUnitRenderAction_Complete) }
            return noErr
        }
    }
}
