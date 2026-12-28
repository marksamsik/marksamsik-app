import UIKit
import WebKit

/// 🦴 마크삼식 콩삼디(아이폰) — 3D 인체 해부도 무료 라이트.
/// 화면과 3D 자료는 모두 앱 안(www)에 있고 인터넷을 쓰지 않음. 결제 · 로그인 · 권한 없음.
/// 화면이 부르는 이름은 안드로이드와 같은 window.KongApp: ready() / version() / platform()='ios'
/// 앱 → 화면: 왼쪽 가장자리에서 밀기 = window.kgBack() (안드로이드 뒤로가기와 같음)
final class KongViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {

    static let scheme = "kgapp"
    static let home = URL(string: "kgapp://localhost/index.html")!
    static let bg = UIColor(red: 0x17 / 255.0, green: 0x0F / 255.0, blue: 0x11 / 255.0, alpha: 1)

    private var web: WKWebView!

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.bg

        let ver = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let js = "window.KongApp={ready:function(){},version:function(){return '\(ver)';},platform:function(){return 'ios';}};"
        let ucc = WKUserContentController()
        ucc.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let cfg = WKWebViewConfiguration()
        cfg.userContentController = ucc
        cfg.setURLSchemeHandler(LocalScheme(), forURLScheme: Self.scheme)

        web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.isOpaque = false
        web.backgroundColor = Self.bg
        web.scrollView.backgroundColor = Self.bg
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsBackForwardNavigationGestures = false
        web.allowsLinkPreview = false
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)

        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: g.topAnchor),
            web.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: g.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: g.trailingAnchor)
        ])

        let edge = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(edgeBack(_:)))
        edge.edges = .left
        view.addGestureRecognizer(edge)

        web.load(URLRequest(url: Self.home))
    }

    @objc private func edgeBack(_ g: UIScreenEdgePanGestureRecognizer) {
        guard g.state == .ended else { return }
        web.evaluateJavaScript("(function(){try{return !!(window.kgBack&&window.kgBack());}catch(e){return false;}})()", completionHandler: nil)
    }

    // 앱 안 파일만 열고, https 링크(개인정보처리방침)는 사파리로
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let u = action.request.url, let s = u.scheme?.lowercased() else { decisionHandler(.cancel); return }
        if s == Self.scheme || s == "about" || s == "data" || s == "blob" { decisionHandler(.allow); return }
        if s == "https" || s == "mailto" { UIApplication.shared.open(u) }
        decisionHandler(.cancel)
    }

    // 3D 메모리가 모자라 화면이 꺼지면 다시 열기
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.load(URLRequest(url: Self.home))
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url, u.scheme?.lowercased() == "https" { UIApplication.shared.open(u) }
        return nil
    }
}
