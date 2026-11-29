//
//  STWKWebViewDemoController.swift
//  STViewCapture
//
//  Created by chenxing.cx on 15/10/28.
//  Copyright © 2015年 startry.com All rights reserved.
//

import UIKit
import WebKit

class STWKWebViewDemoController: UIViewController {
    
    var webView: WKWebView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.red
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Capture", style: UIBarButtonItemStyle.plain, target: self, action: #selector(STWKWebViewDemoController.didCaptureBtnClicked(_:)))
        
        webView = WKWebView(frame: self.view.bounds)
        let url = URL(string: "http://www.startry.com")
        let request = URLRequest(url: url!)
        if DemoSmokeTest.usesWebFixture {
            webView?.loadHTMLString(DemoSmokeTest.html, baseURL: nil)
        } else {
            _ = webView?.load(request)
        }
        
        view.addSubview(webView!)
    }

//    override func viewWillAppear(animated: Bool) {
//        self.navigationController?.setNavigationBarHidden(true, animated: animated)
//    }
    
//    override func viewDidAppear(animated: Bool) {
//        super.viewDidAppear(animated)
//        self.didCaptureBtnClicked(nil)
//    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
//        webView?.frame = self.view.bounds
    }
    
    // MARK: Events
    @objc func didCaptureBtnClicked(_ button: UIButton?){
        
        webView?.swContentCapture({ (capturedImage) -> Void in
            DemoSmokeTest.record(capturedImage)
            
            if !DemoSmokeTest.skipsPhotoLibrary {
                UIImageWriteToSavedPhotosAlbum(capturedImage!, self, nil, nil)
            }

            let vc = ImageViewController(image: capturedImage!)
            self.navigationController?.pushViewController(vc, animated: true)
        })
        
//        webView?.swContentScrollCapture({ (capturedImage) -> Void in
//            UIImageWriteToSavedPhotosAlbum(capturedImage!, self, nil, nil)
//            
//            let vc = ImageViewController(image: capturedImage!)
//            self.navigationController?.pushViewController(vc, animated: true)
//        })
    }
}
