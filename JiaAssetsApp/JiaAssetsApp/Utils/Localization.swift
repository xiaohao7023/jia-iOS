import Foundation
import SwiftUI

// MARK: - String Extension
extension String {
    var localized: String {
        let savedLang = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        let targetLang = savedLang == "auto" ? (Locale.current.language.languageCode?.identifier ?? "en") : savedLang
        
        if targetLang.hasPrefix("zh") {
            if let path = Bundle.main.path(forResource: "zh-Hans", ofType: "lproj"),
               let bundle = Bundle(path: path) {
                return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
            }
        }
        
        if let path = Bundle.main.path(forResource: "en", ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
        }
        
        return NSLocalizedString(self, bundle: Bundle.main, comment: "")
    }
    
    func localized(with arguments: CVarArg...) -> String {
        return String(format: self.localized, arguments: arguments)
    }
}

// MARK: - Localization Keys
enum L10n {
    // MARK: - Common
    enum Common {
        static let save = "common.save"
        static let cancel = "common.cancel"
        static let delete = "common.delete"
        static let close = "common.close"
        static let confirm = "common.confirm"
        static let done = "common.done"
        static let edit = "common.edit"
        static let add = "common.add"
        static let selected = "common.selected"
        static let tapToSelect = "common.tap_to_select"
        static let settings = "common.settings"
        static let next = "common.next"
        static let skip = "common.skip"
        static let start = "common.start"
        static let loading = "common.loading"
        static let error = "common.error"
        static let success = "common.success"
    }
    
    // MARK: - Home
    enum Home {
        static let totalAssets = "home.total_assets"
        static let recordDays = "home.record_days"
        static let recordDaysEmpty = "home.record_days_empty"
        static let localStorage = "home.local_storage"
        static let addAsset = "home.add_asset"
        static let updateAsset = "home.update_asset"
        static let categories = "home.categories"
        static let donate = "home.donate"
        static let noData = "home.no_data"
    }
    
    // MARK: - Category
    enum Category {
        static let cash = "category.cash"
        static let fixed = "category.fixed"
        static let investment = "category.investment"
        static let debt = "category.debt"
        static let percentageFormat = "category.percentage_format"
    }
    
    // MARK: - Chart
    enum Chart {
        static let trend = "chart.trend"
        static let composition = "chart.composition"
        static let all = "chart.all"
        static let noDistributionData = "chart.no_distribution_data"
        static let simulatedData = "chart.simulated_data"
        static let now = "chart.now"
        static let future = "chart.future"
    }
    
    // MARK: - Asset
    enum Asset {
        static let name = "asset.name"
        static let amount = "asset.amount"
        static let currentAmount = "asset.current_amount"
        static let updateTo = "asset.update_to"
        static let notes = "asset.notes"
        static let addTitle = "asset.add_title"
        static let editTitle = "asset.edit_title"
        static let type = "asset.type"
        static let subtype = "asset.subtype"
        static let history = "asset.history"
        static let noHistory = "asset.no_history"
        static let created = "asset.created"
        static let updated = "asset.updated"
        static let updatedAt = "asset.updated_at"
        static let deleteConfirm = "asset.delete_confirm"
        static let enterAmount = "asset.enter_amount"
        static let enterName = "asset.enter_name"
        static let unnamed = "asset.unnamed"
        static let addFirst = "asset.add_first"
    }
    
    // MARK: - Settings
    enum Settings {
        static let title = "settings.title"
        static let showAmount = "settings.show_amount"
        static let showAmountOn = "settings.show_amount_on"
        static let showAmountOff = "settings.show_amount_off"
        static let checkup = "settings.checkup"
        static let checkupSubtitle = "settings.checkup_subtitle"
        static let guide = "settings.guide"
        static let guideSubtitle = "settings.guide_subtitle"
        static let dataManagement = "settings.data_management"
        static let exportBackup = "settings.export_backup"
        static let exportBackupSubtitle = "settings.export_backup_subtitle"
        static let importBackup = "settings.import_backup"
        static let importBackupSubtitle = "settings.import_backup_subtitle"
        static let language = "settings.language"
        static let languageSubtitle = "settings.language_subtitle"
        static let currency = "settings.currency"
        static let currencySubtitle = "settings.currency_subtitle"
        static let deleteAllData = "settings.delete_all_data"
        static let deleteAllDataSubtitle = "settings.delete_all_data_subtitle"
        static let privacyPolicy = "settings.privacy_policy"
        static let about = "settings.about"
        static let info = "settings.info"
        static let subscription = "settings.subscription"
        static let proFeatureSubtitle = "settings.pro_feature_subtitle"
        static let exportFailed = "settings.export_failed"
        static let importFailed = "settings.import_failed"
    }
    
