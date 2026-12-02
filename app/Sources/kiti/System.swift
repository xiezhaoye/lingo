import AppKit
import AVFoundation
import Carbon.HIToolbox
import ApplicationServices

// MARK: - Speech

final class Speech: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = Speech()
    private let synth = AVSpeechSynthesizer()

    func speak(_ text: String, lang: String) {
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        let u = AVSpeechUtterance(string: text)
        let pref = lang.hasPrefix("zh") ? AppSettings.shared.voiceZH : (lang == "en-US" ? AppSettings.shared.voiceEN : "")
        u.voice = (pref.isEmpty ? nil : AVSpeechSynthesisVoice(identifier: pref))
            ?? AVSpeechSynthesisVoice(language: lang) ?? AVSpeechSynthesisVoice(language: String(lang.prefix(2)))
        // AVSpeechUtterance rate is 0...1 with 0.5 default; map the 0.6–1.4 choices onto it.
        u.rate = Float(min(max(0.5 * AppSettings.shared.speechRate, 0.25), 0.7))
        synth.speak(u)
    }

    func speakAuto(_ text: String) {
        if LocalDictionary.isChinese(text) { speak(text, lang: "zh-CN") }
        else if text.unicodeScalars.contains(where: { (0x3040...0x30FF).contains($0.value) }) { speak(text, lang: "ja-JP") }
        else if text.unicodeScalars.contains(where: { (0xAC00...0xD7AF).contains($0.value) }) { speak(text, lang: "ko-KR") }
        else { speak(text, lang: "en-US") }
    }

    /// Installed voices for a language prefix ("en" / "zh"), best quality first.
    static func voices(_ prefix: String) -> [(id: String, name: String)] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix(prefix) }
            .sorted { ($0.quality.rawValue, $1.name) > ($1.quality.rawValue, $0.name) }
            .map { v in
                let q = v.quality == .premium ? "（高级）" : v.quality == .enhanced ? "（增强）" : ""
                return (v.identifier, "\(v.name)\(q) · \(v.language)")
            }
    }

    func stop() { synth.stopSpeaking(at: .immediate) }
}

// MARK: - Global hot keys (Carbon; works without extra permissions)

final class HotKeys {
    static let shared = HotKeys()
    private var refs: [EventHotKeyRef?] = []
    private var handlers: [UInt32: () -> Void] = [:]
    private var installed = false

    func register(_ items: [(Shortcut, () -> Void)]) {
        for r in refs { if let r = r { UnregisterEventHotKey(r) } }
        refs.removeAll(); handlers.removeAll()
        if !installed {
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
                var hk = EventHotKeyID()
                GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
                                  MemoryLayout<EventHotKeyID>.size, nil, &hk)
                DispatchQueue.main.async { HotKeys.shared.handlers[hk.id]?() }
                return noErr
            }, 1, &spec, nil, nil)
            installed = true
        }
        for (i, item) in items.enumerated() {
            let id = UInt32(i + 1)
            var ref: EventHotKeyRef?
            let hkID = EventHotKeyID(signature: OSType(0x6B697469), id: id)   // 'kiti'
            RegisterEventHotKey(item.0.keyCode, item.0.mods, hkID, GetApplicationEventTarget(), 0, &ref)
            refs.append(ref)
            handlers[id] = item.1
        }
    }
}

extension HotKeys {
    private static var returnRef: EventHotKeyRef?

    /// Temporarily claims the bare Return key (so it does not reach the frontmost app); pass nil to release.
    func setReturnHook(_ f: (() -> Void)?) {
        if let r = HotKeys.returnRef { UnregisterEventHotKey(r); HotKeys.returnRef = nil }
        handlers[99] = nil
        guard let f = f else { return }
        handlers[99] = f
        RegisterEventHotKey(UInt32(kVK_Return), 0, EventHotKeyID(signature: OSType(0x6B697469), id: 99), GetApplicationEventTarget(), 0, &HotKeys.returnRef)
    }
}

// MARK: - Selection reading

private func axCopy(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
}

private func axString(_ el: AXUIElement, _ name: String) -> String? { axCopy(el, name) as? String }

private func axElement(_ el: AXUIElement, _ name: String) -> AXUIElement? {
    guard let v = axCopy(el, name), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
    return (v as! AXUIElement)
}

