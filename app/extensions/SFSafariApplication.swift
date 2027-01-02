
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SafariServices

extension SFSafariApplication {

    static func reloadRules() {
        if (WITH_RULES_EXTENSION) {
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: EXTENSION_RULES_NAME, completionHandler: { error in
                if let error = error {
                    Logger.customLog("Error reload blocking rules: \(error)")
                } else {
                    Task { @MainActor in
                        let items = AllowedDomains.selectAll()
                        let JSON = String(data: items.blockingRulesJSON, encoding: .utf8)
                        Logger.customLog("Reload blocking rules: \(JSON ?? NOT_APPLICABLE)")
                    }
                }
            })
        }
    }

    /* usage:
    =====================================================================
        SFSafariApplication.domainCurrentGetWithCompletionHandler(
            completionHandler: { host in
                Task { // or "DispatchQueue.main.async"
                    print(host)
                }
            }
        )
    --------------------------------------------------------------------- */

    static func domainCurrentGetWithCompletionHandler(completionHandler: @Sendable @escaping (String?) -> Void) {
        SFSafariApplication.getActiveWindow(completionHandler: { window in
            window?.getActiveTab(completionHandler: { tab in
                tab?.getActivePage(completionHandler: { page in
                    page?.getPropertiesWithCompletionHandler({ properties in
                        let host = properties?.url?.host
                        Task { @MainActor in
                            completionHandler(
                                host
                            )
                        }
                    })
                })
            })
        })
    }

    /* usage:
    =====================================================================
        Task { // or "DispatchQueue.main.async"
            if let host = await SFSafariApplication.domainCurrentGet() {
                print(host)
            }
        }
    --------------------------------------------------------------------- */

    static func domainCurrentGet() async -> DomainName? {
        let windows = await SFSafariApplication.activeWindow()
        let tab = await windows?.activeTab()
        let page = await tab?.activePage()
        let properties = await page?.properties()
        let url = properties?.url
        let host = url?.host
        return host
    }

    static func pageCurrentReload() async {
        let windows = await SFSafariApplication.activeWindow()
        let tab = await windows?.activeTab()
        let page = await tab?.activePage()
        page?.reload()
    }

    static func pageCurrentGet() async -> SFSafariPage? {
        let windows = await SFSafariApplication.activeWindow()
        let tab = await windows?.activeTab()
        let page = await tab?.activePage()
        return page
    }

}