    // MARK: - Language
    enum Language {
        static let title = "language.title"
        static let chinese = "language.chinese"
        static let english = "language.english"
    }
    
    // MARK: - Guide
    enum Guide {
        static let welcomeTo = "guide.welcome_to"
        static let appName = "guide.app_name"
        static let tagline = "guide.tagline"
        static let bullet1 = "guide.bullet1"
        static let bullet2 = "guide.bullet2"
        static let bullet3 = "guide.bullet3"
        static let valueTitle = "guide.value_title"
        static let valueDesc = "guide.value_desc"
        static let ctaButton = "guide.cta_button"
        static let skipButton = "guide.skip_button"
    }
    
    // MARK: - Checkup
    enum Checkup {
        static let title = "checkup.title"
        static let welcomeTitle = "checkup.welcome_title"
        static let welcomeDesc = "checkup.welcome_desc"
        static let start = "checkup.start"
        static let skip = "checkup.skip"
        static let progressFormat = "checkup.progress_format"
        static let sliderHint = "checkup.slider_hint"
        static let next = "checkup.next"
        static let useLocalData = "checkup.use_local_data"
        static let reportTitle = "checkup.report_title"
        static let currentStatus = "checkup.current_status"
        static let assetStructure = "checkup.asset_structure"
        static let nextSteps = "checkup.next_steps"
        static let startRecording = "checkup.start_recording"
        static let viewDemo = "checkup.view_demo"
        static let subscribeTrialTitle = "checkup.subscribe_trial_title"
        static let subscribeTrialSubtitle = "checkup.subscribe_trial_subtitle"
        static let startRecordingFree = "checkup.start_recording_free"
        static let totalAssets = "checkup.total_assets"
        static let totalDebt = "checkup.total_debt"
        static let netAssets = "checkup.net_assets"
        static let debtRatio = "checkup.debt_ratio"
        static let estimateTip = "checkup.estimate_tip"
        static let localEstimateTip = "checkup.local_estimate_tip"
        static let bridgeTitle = "checkup.bridge_title"
        static let bridgeBalanced = "checkup.bridge_balanced"
        static let bridgeConservative = "checkup.bridge_conservative"
        static let bridgeGrowth = "checkup.bridge_growth"
        static let bridgeTight = "checkup.bridge_tight"
        static let bridgePressure = "checkup.bridge_pressure"
        
        // Questions
        static let questionCash = "checkup.question_cash"
        static let questionInvest = "checkup.question_invest"
        static let questionFixed = "checkup.question_fixed"
        static let questionDebt = "checkup.question_debt"
    }
    
    // MARK: - Checkup Styles
    enum CheckupStyle {
        static let pressureLabel = "checkup_style.pressure_label"
        static let pressureDesc = "checkup_style.pressure_desc"
        static let tightLabel = "checkup_style.tight_label"
        static let tightDesc = "checkup_style.tight_desc"
        static let conservativeLabel = "checkup_style.conservative_label"
        static let conservativeDesc = "checkup_style.conservative_desc"
        static let growthLabel = "checkup_style.growth_label"
        static let growthDesc = "checkup_style.growth_desc"
        static let balancedLabel = "checkup_style.balanced_label"
        static let balancedDesc = "checkup_style.balanced_desc"
    }
    