private func axFrame(_ el: AXUIElement) -> CGRect? {
    guard let pv = axCopy(el, kAXPositionAttribute), let sv = axCopy(el, kAXSizeAttribute),
          CFGetTypeID(pv) == AXValueGetTypeID(), CFGetTypeID(sv) == AXValueGetTypeID() else { return nil }
    var p = CGPoint.zero, s = CGSize.zero
    guard AXValueGetValue(pv as! AXValue, .cgPoint, &p), AXValueGetValue(sv as! AXValue, .cgSize, &s),
          s.width > 0, s.height > 0 else { return nil }
    return CGRect(origin: p, size: s)
}

/// 屏幕上某个点命中的 AX 元素：角色链 + 元素/窗口 frame。
struct AXHit {
    var err: AXError = .failure
    var roles: [String] = []
    var elementFrame: CGRect?
    var windowFrame: CGRect?
}

/// What the Accessibility API sees around the current selection: the text plus enough
/// context to tell document text from window chrome (title bar, menu bar, app name).
struct AXSelection {
    var text: String?
    var roles: [String] = []          // focused element → ancestors, up to the window
    var elementFrame: CGRect?
    var windowFrame: CGRect?
    var windowTitle: String?
    var appName: String?
    var editable = false

    /// 界面文字返回原因（用于取词诊断）；正文返回 nil。
    func chromeReason(text override: String? = nil) -> String? {
        let set = Set(roles)
        if set.contains("AXMenuBar") || set.contains("AXMenuBarItem") || set.contains("AXMenuItem") || set.contains("AXMenu") { return "菜单栏/菜单" }
        if set.contains("AXTitleBar") { return "窗口标题栏" }
        if set.contains("AXHelpTag") { return "提示气泡" }
        guard !editable else { return nil }
        if roles.first == "AXWindow" { return "窗口标题栏或空白处" }
        let t = (override ?? text)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !t.isEmpty else { return nil }
        // 正文（网页、文本视图、列表）里的文字即使和标题同名也照常取词
        let inContent = set.contains("AXWebArea") || set.contains("AXTextArea") || set.contains("AXTextView") || set.contains("AXScrollArea")
        if let ef = elementFrame, let wf = windowFrame, !inContent,
           ["AXStaticText", "AXButton", "AXImage", "AXHeading", "AXMenuButton"].contains(roles.first ?? ""),
           ef.maxY <= wf.minY + 40, ef.minY >= wf.minY - 2 {
            return "窗口顶部标题/工具栏"
        }
        if !inContent, let w = windowTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !w.isEmpty, t == w {
            return "窗口标题"
        }
        if !inContent, let a = appName?.trimmingCharacters(in: .whitespacesAndNewlines), !a.isEmpty,
           t.caseInsensitiveCompare(a) == .orderedSame {
            return "App 名称"
        }
        return nil
    }
}

enum SelectionReader {
    static var trusted: Bool { AXIsProcessTrusted() }

    static func requestTrust() {
        AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    }

    /// Focused element plus its role chain; nil when there is no AX focus.
    static func probe() -> AXSelection? {
        let sys = AXUIElementCreateSystemWide()
        guard let f = axElement(sys, kAXFocusedUIElementAttribute) else { return nil }
        var r = AXSelection()
        r.text = axString(f, kAXSelectedTextAttribute)
        r.appName = NSWorkspace.shared.frontmostApplication?.localizedName
        r.elementFrame = axFrame(f)
        let role = axString(f, kAXRoleAttribute) ?? ""
        r.editable = ["AXTextField", "AXTextArea", "AXComboBox", "AXSearchField"].contains(role)
            || (axCopy(f, "AXEditable") as? NSNumber)?.boolValue == true
        var cur: AXUIElement? = f
        while let c = cur, r.roles.count < 12 {
            let cr = axString(c, kAXRoleAttribute) ?? ""
            r.roles.append(cr)
            if cr == "AXWindow" {
                r.windowFrame = axFrame(c)
                r.windowTitle = axString(c, kAXTitleAttribute)
                break
            }
            cur = axElement(c, kAXParentAttribute)
        }
        return r
    }

