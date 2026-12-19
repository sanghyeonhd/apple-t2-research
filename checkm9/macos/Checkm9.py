"""macOS desktop shell. Only native panels supply paths to the diagnostic engine."""
from datetime import datetime
import json
from pathlib import Path
import platform
import sys
import threading

import AppKit as NS
import objc
from PyObjCTools import AppHelper
import WebKit as WK

from checkm9 import __version__, devices, logs
from checkm9.integrity import check_file
from checkm9.privacy import redact
from checkm9.report import envelope, write_bundle

ROOT = Path(__file__).resolve().parent
SAMPLE = (ROOT if getattr(sys, "frozen", False) else ROOT.parent) / "examples/synthetic-recovery.ndjson"
LABELS = {"data": "검사할 파일", "public_key": "Ed25519 공개키", "signature": "서명 파일",
          "import": "복구 로그 파일", "archive": "로그 아카이브", "export": "보고서 저장 위치"}
PERIODS = {"15m": "15분", "1h": "1시간", "24h": "24시간", "7d": "7일", "30d": "30일"}


def page():
    ui = ROOT / "ui"
    html = (ui / "index.html").read_text(encoding="utf-8")
    for name in ("style.css", "app.js", "mark.svg"):
        html = html.replace("{{" + name + "}}", (ui / name).read_text(encoding="utf-8"))
    return html


def choose(kind, window, completion):
    panel = NS.NSOpenPanel.openPanel()
    panel.setMessage_(LABELS[kind])
    panel.setPrompt_("여기에 저장" if kind == "export" else "선택")
    panel.setCanChooseFiles_(kind != "export")
    panel.setCanChooseDirectories_(kind in ("export", "archive"))
    panel.setAllowsMultipleSelection_(kind == "import")
    panel.setCanCreateDirectories_(kind == "export")
    if kind == "archive":
        panel.setTreatsFilePackagesAsDirectories_(False)
    def selected(response):
        if response == NS.NSModalResponseOK:
            completion([Path(str(url.path())) for url in panel.URLs()])

    panel.beginSheetModalForWindow_completionHandler_(window, selected)


def install_menu(app):
    main = NS.NSMenu.alloc().init()
    for title, entries in (
        ("Checkm9", [("Checkm9 정보", "orderFrontStandardAboutPanel:", ""),
                     ("Checkm9 가리기", "hide:", "h"), ("Checkm9 종료", "terminate:", "q")]),
        ("편집", [("실행 취소", "undo:", "z"), ("오려두기", "cut:", "x"),
                ("복사", "copy:", "c"), ("붙여넣기", "paste:", "v"), ("전체 선택", "selectAll:", "a")]),
        ("윈도우", [("최소화", "performMiniaturize:", "m"), ("닫기", "performClose:", "w")]),
    ):
        menu = NS.NSMenu.alloc().initWithTitle_(title)
        top = main.addItemWithTitle_action_keyEquivalent_(title, None, "")
        top.setSubmenu_(menu)
        for name, selector, shortcut in entries:
            menu.addItemWithTitle_action_keyEquivalent_(name, selector, shortcut)
    app.setMainMenu_(main)


