// chrome-test.swift — 端到端验证「界面文字不取词」。
//
// 用真实 App（TextEdit）的窗口做三步：
//   1. 正文拖选一个词 → lingo 应弹浮层、历史里多这个词；
//   2. 点一下别处关掉浮层 → 确认没有残留窗口；
//   3. 先留一段选区，再拖窗口标题栏 → 不应弹浮层、历史不应变化。
// 第 3 步模拟的是「拖窗口时把上一次的选区又弹出来」这种误触发。
//
// 编译运行：
//   swiftc -O chrome-test.swift -o /tmp/chrome-test && /tmp/chrome-test
// 需要辅助功能授权。坐标说明：AX 与 CGEvent 都用手原点在主屏左上的全局坐标，
// Cocoa 的 NSEvent.mouseLocation 才是左下原点，两者不能混用。

import AppKit
import ApplicationServices

// MARK: - AX helpers

func axCopy(_ el: AXUIElement, _ n: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, n as CFString, &v) == .success ? v : nil
}
func axString(_ el: AXUIElement, _ n: String) -> String? { axCopy(el, n) as? String }
func axElement(_ el: AXUIElement, _ n: String) -> AXUIElement? {
    guard let v = axCopy(el, n), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
    return (v as! AXUIElement)
}
func axFrame(_ el: AXUIElement) -> CGRect? {
    guard let pv = axCopy(el, kAXPositionAttribute), let sv = axCopy(el, kAXSizeAttribute),
          CFGetTypeID(pv) == AXValueGetTypeID(), CFGetTypeID(sv) == AXValueGetTypeID() else { return nil }
    var p = CGPoint.zero, s = CGSize.zero
    guard AXValueGetValue(pv as! AXValue, .cgPoint, &p), AXValueGetValue(sv as! AXValue, .cgSize, &s) else { return nil }
    return CGRect(origin: p, size: s)
}
func roles(_ el: AXUIElement, limit: Int = 8) -> [String] {
    var out: [String] = []
    var cur: AXUIElement? = el
    while let c = cur, out.count < limit {
        out.append(axString(c, kAXRoleAttribute) ?? "?")
        cur = axElement(c, kAXParentAttribute)
    }
    return out
}
func hit(_ cg: CGPoint) -> AXUIElement? {
    let sys = AXUIElementCreateSystemWide()
    var el: AXUIElement?
    guard AXUIElementCopyElementAtPosition(sys, Float(cg.x), Float(cg.y), &el) == .success else { return nil }
    return el
}

// MARK: - 手势（CG 全局坐标）