    /// Selected text through the Accessibility API; nil when the app does not expose it.
    static func viaAX() -> String? {
        guard let s = probe()?.text, !s.isEmpty else { return nil }
        return s
    }

    /// 手势起点在屏幕上的元素（AX 命中测试；NSPoint 是 Cocoa 左下原点坐标）。
    static func hit(_ point: NSPoint) -> AXHit {
        guard let main = NSScreen.screens.first else { return AXHit() }
        let sys = AXUIElementCreateSystemWide()
        var el: AXUIElement?
        let err = AXUIElementCopyElementAtPosition(sys, Float(point.x), Float(main.frame.maxY - point.y), &el)
        guard err == .success, let h = el else { return AXHit(err: err) }
        var out = AXHit(err: .success)
        out.elementFrame = axFrame(h)
        var cur: AXUIElement? = h
        while let c = cur, out.roles.count < 8 {
            let r = axString(c, kAXRoleAttribute) ?? ""
            out.roles.append(r)
            if r == "AXWindow" { out.windowFrame = axFrame(c); break }
            cur = axElement(c, kAXParentAttribute)
        }
        return out
    }

    /// 起点是界面区域（标题栏、菜单栏、工具栏）时返回原因。
    static func chromeReason(_ hit: AXHit) -> String? {
        let roles = hit.roles, set = Set(roles)
        if set.contains("AXMenuBar") || set.contains("AXMenuBarItem") || set.contains("AXMenuItem") || set.contains("AXMenu") { return "菜单栏" }
        if set.contains("AXTitleBar") { return "窗口标题栏" }
        if set.contains("AXToolbar") { return "窗口工具栏" }
        if roles.first == "AXWindow", !set.contains("AXWebArea") { return "窗口标题栏或空白处" }
        // 自绘标题栏：标题文字/按钮直接挂在窗口下（TextEdit 的标题就是个 AXMenuButton）
        if roles.count >= 2, roles[1] == "AXWindow",
           ["AXMenuButton", "AXStaticText", "AXButton", "AXImage", "AXHeading"].contains(roles[0]) {
            return "窗口标题"
        }
        // 兜底几何：落在窗口顶部 40pt 带里的控件或文字
        let content = set.contains("AXWebArea") || set.contains("AXTextArea") || set.contains("AXTextView") || set.contains("AXScrollArea")
        if !content, let ef = hit.elementFrame, let wf = hit.windowFrame,
           ef.height < wf.height * 0.6, ef.maxY <= wf.minY + 40, ef.minY >= wf.minY - 2 {
            return "窗口顶部标题/工具栏"
        }
        return nil
    }

    static func chromeReason(at point: NSPoint) -> String? { chromeReason(hit(point)) }

    /// Fallback: simulate ⌘C, read the pasteboard, then put the previous contents back.
    static func viaCopy(completion: @escaping (String?) -> Void) {
        let pb = NSPasteboard.general
        let saved: [[(NSPasteboard.PasteboardType, Data)]] = (pb.pasteboardItems ?? []).map { item in
            item.types.compactMap { t in item.data(forType: t).map { (t, $0) } }
        }
        let before = pb.changeCount
        let src = CGEventSource(stateID: .combinedSessionState)
        let down = CGEvent(keyboardEventSource: src, virtualKey: 8, keyDown: true)
        let up = CGEvent(keyboardEventSource: src, virtualKey: 8, keyDown: false)
        down?.flags = .maskCommand; up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap); up?.post(tap: .cghidEventTap)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            var text: String?
            if pb.changeCount != before { text = pb.string(forType: .string) }
            if pb.changeCount != before {
                pb.clearContents()
                for item in saved {
                    let n = NSPasteboardItem()
                    for (t, d) in item { n.setData(d, forType: t) }
                    pb.writeObjects([n])
                }
            }
            completion(text)
        }
    }

    static func read(completion: @escaping (String?) -> Void) {
        if let s = viaAX() { completion(s); return }
        viaCopy(completion: completion)
    }
}

/// Watches the mouse globally and reports a finished selection gesture.
final class SelectionPicker {
    var onText: ((String, NSPoint) -> Void)?
    var onDismissGesture: (() -> Void)?
    private var monitors: [Any] = []
    private var downPoint = NSPoint.zero
    private var downTime = Date()
    private var lastText = ""

