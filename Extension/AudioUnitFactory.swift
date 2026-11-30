import CoreAudioKit
public final class AudioUnitFactory: NSObject, AUAudioUnitFactory {
    private var unit: AUAudioUnit?
    public func beginRequest(with context: NSExtensionContext) {}
    public func createAudioUnit(with componentDescription: AudioComponentDescription) throws -> AUAudioUnit {
        let result = try KatAudioUnit(componentDescription: componentDescription, options: [])
        unit = result
        return result
    }
}
