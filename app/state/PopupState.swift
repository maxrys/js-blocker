
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI
import SafariServices

@MainActor final class PopupState: ObservableObject {

    static let TIMER_DELAY: Double = 1.0

    static public private(set) var shared = PopupState()

    @Published var page: SFSafariPage? = nil
    @Published var domain: CurrentDomainName? = nil
    @Published var match: MatchType? = nil

    @Published var ruleExact: String = ""
    @Published var rulesWildcard: [String] = []
    @Published var rulesWildcardSelected: Set<Int> = []
    @Published var rulesWildcardDisabled: Set<Int> = []

    @Published var lifetime: TimeInterval? = nil
    @Published var expireStatus: ExpireStatus = .notSetted

    @Published var scripts     = Matrix2dArrOfStr() /* [CurrentDomainName: [FrameDomainName:    [URLString]]] */
    @Published var scriptsIsOn = Matrix2dSetOfStr() /* [CurrentDomainName: [FrameDomainName: Set<URLString>]] */

    private var timer: Timer.Custom!

    private /* singleton */ init() {
        self.timer = Timer.Custom(
            repeats: .infinity,
            delay: Self.TIMER_DELAY,
            onTick: self.onTimerTick
        )
    }

    public func initEmpty() {
        self.page = nil
        self.domain = nil
        self.match = nil
        self.ruleExact = ""
        self.rulesWildcard = []
        self.rulesWildcardSelected = []
        self.rulesWildcardDisabled = []
        self.expireStatus = .notSetted
        self.lifetime = nil
    }

    public func onChangePageAndDomain(_ page: SFSafariPage, _ domain: DomainName) {
        self.page = page
        self.domain = domain
        self.ruleExact = domain.decodePunycode()
        self.rulesWildcard = ([domain] + domain.topDomains(isDeleteTLD: true)).reduce(into: [String]()) { result, domain in
            result.append("*." + domain.decodePunycode())
        }
        self.jsGetScripts()
        if let match = self.match {
            switch match {
                case .noOneScript                : ScriptsCart   .resetIsOn()
                case .exactScript   (let item, _): ScriptsManager.resetIsOn(for: item.name); ScriptsManager.loadIsOn(for: item.name)
                case .wildcardScript(let item, _): ScriptsManager.resetIsOn(for: item.name); ScriptsManager.loadIsOn(for: item.name)
                default: break
            }
        }
    }

    public func onChangeMatch() {
        if let _      = self.page,
           let domain = self.domain {

            let allDomains: [DomainName] = [domain] + domain.topDomains(isDeleteTLD: true)

            let rulesWildcardSelected: Set<Int> = {
                if (allDomains.count == 1) {
                    return [0]
                }
                return AllowedDomains.selectDomainAndTopDomains(domain, types: [
                    MATCH_TYPE_STRING_WILDCARD,
                    MATCH_TYPE_STRING_WILDCARD_SCRIPT
                ]).reduce(into: Set<Int>()) { result, domainItem in
                    if let index = allDomains.firstIndex(of: domainItem.name) {
                        result.insert(index)
                    }
                }
            }()

            let rulesWildcardDisabled: Set<Int> = {
                AllowedDomains.selectDomainAndTopDomains(domain, types: [
                    MATCH_TYPE_STRING_EXACT,
                    MATCH_TYPE_STRING_EXACT_SCRIPT,
                    MATCH_TYPE_STRING_WILDCARD,
                    MATCH_TYPE_STRING_WILDCARD_SCRIPT,
                ]).reduce(into: Set<Int>()) { result, domainItem in
                    if let index = allDomains.firstIndex(of: domainItem.name) {
                        result.insert(index)
                    }
                }
            }()

            self.match = AllowedDomains.matchType(name: domain)
            self.rulesWildcardSelected = rulesWildcardSelected
            self.rulesWildcardDisabled = rulesWildcardDisabled
            self.expireStatus = self.match?.expireStatus ?? .notSetted
            self.lifetime = nil

            SFSafariApplication.reloadRules()
            self.jsSetMatch()

        } else {
            self.initEmpty()
        }
    }

    private func onTimerTick(timer: Timer.Custom) {
        let newExpireStatus = self.match?.expireStatus ?? .notSetted
        if (self.expireStatus != newExpireStatus) {
            self.expireStatus  = newExpireStatus
        }
        if case .expired = self.expireStatus {
            if case .success(let affected) = AllowedDomains.sanitize() {
                if (affected > 0) {
                    self.onChangeMatch()
                }
            }
        }
    }

    func jsGetScripts() {
        if let page   = self.page,
           let domain = self.domain {
                Logger.customLog("js:getScripts.request for \(domain)")
                page.dispatchMessageToScript(
                    withName: "js:getScripts.request",
                    userInfo: [
                        "domain": domain
                    ]
                )
        } else {
            Logger.customLog("jsGetScripts(): Page not found")
        }
    }

    func jsSetMatch() {
        if let page   = self.page,
           let domain = self.domain,
           let match  = self.match {
                let matchJSONValue = match.strictJSON
                Logger.customLog("js:setMatch for \(domain): \(matchJSONValue)")
                page.dispatchMessageToScript(
                    withName: "js:setMatch",
                    userInfo: [
                        "domain": domain,
                        "match" : matchJSONValue
                    ]
                )
        } else {
            Logger.customLog("jsSetMatch(): Page not found")
        }
    }

}
