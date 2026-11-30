import SwiftUI
import AVFoundation
@main
struct KatVoiceApp: App {
    @State private var voices = [AVSpeechSynthesisVoice]()
    @State private var text = "مرحباً، أنا كات. انتبه إلى الطريق وقد بأمان."
    @State private var status = ""
    private let speaker = AVSpeechSynthesizer()
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                Form {
                    Section {
                        Text("صوت عربي على جهازك").font(.title2.bold())
                        Text("Kat · Nabra Arabic").foregroundStyle(.secondary)
                        Text("نسخة تجريبية، يعمل دون إنترنت. هذا صوت عربي مفتوح المصدر، وليس صوت كات السحابي.")
                    }
                    Section("التفعيل") {
                        Text("افتح التطبيق مرة، ثم الإعدادات، تسهيلات الاستخدام، المحتوى المنطوق، الأصوات. ابحث عن Kat ضمن الأصوات المخصصة. قد يستغرق التحديث نصف دقيقة.")
                        Button("تحديث الأصوات") {
                            AVSpeechSynthesisProviderVoice.updateSpeechVoices()
                            refresh()
                        }
                    }
                    Section("اختبار من واجهة النظام") {
                        TextEditor(text: $text).frame(minHeight: 90)
                        Button("تشغيل Kat") {
                            refresh()
                            guard let voice = voices.first(where: { $0.identifier.contains("katvoice") || $0.name == "Kat" }) else {
                                status = "لم يعرض النظام Kat للتطبيق بعد. جرّبه من إعدادات الأصوات."
                                return
                            }
                            let utterance = AVSpeechUtterance(string: text)
                            utterance.voice = voice
                            speaker.speak(utterance)
                            status = "تم إرسال الطلب إلى صوت Kat"
                        }
                        Text(status).font(.footnote)
                    }
                    Section("الأصوات التي يراها هذا التطبيق") {
                        Text("ظهور الصوت في تطبيق آخر غير مضمون. الاختبار الحقيقي يكون على الآيفون بعد توقيع التطبيق والإضافة معاً.")
                        ForEach(voices.filter { $0.language.hasPrefix("ar") || $0.name == "Kat" }, id: \.identifier) { voice in
                            VStack(alignment: .leading) {
                                Text(voice.name)
                                Text(voice.identifier).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .tint(Color(red: 0.48, green: 0.25, blue: 0.73))
                .navigationTitle("Kat Voice")
                .onAppear { AVSpeechSynthesisProviderVoice.updateSpeechVoices(); refresh() }
            }
        }
    }
    private func refresh() { voices = AVSpeechSynthesisVoice.speechVoices() }
}