func post(_ type: CGEventType, _ p: CGPoint, click: Int64 = 1) {
    guard let e = CGEvent(mouseEventSource: CGEventSource(stateID: .hidSystemState), mouseType: type,
                          mouseCursorPosition: p, mouseButton: .left) else { return }
    e.setIntegerValueField(.mouseEventClickState, value: click)
    e.post(tap: .cghidEventTap)
}
func move(to p: CGPoint) { post(.mouseMoved, p) }
func click(at p: CGPoint, count: Int64 = 1) { post(.leftMouseDown, p, click: count); post(.leftMouseUp, p, click: count) }
func drag(from a: CGPoint, to b: CGPoint) {
    move(to: a)
    usleep(60_000)
    post(.leftMouseDown, a)
    for i in 1...8 {
        let t = CGFloat(i) / 8
        post(.leftMouseDragged, CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
        usleep(20_000)
    }
    post(.leftMouseUp, b)
}

// MARK: - lingo 自己的窗口（浮层是它唯一的额外窗口）与历史

func kitiWindows() -> [String] {
    guard let k = NSWorkspace.shared.runningApplications.first(where: { $0.bundleIdentifier == "app.kiti.mac" }) else { return ["（lingo 没在运行）"] }
    let ax = AXUIElementCreateApplication(k.processIdentifier)
    var raw: CFTypeRef?
    let err = AXUIElementCopyAttributeValue(ax, kAXWindowsAttribute as CFString, &raw)
    guard err == .success, let wins = raw as? [AXUIElement] else { return ["读取失败 err=\(err.rawValue)"] }
    return wins.map { w in
        let role = axString(w, kAXRoleAttribute) ?? "?"
        let sub = axString(w, kAXSubroleAttribute) ?? ""
        let f = axFrame(w).map { "\(Int($0.width))x\(Int($0.height))" } ?? "?"
        return "\(role)/\(sub.isEmpty ? "-" : sub) \(f)"
    }
}
func popoverOpen() -> Bool { kitiWindows().contains { $0.contains("AXSystemDialog") } }

let historyURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("kiti/history.json")
func historyWords() -> [String] {
    guard let d = try? Data(contentsOf: historyURL),
          let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
          let w = o["words"] as? [[String: Any]] else { return [] }
    return w.compactMap { $0["w"] as? String }
}

// MARK: - 主流程

var failures = 0
func check(_ ok: Bool, _ name: String, _ detail: String = "") {
    print(ok ? "PASS  \(name)" : "FAIL  \(name)\(detail.isEmpty ? "" : "  — \(detail)")")
    if !ok { failures += 1 }
}

if !AXIsProcessTrusted(), CommandLine.arguments.contains("--prompt") {
    print("WAIT_AX  已请求辅助功能授权，等你在屏幕上点「允许」…")
    AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    for _ in 0..<180 {
        if AXIsProcessTrusted() { break }
        sleep(1)
    }
}
guard AXIsProcessTrusted() else {
    print("NO_AX  当前进程没有辅助功能授权，测试无法进行")
    exit(2)
}

// 两个测试词都取历史里还没有的，历史条数才能当信号（lingo 的单词历史按小写去重）
let pool = ["serendipity", "pragmatic", "eloquent", "meticulous", "resilient", "candid", "coherent", "intricate", "nuanced", "thorough"]
let have = Set(historyWords().map { $0.lowercased() })
guard let contentWord = pool.first(where: { !have.contains($0) }) else { print("NO_WORD  测试词都在历史里了"); exit(2) }
let titleWord = pool.first(where: { $0 != contentWord && !have.contains($0) }) ?? pool[pool.count - 1]
let body = "Good design begins with a clear \(contentWord). Any \(titleWord) review also mentioned clarity before approving the plan."

guard let te = NSWorkspace.shared.runningApplications.first(where: { $0.bundleIdentifier == "com.apple.TextEdit" }) else {
    print("NO_TEXTEDIT  请先打开 TextEdit"); exit(2)
}
let teAX = AXUIElementCreateApplication(te.processIdentifier)
func findTextArea(_ el: AXUIElement, _ depth: Int = 0) -> AXUIElement? {
    if (axString(el, kAXRoleAttribute) ?? "") == "AXTextArea" { return el }
    guard depth < 8, let kids = axCopy(el, kAXChildrenAttribute) as? [AXUIElement] else { return nil }
    for k in kids { if let r = findTextArea(k, depth + 1) { return r } }
    return nil
}
// TextEdit 可能开着好几个窗口（包括打开对话框），挑带文本区的那个
var picked: (window: AXUIElement, area: AXUIElement)?
for w in (axCopy(teAX, kAXWindowsAttribute) as? [AXUIElement] ?? []) {
    if let a = findTextArea(w) { picked = (w, a); break }
}
guard let (win, area) = picked else { print("NO_TEXTAREA  TextEdit 里找不到文本区域"); exit(2) }
AXUIElementPerformAction(win, kAXRaiseAction as CFString)
AXUIElementSetAttributeValue(win, kAXMainAttribute as CFString, kCFBooleanTrue)

AXUIElementSetAttributeValue(area, kAXValueAttribute as CFString, body as CFTypeRef)
usleep(300_000)
AXUIElementSetAttributeValue(area, kAXFocusedAttribute as CFString, kCFBooleanTrue)
usleep(200_000)

func bounds(of word: String, in el: AXUIElement, text: String) -> CGRect? {
    let found = (text as NSString).range(of: word)
    guard found.location != NSNotFound else { return nil }
    var range = CFRange(location: found.location, length: found.length)
    guard let v = AXValueCreate(.cfRange, &range) else { return nil }
    var out: CFTypeRef?
    guard AXUIElementCopyParameterizedAttributeValue(el, kAXBoundsForRangeParameterizedAttribute as CFString, v, &out) == .success,
          let o = out, CFGetTypeID(o) == AXValueGetTypeID() else { return nil }
    var rect = CGRect.zero
    guard AXValueGetValue((o as! AXValue), .cgRect, &rect), rect.width > 0 else { return nil }
    return rect
}

// 1. 正文拖选一个词
print("前台 App（开始）：\(NSWorkspace.shared.frontmostApplication?.localizedName ?? "?")")
let before1 = historyWords()
guard let wr = bounds(of: contentWord, in: area, text: body) else { print("NO_RECT"); exit(2) }
let start = CGPoint(x: wr.minX + 1, y: wr.midY)
let end = CGPoint(x: wr.maxX - 1, y: wr.midY)     // 别把后面的句号带进选区
print("拖选正文「\(contentWord)」\(Int(start.x)),\(Int(start.y)) → \(Int(end.x)),\(Int(end.y))")
drag(from: start, to: end)
usleep(1_200_000)
let after1 = historyWords()
print("  选区：\(axString(area, kAXSelectedTextAttribute) ?? "-")   浮层：\(popoverOpen())   窗口：\(kitiWindows().joined(separator: " | "))")
check(after1.count > before1.count, "正文拖选能取词（历史 \(before1.count) → \(after1.count)）",
      "浮层没弹或词不在词典里。历史尾项：\(before1.suffix(2)) → \(after1.suffix(2))")
check(popoverOpen(), "正文拖选后浮层确实出现")

// 2. 点空白处关掉浮层
click(at: CGPoint(x: wr.minX, y: wr.minY + 60))
usleep(600_000)
check(!popoverOpen(), "点别处能关掉浮层", "窗口：\(kitiWindows().joined(separator: " | "))")

// 3. 留一个选区，再拖标题栏
var titleRange = CFRange(location: (body as NSString).range(of: titleWord).location, length: titleWord.utf16.count)
if let tv = AXValueCreate(.cfRange, &titleRange) {
    AXUIElementSetAttributeValue(area, kAXSelectedTextRangeAttribute as CFString, tv)
}
usleep(300_000)
print("先留选区：\(axString(area, kAXSelectedTextAttribute) ?? "-")（该词尚未在历史里）")

guard let wf = axFrame(win) else { print("NO_FRAME"); exit(2) }
let titlePoint = CGPoint(x: wf.midX, y: wf.minY + 14)
let titleEnd = CGPoint(x: wf.midX + 40, y: wf.minY + 14)
if let el = hit(titlePoint) { print("拖标题栏 \(Int(titlePoint.x)),\(Int(titlePoint.y))  起点角色链：\(roles(el).joined(separator: " ← "))") }
let before2 = historyWords()
let popoverBefore2 = popoverOpen()
drag(from: titlePoint, to: titleEnd)
usleep(1_400_000)
let after2 = historyWords()
print("  浮层：\(popoverOpen())   窗口：\(kitiWindows().joined(separator: " | "))")
check(after2.count == before2.count && popoverOpen() == popoverBefore2,
      "拖标题栏不取词（历史保持 \(before2.count)，浮层 \(popoverBefore2) → \(popoverOpen())）",
      "历史 \(before2.count) → \(after2.count)，新增：\(after2.suffix(2))")

// 窗口被拖动过，放回原位，免得影响后续手动验证
var origin = CGPoint(x: wf.minX, y: wf.minY)
if let v = AXValueCreate(.cgPoint, &origin) { AXUIElementSetAttributeValue(win, kAXPositionAttribute as CFString, v) }

print(failures == 0 ? "\n全部通过" : "\n\(failures) 项失败")
exit(failures == 0 ? 0 : 1)