class Desktop(NS.NSObject, protocols=[objc.protocolNamed("WKScriptMessageHandler"),
                                     objc.protocolNamed("WKNavigationDelegate")]):
    def applicationDidFinishLaunching_(self, notification):
        self.parts, self.files = {}, {}
        self.busy = False
        self.cancel = threading.Event()
        self.saved = None
        install_menu(NS.NSApplication.sharedApplication())
        style = (NS.NSWindowStyleMaskTitled | NS.NSWindowStyleMaskClosable |
                 NS.NSWindowStyleMaskMiniaturizable | NS.NSWindowStyleMaskResizable)
        frame = NS.NSScreen.mainScreen().visibleFrame()
        rect = NS.NSMakeRect(0, 0, min(1110, frame.size.width - 36), min(742, frame.size.height - 46))
        self.window = NS.NSWindow.alloc().initWithContentRect_styleMask_backing_defer_(
            rect, style, NS.NSBackingStoreBuffered, False)
        self.window.setTitle_("Checkm9")
        self.window.setAppearance_(NS.NSAppearance.appearanceNamed_(NS.NSAppearanceNameAqua))
        self.window.setMinSize_(NS.NSMakeSize(840, 575))
        self.window.setReleasedWhenClosed_(False)
        self.window.center()
        config = WK.WKWebViewConfiguration.alloc().init()
        config.setWebsiteDataStore_(WK.WKWebsiteDataStore.nonPersistentDataStore())
        config.userContentController().addScriptMessageHandler_name_(self, "diagnostics")
        self.view = WK.WKWebView.alloc().initWithFrame_configuration_(rect, config)
        self.view.setNavigationDelegate_(self)
        self.window.setContentView_(self.view)
        self.local_page = self.view.loadHTMLString_baseURL_(page(), None)
        self.window.makeKeyAndOrderFront_(None)
        NS.NSApplication.sharedApplication().activateIgnoringOtherApps_(True)

    def applicationShouldTerminateAfterLastWindowClosed_(self, app):
        return True

    def applicationWillTerminate_(self, notification):
        self.cancel.set()
        if self.busy:
            self.worker.join(timeout=1)

    def webView_didStartProvisionalNavigation_(self, view, navigation):
        if navigation != self.local_page:
            view.stopLoading()

    @objc.python_method
    def send(self, **payload):
        script = "window.receive(" + json.dumps(payload, ensure_ascii=True) + ")"
        self.view.evaluateJavaScript_completionHandler_(script, None)

    def userContentController_didReceiveScriptMessage_(self, controller, message):
        if (not message.frameInfo().isMainFrame() or message.webView() != self.view
                or str(self.view.URL()) != "about:blank"):
            return
        try:
            request = json.loads(str(message.body()))
            self.handle(request)
        except Exception as exc:
            self.send(error=redact(exc))

    @objc.python_method
    def handle(self, req, paths=None):
        action = req["action"]
        if self.busy:
            if action == "stop":
                self.cancel.set()
            return
        if paths is None and action in ("import", "archive", "export", "pick"):
            kind = req.get("field") if action == "pick" else action
            if kind not in LABELS:
                return
            def selected(values):
                try:
                    self.handle(req, values)
                except Exception as exc:
                    self.send(error=redact(exc))
            choose(kind, self.window, selected)
            return
        if action == "ready":
            self.send(version=__version__, host=f"macOS {platform.mac_ver()[0]} · {platform.machine()}")
            action = "usb"
        if action == "reveal":
            if self.saved:
                NS.NSWorkspace.sharedWorkspace().selectFile_inFileViewerRootedAt_(
                    str(self.saved / "report.html"), "")
            return
        if action == "copy":
            if "integrity" in self.parts:
                board = NS.NSPasteboard.generalPasteboard()
                board.clearContents()
                board.setString_forType_(self.parts["integrity"]["sha256"], NS.NSPasteboardTypeString)
                self.send(notice="SHA-256을 복사했습니다.")
            return
        if action in ("pick", "clear", "invalidate"):
            field = req.get("field")
            if action != "invalidate":
                if field not in ("data", "signature", "public_key"):
                    return
                if action == "pick":
                    self.files[field] = paths[0]
                else:
                    self.files.pop(field, None)
            self.parts.pop("integrity", None)
            self.send(files={k: p.name for k, p in self.files.items()}, clearResult=True)
            return

        period = req.get("period", "1h")
        if period not in PERIODS:
            return
        if action == "import" and len(paths) > 8:
            raise ValueError("로그 파일은 한 번에 최대 8개까지 선택하세요.")
        if action == "archive" and (not paths[0].is_dir() or paths[0].suffix != ".logarchive"):
            raise ValueError(".logarchive 아카이브를 선택하세요.")
        if action == "check":
            if "data" not in self.files:
                raise ValueError("검사할 파일을 선택하세요.")
            self.parts.pop("integrity", None)
            self.send(clearResult=True)
        if action not in ("usb", "full", "logs", "sample", "import", "archive", "export", "check"):
            return
        self.busy = True
        self.cancel.clear()
        self.send(busy=action)
        self.worker = threading.Thread(target=self.work, args=(action, period, paths, req.get("expected", "")),
                                       daemon=True)
        self.worker.start()

    @objc.python_method
    def work(self, action, period, paths, expected):
        result = {}
        try:
            if action in ("full", "usb"):
                result["usb"] = devices.scan(timeout=30, cancel=self.cancel)
            if action in ("full", "logs", "import", "archive", "sample"):
                if action == "sample":
                    found = logs.collect(files=[SAMPLE])
                    if found["collection"] != "complete":
                        raise ValueError("예시 로그를 불러올 수 없습니다.")
                    for row in found["events"] + found["sources"]:
                        row["source"] = SAMPLE.name
                    found["origin"] = "예시 로그 · 합성 데이터"
                elif action == "import":
                    found = logs.collect(files=paths)
                    found["origin"] = f"가져온 파일 {len(paths)}개"
                else:
                    archive = paths[0] if action == "archive" else None
                    found = logs.collect(last=period, archive=archive, timeout=90, cancel=self.cancel)
                    label = "아카이브" if archive else "macOS 통합 로그"
                    found["origin"] = f"{label} · 최근 {PERIODS[period]}"
                found["captured_at"] = datetime.now().astimezone().isoformat()
                result["logs"] = found
            if action == "check":
                result["integrity"] = check_file(self.files["data"], expected=expected,
                    signature=self.files.get("signature"), public_key=self.files.get("public_key"))
            if action == "export":
                if not self.parts:
                    raise ValueError("먼저 진단이나 파일 검증을 실행하세요.")
                folder = paths[0] / datetime.now().strftime("Checkm9-%Y%m%d-%H%M%S-%f")
                result["saved"] = write_bundle(envelope(**self.parts), folder)
        except Exception as exc:
            result["error"] = redact(exc) or "작업을 완료하지 못했습니다."
        AppHelper.callAfter(self.finish, result)

    @objc.python_method
    def finish(self, result):
        self.busy = False
        if self.cancel.is_set():
            self.send(busy=False, notice="수집을 중단했습니다. 이전 결과를 유지합니다.")
            return
        if "saved" in result:
            self.saved = result["saved"]
            result["saved"] = self.saved.name
        self.parts.update({k: v for k, v in result.items() if k in ("usb", "logs", "integrity")})
        self.send(busy=False, **result)


def main():
    app = NS.NSApplication.sharedApplication()
    app.setActivationPolicy_(NS.NSApplicationActivationPolicyRegular)
    delegate = Desktop.alloc().init()
    app.setDelegate_(delegate)
    app.run()


if __name__ == "__main__":
    main()