    func start() {
        stop()
        Self.started = Date()
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown, handler: { [weak self] e in
            self?.downPoint = NSEvent.mouseLocation; self?.downTime = Date()
            self?.onDismissGesture?()
        }) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: [.rightMouseDown, .otherMouseDown], handler: { [weak self] _ in
            self?.onDismissGesture?()
        }) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseUp, handler: { [weak self] e in
            self?.mouseUp(e)
        }) { monitors.append(m) }
    }

    func stop() { monitors.forEach { NSEvent.removeMonitor($0) }; monitors.removeAll() }

    /// Last few selection gestures and what became of them — shown by the menu's 取词诊断.
    static var diag: [String] = []
    static var started: Date?
    private static func note(_ s: String) {
        let f = DateFormatter(); f.dateFormat = "H:mm:ss"
        diag.append("\(f.string(from: Date()))  \(s)")
        if diag.count > 8 { diag.removeFirst() }
    }

    /// 判定细节写进 pick.log（设置 → 通用 →「取词日志」打开后才有；不记选中的文字本身）。
    private static let logDir: URL = {
        let d = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("kiti")
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }()
    static func trace(_ s: String) {
        guard AppSettings.shared.debugPick else { return }
        let f = DateFormatter(); f.dateFormat = "MM-dd HH:mm:ss"
        let line = "\(f.string(from: Date()))  \(s)\n"
        let url = logDir.appendingPathComponent("pick.log")
        if let h = try? FileHandle(forWritingTo: url) {
            h.seekToEndOfFile(); h.write(Data(line.utf8)); try? h.close()
        } else {
            try? Data(line.utf8).write(to: url)
        }
    }

    private func mouseUp(_ e: NSEvent) {
        let p = NSEvent.mouseLocation
        let dragged = hypot(p.x - downPoint.x, p.y - downPoint.y) > 6
        let multi = e.clickCount >= 2
        let shift = e.modifierFlags.contains(.shift)
        guard dragged || multi || shift else { return }
        let app = NSWorkspace.shared.frontmostApplication
        let who = app?.localizedName ?? "?"
        let gesture = multi ? "双击" : dragged ? "拖选" : "Shift+点击"
        if let bid = app?.bundleIdentifier, AppSettings.shared.blacklistSet.contains(bid) { Self.note("\(who) \(gesture)：在黑名单里，已忽略"); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            guard let self = self else { return }
            let skipChrome = AppSettings.shared.skipChrome
            let probe = SelectionReader.probe()
            let atPoint = SelectionReader.chromeReason(at: self.downPoint)
            let at = SelectionReader.hit(self.downPoint)
            Self.trace("\(who) \(gesture) 起点=\(Int(self.downPoint.x)),\(Int(self.downPoint.y)) 开关=\(skipChrome) 焦点=\(probe?.roles.prefix(4).joined(separator: "←") ?? "无") 焦点判定=\(probe?.chromeReason() ?? "正文") 起点err=\(at.err.rawValue) 起点角色=\(at.roles.prefix(5).joined(separator: "←")) 起点判定=\(atPoint ?? "非界面")")
            if skipChrome, let reason = probe?.chromeReason() ?? atPoint {
                Self.note("\(who) \(gesture)：\(reason)，是界面文字，已忽略"); return
            }
            let finish: (String?, String) -> Void = { text, via in
                guard let t = text?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { Self.note("\(who) \(gesture)：没读到选中文字（辅助功能和 ⌘C 都失败）"); return }
                guard t.count <= 3000, t.rangeOfCharacter(from: .letters) != nil else { Self.note("\(who) \(gesture)：读到 \(t.count) 字但被过滤（过长或不含字母）"); return }
                if skipChrome, let reason = probe?.chromeReason(text: t) { Self.note("\(who) \(gesture)：\(reason)，是界面文字，已忽略"); return }
                Self.note("\(who) \(gesture)：\(via)读到 \(t.count) 字，已弹出")
                self.onText?(t, p)
            }
            if let s = probe?.text, !s.isEmpty { finish(s, "辅助功能"); return }
            SelectionReader.viaCopy { finish($0, "⌘C ") }
        }
    }
}