    // MARK: - Checkup Options
    enum CheckupOption {
        static let fixedNone = "checkup_option.fixed_none"
        static let fixedLow = "checkup_option.fixed_low"
        static let fixedMid = "checkup_option.fixed_mid"
        static let fixedHigh = "checkup_option.fixed_high"
        static let debtNone = "checkup_option.debt_none"
        static let debtLow = "checkup_option.debt_low"
        static let debtMid = "checkup_option.debt_mid"
        static let debtHigh = "checkup_option.debt_high"
    }
    
    // MARK: - Checkup Summary
    enum CheckupSummary {
        static let pressure = "checkup_summary.pressure"
        static let tight = "checkup_summary.tight"
        static let conservative = "checkup_summary.conservative"
        static let growth = "checkup_summary.growth"
        static let balanced = "checkup_summary.balanced"
        static let balancedNoInvest = "checkup_summary.balanced_no_invest"
    }
    
    // MARK: - Checkup Insight
    enum CheckupInsight {
        static let pressure = "checkup_insight.pressure"
        static let tight = "checkup_insight.tight"
        static let conservative = "checkup_insight.conservative"
        static let growth = "checkup_insight.growth"
        static let balanced = "checkup_insight.balanced"
        static let balancedNoInvest = "checkup_insight.balanced_no_invest"
    }
    
    // MARK: - Checkup Advice
    enum CheckupAdvice {
        static let pressure1 = "checkup_advice.pressure1"
        static let pressure2 = "checkup_advice.pressure2"
        static let pressure3 = "checkup_advice.pressure3"
        static let tight1 = "checkup_advice.tight1"
        static let tight2 = "checkup_advice.tight2"
        static let tight3 = "checkup_advice.tight3"
        static let conservative1 = "checkup_advice.conservative1"
        static let conservative2 = "checkup_advice.conservative2"
        static let conservative3 = "checkup_advice.conservative3"
        static let growth1 = "checkup_advice.growth1"
        static let growth2 = "checkup_advice.growth2"
        static let growth3 = "checkup_advice.growth3"
        static let balanced1 = "checkup_advice.balanced1"
        static let balanced2 = "checkup_advice.balanced2"
        static let balanced3 = "checkup_advice.balanced3"
    }
    
    // MARK: - Trend
    enum Trend {
        static let pointTitle = "trend.point_title"
        static let time = "trend.time"
        static let category = "trend.category"
        static let amount = "trend.amount"
    }
    
    // MARK: - About
    enum About {
        static let title = "about.title"
        static let appName = "about.app_name"
        static let version = "about.version"
        static let developer = "about.developer"
        static let copyright = "about.copyright"
        static let contact = "about.contact"
        static let contactSubtitle = "about.contact_subtitle"
    }
    
    // MARK: - DeleteConfirm
    enum DeleteConfirm {
        static let title = "delete_confirm.title"
        static let message = "delete_confirm.message"
        static let confirm = "delete_confirm.confirm"
    }
    
    // MARK: - Notification
    enum Notification {
        static let title = "notification.title"
        static let body = "notification.body"
        static let reminder = "notification.reminder"
        static let enabled = "notification.enabled"
        static let disabled = "notification.disabled"
        static let selectTime = "notification.select_time"
        static let selectWeekday = "notification.select_weekday"
        static let everyWeek = "notification.every_week"
    }
    
    // MARK: - Subtype
    enum Subtype {
        // Cash
        static let savingsAccount = "subtype.savings_account"
        static let timeDeposit = "subtype.time_deposit"
        static let digitalWallet = "subtype.digital_wallet"
        static let cash = "subtype.cash"
        static let creditCard = "subtype.credit_card"
        static let prepaid = "subtype.prepaid"
        static let receivable = "subtype.receivable"
        static let otherCash = "subtype.other_cash"
        
        // Fixed
        static let primaryHome = "subtype.primary_home"
        static let investmentProperty = "subtype.investment_property"
        static let vehicle = "subtype.vehicle"
        static let homeEquipment = "subtype.home_equipment"
        static let jewelry = "subtype.jewelry"
        static let collectibles = "subtype.collectibles"
        static let productionEquipment = "subtype.production_equipment"
        static let landRights = "subtype.land_rights"
        static let otherFixed = "subtype.other_fixed"
        
        // Investment
        static let stock = "subtype.stock"
        static let fund = "subtype.fund"
        static let bond = "subtype.bond"
        static let bankProduct = "subtype.bank_product"
        static let insurance = "subtype.insurance"
        static let crypto = "subtype.crypto"
        static let trust = "subtype.trust"
        static let privateEquity = "subtype.private_equity"
        static let preciousMetals = "subtype.precious_metals"
        static let fx = "subtype.fx"
        static let otherInvestment = "subtype.other_investment"
        
        // Debt
        static let mortgage = "subtype.mortgage"
        static let carLoan = "subtype.car_loan"
        static let creditDebt = "subtype.credit_debt"
        static let consumerLoan = "subtype.consumer_loan"
        static let personalLoan = "subtype.personal_loan"
        static let otherDebt = "subtype.other_debt"
    }
    
    // MARK: - Unit
    enum Unit {
        static let wan = "unit.wan"
        static let yi = "unit.yi"
        static let qianwan = "unit.qianwan"
        static let baiwan = "unit.baiwan"
        static let shiwan = "unit.shiwan"
        static let shiYi = "unit.shi_yi"
    }
    
    // MARK: - Subscription
    enum Subscription {
        static let title = "subscription.title"
        static let headerTitle = "subscription.header_title"
        static let headerSubtitle = "subscription.header_subtitle"
        static let featureUnlimited = "subscription.feature_unlimited"
        static let featureCharts = "subscription.feature_charts"
        static let featureExport = "subscription.feature_export"
        static let activeTitle = "subscription.active_title"
        static let activeShort = "subscription.active_short"
        static let upgradeShort = "subscription.upgrade_short"
        static let inTrial = "subscription.in_trial"
        static let renewsOn = "subscription.renews_on"
        static let trialHint = "subscription.trial_hint"
        static let trialBadge = "subscription.trial_badge"
        static let unableToLoad = "subscription.unable_to_load"
        static let restore = "subscription.restore"
        static let manage = "subscription.manage"
        static let manageHint = "subscription.manage_hint"
        static let openAppStore = "subscription.open_app_store"
        static let termsHint = "subscription.terms_hint"
        static let statusActive = "subscription.status_active"
        static let purchaseSuccessTitle = "subscription.purchase_success_title"
        static let purchaseSuccessMessage = "subscription.purchase_success_message"
        static let restoredTitle = "subscription.restored_title"
        static let restoredMessage = "subscription.restored_message"
        static let periodWeek = "subscription.period_week"
        static let periodDays = "subscription.period_days"
        static let periodMonth = "subscription.period_month"
        static let periodMonths = "subscription.period_months"
        static let periodYear = "subscription.period_year"
        static let periodYears = "subscription.period_years"
        static let periodUnknown = "subscription.period_unknown"
        static let tipTitle = "subscription.tip_title"
        static let tipCta = "subscription.tip_cta"
        static let tipDismiss = "subscription.tip_dismiss"
        static let bestValueBadge = "subscription.best_value_badge"
        static let trial7Days = "subscription.trial7_days"
        static let yearlyDesc = "subscription.yearly_desc"
        static let checkupProTitle = "subscription.checkup_pro_title"
        static let checkupProDesc = "subscription.checkup_pro_desc"
        static let benefitsTitle = "subscription.benefits_title"
        static let benefitUnlimited = "subscription.benefit_unlimited"
        static let benefitReminders = "subscription.benefit_reminders"
        static let benefitCharts = "subscription.benefit_charts"
        static let benefitExport = "subscription.benefit_export"
        static let benefitBackup = "subscription.benefit_backup"
        static let termsOfService = "subscription.terms_of_service"
        static let privacyPolicy = "subscription.privacy_policy"
        static let philosophyTitle = "subscription.philosophy_title"
        static let philosophyDesc = "subscription.philosophy_desc"
        static let bannerTitle = "subscription.banner_title"
        static let bannerSubtitle = "subscription.banner_subtitle"
    }
}
