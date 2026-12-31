import SwiftUI

// All copy lives here, keyed by the in-app language setting, so switching
// language is instant and needs no relaunch. Arabic is the default voice.

struct L10n {
    let lang: Lang

    private func t(_ ar: String, _ en: String) -> String {
        lang == .ar ? ar : en
    }

    // MARK: Hero
    var appName: String { t("هدية لغريب", "Gift for a Stranger") }
    var headline: String { t("هدية من غريب،\nلقلبٍ لا يعرفه", "A gift from a stranger,\nfor a heart they don't know") }
    var subline: String {
        t("كلمة طيبة أو دعوة صادقة من شخص لا يعرفك ولا تعرفه. هدية واحدة كل يوم، بلا أسماء وبلا حسابات.",
          "A kind word or a sincere prayer from someone who doesn't know you, and whom you'll never meet. One gift a day — no names, no accounts.")
    }
    var openGift: String { t("افتح هديتك", "Open your gift") }
    var openingGift: String { t("جارٍ فتح الظرف…", "Opening the envelope…") }
    var readAgain: String { t("اقرأ هدية اليوم من جديد", "Read today's gift again") }
    var openedTodayNote: String {
        t("فتحت هديتك اليوم. غدًا تصلك هدية جديدة من غريب آخر.",
          "You've opened your gift today. Tomorrow, a new one arrives from another stranger.")
    }
    var emptyQueueTitle: String { t("لا هدايا بانتظارك الآن", "No gifts are waiting right now") }
    var emptyQueueBody: String {
        t("كل الهدايا وجدت أصحابها. اترك هدية منك، وعد غدًا فقد تكون هناك هدية بانتظارك.",
          "Every gift has found its person. Leave one of your own, and come back tomorrow — one may be waiting for you.")
    }
    var checkAgain: String { t("تحقق من جديد", "Check again") }
    var loadingNote: String { t("نبحث عن هدية بانتظارك…", "Looking for a gift waiting for you…") }
    var offlineTitle: String { t("تعذّر الاتصال", "Couldn't connect") }
    var offlineBody: String {
        t("تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى. هديتك لن تضيع.",
          "Check your internet connection and try again. Your gift won't be lost.")
    }
    var retry: String { t("حاول مجددًا", "Try again") }
    var rateLimited: String {
        t("حاولت كثيرًا في وقت قصير. انتظر قليلًا ثم حاول من جديد.",
          "That's a lot of tries in a short time. Wait a little, then try again.")
    }
    var genericError: String {
        t("حدث خطأ غير متوقع. حاول مرة أخرى بعد قليل.",
          "Something unexpected happened. Please try again in a little while.")
    }

    // MARK: Leave a gift
    var leaveGiftTitle: String { t("اترك هدية لغريب", "Leave a gift for a stranger") }
    var leaveGiftBody: String {
        t("اكتب كلمة تصل إلى شخص لا تعرفه، في يوم قد يحتاجها فيه.",
          "Write something that will reach a person you don't know, on a day they may need it.")
    }
    var leaveGiftButton: String { t("اكتب هديتك", "Write your gift") }
    var sentTodayTitle: String { t("هديتك في طريقها", "Your gift is on its way") }
    var sentTodayBody: String {
        t("تركت هدية اليوم، وستصل إلى غريب ما. غدًا يمكنك ترك هدية جديدة.",
          "You've left a gift today, and it will reach some stranger. Tomorrow you can leave another.")
    }

    // MARK: How it works
    var howItWorks: String { t("كيف تعمل؟", "How it works") }
    var step1Title: String { t("افتح ظرفك", "Open your envelope") }
    var step1Body: String {
        t("كل يوم تصلك هدية واحدة تركها غريب قبلك: كلمة طيبة، أو دعوة، أو كود خصم.",
          "Each day you receive one gift left by a stranger before you: a kind word, a prayer, or a discount code.")
    }
    var step2Title: String { t("اترك هديتك", "Leave your gift") }
    var step2Body: String {
        t("اكتب شيئًا لطيفًا لغريب آخر. بلا اسم، وبلا أي معلومة عنك.",
          "Write something kind for another stranger. No name, and nothing about you.")
    }
    var step3Title: String { t("وعد غدًا", "Come back tomorrow") }
    var step3Body: String {
        t("هدية جديدة كل يوم. لا تعرف من أرسلها، ولا يعرف من وصلته هديتك.",
          "A new gift every day. You never know who sent it, and they never know who received yours.")
    }

    // MARK: Privacy card / footer
    var privacyCardTitle: String { t("مجهول تمامًا", "Completely anonymous") }
    var privacyCardBody: String {
        t("لا حسابات، لا أسماء، لا بريد إلكتروني. لا نعرف من أنت، ولا يعرف أحد أن الهدية منك.",
          "No accounts, no names, no email. We don't know who you are, and no one knows a gift came from you.")
    }
    var madeWithKindness: String { t("صُنع بلطف، لغرباء لا نعرفهم", "Made with kindness, for strangers we'll never meet") }
    var supportLabel: String { t("للدعم", "Support") }

    // MARK: Letter
    var letterGreeting: String { t("إلى غريبٍ ما،", "To a stranger,") }
    var fromStranger: String { t("— من غريب لا يعرفك", "— from a stranger who doesn't know you") }
    var report: String { t("إبلاغ", "Report") }
    var blockSender: String { t("حظر المُرسل", "Block sender") }
    var reportTitle: String { t("لماذا تبلّغ عن هذه الهدية؟", "Why are you reporting this gift?") }
    var reportAbuse: String { t("محتوى مسيء", "Abusive content") }
    var reportSpam: String { t("محتوى مزعج أو دعائي", "Spam or advertising") }
    var reportOther: String { t("سبب آخر", "Another reason") }
    var blockTitle: String { t("حظر هذا المُرسل؟", "Block this sender?") }
    var blockBody: String {
        t("لن تصلك أي هدية من هذا الشخص بعد اليوم، وسيصلنا بلاغ عن هذه الهدية لمراجعتها وإزالتها إن لزم.",
          "You will never receive a gift from this person again, and we'll review this gift and remove it if needed.")
    }
    var blockConfirm: String { t("حظر", "Block") }
    var cancel: String { t("إلغاء", "Cancel") }
    var reportThanksTitle: String { t("شكرًا لبلاغك", "Thank you for reporting") }
    var reportThanksBody: String {
        t("سنراجع هذه الهدية ونزيلها خلال أربع وعشرين ساعة إن خالفت قواعد اللطف.",
          "We'll review this gift and remove it within twenty-four hours if it breaks the kindness rules.")
    }
    var blockThanksTitle: String { t("تم الحظر", "Sender blocked") }
    var blockThanksBody: String {
        t("لن تصلك هدايا من هذا الشخص بعد اليوم. شكرًا لمساعدتنا على إبقاء المكان لطيفًا.",
          "You won't receive gifts from this person again. Thank you for keeping this place kind.")
    }
    var done: String { t("تم", "Done") }
    var thankButton: String { t("أسعدتني", "This made me happy") }
    var thankedNote: String {
        t("وصل شكرك إلى الغريب، دون أن يعرف من أنت.",
          "Your thanks reached the stranger, without them knowing who you are.")
    }
    var thankedNoteShort: String { t("وصل شكرك", "Thanks sent") }
    var shareGift: String { t("شارك الهدية", "Share this gift") }
    var shareCardFooter: String {
        t("هدية من غريب، عبر هدية لغريب", "A gift from a stranger, via Gift for a Stranger")
    }

    // MARK: Collection, streak, thanks received
    var collection: String { t("هداياي", "My gifts") }
    var collectionIntro: String {
        t("الهدايا التي وصلتك، محفوظة على جهازك فقط لتعود إليها متى احتجتها.",
          "The gifts that reached you, kept only on your device for the days you need them again.")
    }
    var collectionEmptyTitle: String { t("لا هدايا محفوظة بعد", "No saved gifts yet") }
    var collectionEmptyBody: String {
        t("حين تفتح أول هدية، ستجدها هنا بانتظارك دائمًا.",
          "When you open your first gift, it will wait for you here.")
    }
    var deleteGift: String { t("حذف الهدية", "Delete gift") }
    var deleteGiftTitle: String { t("حذف هذه الهدية؟", "Delete this gift?") }
    var deleteGiftBody: String {
        t("ستختفي من مجموعتك على هذا الجهاز، ولا يمكن استرجاعها.",
          "It will leave your collection on this device and can't be brought back.")
    }
    var deleteConfirm: String { t("حذف", "Delete") }
    func streakNote(_ days: Int) -> String {
        if lang == .ar {
            if days == 1 { return "يومك الأول من اللطف" }
            if days == 2 { return "يومان من اللطف على التوالي" }
            return "\(number(days)) أيام من اللطف على التوالي"
        }
        return days == 1 ? "Your first day of kindness"
                         : "\(days) days of kindness in a row"
    }
    var thanksReceivedTitle: String { t("هديتك أسعدت غريبًا", "Your gift made a stranger happy") }
    var thanksReceivedBody: String {
        t("شخص لا تعرفه قرأ كلماتك وابتسم، وأرسل لك شكره دون أسماء.",
          "Someone you don't know read your words, smiled, and sent their thanks — no names, either way.")
    }

    /// Western digits in English, Arabic-Indic digits in Arabic copy.
    func number(_ value: Int) -> String {
        guard lang == .ar else { return String(value) }
        let digits: [Character] = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
        return String(String(value).map { ch in
            ch.wholeNumberValue.map { digits[$0] } ?? ch
        })
    }
    var close: String { t("إغلاق", "Close") }
    var nowLeaveYours: String { t("والآن، اترك هدية لغريب آخر", "Now, leave a gift for another stranger") }

    // MARK: Categories
    func categoryName(_ category: GiftCategory) -> String {
        switch category {
        case .kind: return t("كلمة طيبة", "Kind word")
        case .dua: return t("دعوة", "A prayer for you")
        case .code: return t("كود خصم", "Discount code")
        case .other: return t("أخرى", "Something else")
        }
    }

    // MARK: Composer
    var composeTitle: String { t("هديتك لغريب", "Your gift to a stranger") }
    var composeIntro: String {
        t("اختر نوع الهدية، واكتبها كما تحب أن تصلك.",
          "Choose the kind of gift, and write it the way you'd like to receive it.")
    }
    func composePlaceholder(_ category: GiftCategory) -> String {
        switch category {
        case .kind:
            return t("اكتب كلمة طيبة لشخص لا تعرفه…", "Write a kind word for someone you don't know…")
        case .dua:
            return t("اكتب دعوة صادقة لغريب ما…", "Write a sincere prayer for some stranger…")
        case .code:
            return t("اكتب كود الخصم واسم المتجر…", "Write the discount code and the store's name…")
        case .other:
            return t("اكتب هديتك…", "Write your gift…")
        }
    }
    var guidelines: String {
        t("بلا أسماء، بلا أرقام أو حسابات تواصل، بلا روابط. فقط لطف.",
          "No names, no phone numbers or social accounts, no links. Just kindness.")
    }
    var sendGift: String { t("أرسل الهدية", "Send the gift") }
    var sending: String { t("جارٍ الإرسال…", "Sending…") }
    var sentTitle: String { t("وصلت هديتك إلى الظرف", "Your gift is sealed") }
    var sentBody: String {
        t("ستصل إلى غريب لا تعرفه، في يومه المناسب. شكرًا للطفك.",
          "It will reach a stranger you don't know, on the day they need it. Thank you for your kindness.")
    }
    var alreadySentTitle: String { t("تركت هدية اليوم", "You've left today's gift") }
    var alreadySentBody: String {
        t("هدية واحدة كل يوم، حتى يصل اللطف إلى الجميع. عد غدًا لترك هدية جديدة.",
          "One gift a day, so the kindness reaches everyone. Come back tomorrow to leave another.")
    }
    var blockedSend: String {
        t("لا يمكنك إرسال الهدايا من هذا الجهاز بعد الآن، لأن هدايا سابقة خالفت قواعد اللطف.",
          "You can no longer send gifts from this device, because earlier gifts broke the kindness rules.")
    }

    func moderationMessage(reason: String) -> String {
        switch reason {
        case "profanity":
            return t("في هديتك كلمات لا تناسب هذا المكان. عدّلها بلطف وحاول مجددًا.",
                     "Your gift contains words that don't belong here. Soften them and try again.")
        case "contact_info":
            return t("لا يمكن أن تحتوي الهدية على رقم أو بريد أو حساب تواصل. احذفه وحاول مجددًا.",
                     "A gift can't contain a phone number, email, or social account. Remove it and try again.")
        case "link":
            return t("لا يمكن أن تحتوي الهدية على روابط. احذف الرابط وحاول مجددًا.",
                     "A gift can't contain links. Remove the link and try again.")
        case "too_short":
            return t("هديتك قصيرة جدًا. اكتب جملة كاملة تصل إلى القلب.",
                     "Your gift is a little too short. Write a full sentence that reaches the heart.")
        case "too_long":
            return t("هديتك أطول من المسموح. اختصرها قليلًا وحاول مجددًا.",
                     "Your gift is longer than allowed. Shorten it a little and try again.")
        default:
            return t("لم نتمكن من قبول هذه الهدية. عدّلها وحاول مجددًا.",
                     "We couldn't accept this gift. Edit it and try again.")
        }
    }

    // MARK: Agreement gate
    var agreementTitle: String { t("قبل أن ترسل أول هدية", "Before you send your first gift") }
    var agreementIntro: String {
        t("هذا المكان يقوم على اللطف. بإرسالك هدية، أنت توافق على ما يلي:",
          "This place runs on kindness. By sending a gift, you agree to the following:")
    }
    var agreementPoints: [String] {
        [
            t("لا محتوى مسيئًا أو بذيئًا أو يحض على الكراهية أو الأذى.",
              "No abusive, obscene, hateful, or harmful content."),
            t("لا معلومات تواصل ولا روابط ولا إعلانات.",
              "No contact details, links, or advertising."),
            t("تخضع الهدايا لمراجعة تلقائية، ويمكن الإبلاغ عن أي هدية وحظر مُرسلها.",
              "Gifts pass an automatic review, and any gift can be reported and its sender blocked."),
            t("نزيل المحتوى المخالف خلال أربع وعشرين ساعة، وقد نمنع الأجهزة المخالفة من الإرسال.",
              "We remove content that breaks these rules within twenty-four hours, and may stop offending devices from sending."),
        ]
    }
    var agreementCheckbox: String {
        t("أوافق على شروط الاستخدام وأتعهد بأن تكون هديتي لطيفة.",
          "I agree to the terms and promise my gift will be kind.")
    }
    var agreementButton: String { t("أوافق، تابع", "I agree, continue") }
    var readFullTerms: String { t("اقرأ الشروط كاملة", "Read the full terms") }

    // MARK: Plus / shop / designs / tips / ads
    var shop: String { t("المتجر", "Shop") }
    var plusName: String { t("الظرف الذهبي", "Gift Plus") }
    var plusTagline: String {
        t("لطف أكثر، كل يوم", "More kindness, every day")
    }
    var plusBenefits: [String] {
        [
            t("هدية إضافية تفتحها كل يوم، وهدية إضافية ترسلها",
              "One extra gift to open and one extra to send, every day"),
            t("اختر نوع الهدية التي تصلك: دعوة، كلمة طيبة، أو كود خصم",
              "Choose what reaches you: a prayer, a kind word, or a discount code"),
            t("هدايا أطول، حتى خمسمئة حرف",
              "Longer gifts, up to five hundred characters"),
            t("تصميم الظرف الذهبي مشمول",
              "The gold envelope design included"),
            t("بلا إعلانات أبدًا", "No ads, ever"),
        ]
    }
    var plusMonthly: String { t("شهري", "Monthly") }
    var plusYearly: String { t("سنوي", "Yearly") }
    var plusYearlyNote: String { t("تجربة مجانية ٧ أيام", "7-day free trial") }
    var designPackName: String { t("حزمة التصاميم", "Design pack") }
    var ramadanPackName: String { t("حزمة رمضان", "Ramadan pack") }
    var extraOpensName: String { t("٥ فتحات إضافية", "5 extra opens") }
    var perMonth: String { t("شهريًا", "per month") }
    var perYear: String { t("سنويًا", "per year") }
    var subscribe: String { t("اشترك", "Subscribe") }
    var plusActive: String { t("الظرف الذهبي مفعّل", "Gift Plus is active") }
    var plusActiveBody: String {
        t("شكرًا لدعمك. هداياك الإضافية وتصميمك الذهبي بانتظارك كل يوم.",
          "Thank you for your support. Your extra gifts and gold design are waiting every day.")
    }
    var manageSubscription: String { t("إدارة الاشتراك", "Manage subscription") }
    var restorePurchases: String { t("استعادة المشتريات", "Restore purchases") }
    var subscriptionTerms: String {
        t("يتجدد الاشتراك تلقائيًا ما لم يُلغَ قبل نهاية الفترة الحالية بأربع وعشرين ساعة على الأقل. يُخصم المبلغ من حساب Apple عند تأكيد الشراء، ويمكنك إدارة الاشتراك أو إلغاءه من إعدادات حسابك.",
          "The subscription renews automatically unless cancelled at least twenty-four hours before the current period ends. Payment is charged to your Apple Account at confirmation, and you can manage or cancel in your account settings.")
    }
    var designsTitle: String { t("تصاميم الأظرف", "Envelope designs") }
    var designsIntro: String {
        t("اختر ظرفًا يليق بهديتك. يرى الغريب تصميمك على الظرف والرسالة.",
          "Choose an envelope worthy of your gift. The stranger sees your design on the envelope and the letter.")
    }
    var designAllName: String { t("كل التصاميم", "All designs") }
    var designAllBody: String {
        t("كل تصاميم الأظرف، دفعة واحدة وللأبد",
          "Every envelope design, once and forever")
    }
    var owned: String { t("عندك", "Owned") }
    var includedWithPlus: String { t("مشمول مع الظرف الذهبي", "Included with Gift Plus") }
    var freeDesign: String { t("مجاني", "Free") }
    var chooseDesign: String { t("اختر تصميم الظرف", "Choose your envelope") }
    func designName(_ design: EnvelopeDesign) -> String {
        switch design {
        case .classic: return t("الكلاسيكي", "Classic")
        case .rose: return t("الوردي", "Rose")
        case .midnight: return t("منتصف الليل", "Midnight")
        case .gold: return t("الذهبي", "Gold")
        case .royal: return t("الملكي", "Royal")
        case .seasons: return t("الفصول", "Seasons")
        }
    }
    func designBody(_ design: EnvelopeDesign) -> String {
        switch design {
        case .classic: return t("كريمي وختم عنابي، كما بدأ كل شيء", "Cream and burgundy, where it all began")
        case .rose: return t("وردي ناعم وختم بلون الورد", "Soft blush with a rose seal")
        case .midnight: return t("كحلي عميق وقمر ذهبي", "Deep navy with a golden moon")
        case .gold: return t("ذهب وتاج، لهدية تليق بملك", "Gold and a crown, fit for royalty")
        case .royal: return t("بنفسجي ملكي بنجوم ذهبية", "Royal plum with golden stars")
        case .seasons: return t("يتبدل مع الفصول الأربعة", "Changes with the four seasons")
        }
    }
    var tipsTitle: String { t("ادعم الهدية", "Support the gift") }
    var tipsIntro: String {
        t("التطبيق مجاني وسيبقى. إن أسعدك، يمكنك ترك إكرامية صغيرة تبقي الأظرف مغلقة بالحب.",
          "The app is free and stays free. If it made you happy, a small tip keeps the envelopes sealed with love.")
    }
    func tipName(_ productID: String) -> String {
        switch productID {
        case ProductID.designPack: return designPackName
        case ProductID.designRamadan: return ramadanPackName
        case ProductID.extraOpens: return extraOpensName
        case ProductID.tipKind: return t("إكرامية لطيفة", "A kind tip")
        case ProductID.tipGenerous: return t("إكرامية كريمة", "A generous tip")
        default: return t("إكرامية من القلب", "A heartfelt tip")
        }
    }
    var priceUnavailable: String { t("غير متاح الآن", "Not available yet") }
    var loadingPrices: String { t("جارٍ تحميل الأسعار…", "Loading prices…") }
    func purchaseOutcomeText(_ outcome: PurchaseOutcome) -> String {
        switch outcome {
        case .success(let productID):
            if ProductID.tips.contains(productID) {
                return t("شكرًا من القلب. لطفك وصل.", "Thank you, from the heart. Your kindness arrived.")
            }
            return t("تم. شكرًا لدعمك اللطف.", "Done. Thank you for supporting the kindness.")
        case .pending:
            return t("الشراء بانتظار الموافقة. سيُفعّل عند اكتماله.",
                     "The purchase is pending approval and will activate when it completes.")
        case .cancelled:
            return t("أُلغي الشراء. لم يُخصم منك شيء.", "Purchase cancelled. You were not charged.")
        case .unverified:
            return t("تعذّر التحقق من الشراء. إن خُصم منك مبلغ، راسل الدعم.",
                     "The purchase could not be verified. If you were charged, contact support.")
        case .failed:
            return t("فشل الشراء. لم يُخصم منك شيء، حاول مجددًا.",
                     "The purchase failed. You were not charged; please try again.")
        case .unavailable:
            return t("هذا المنتج غير متاح الآن. حاول بعد قليل.",
                     "This item is not available right now. Try again in a little while.")
        case .restored(let any):
            return any
                ? t("استُعيدت مشترياتك.", "Your purchases were restored.")
                : t("لا مشتريات سابقة على هذا الحساب.", "No previous purchases on this account.")
        case .restoreFailed:
            return t("فشلت الاستعادة. حاول مجددًا بعد قليل.",
                     "Restore failed. Please try again in a little while.")
        }
    }
    var extraOpenAd: String { t("شاهد إعلانًا وافتح هدية أخرى", "Watch an ad, open another gift") }
    var adUnavailable: String { t("لا يوجد إعلان متاح الآن، حاول بعد قليل 💌", "No ad available right now — try again in a little while 💌") }
    var extraSendAd: String { t("شاهد إعلانًا وأرسل هدية أخرى", "Watch an ad, send another gift") }
    var chooseCategoryTitle: String { t("ماذا تحب أن يصلك اليوم؟", "What would you like to receive?") }
    var anyCategory: String { t("الكل", "Anything") }
    var categoryEmptyBody: String {
        t("لا هدايا من هذا النوع الآن. جرّب نوعًا آخر، أو عد لاحقًا.",
          "No gifts of this kind right now. Try another kind, or come back later.")
    }
    var plusUpsellTitle: String { t("الظرف الذهبي", "Gift Plus") }
    var plusUpsellBody: String {
        t("هدية إضافية كل يوم، واختيار ما يصلك، وبلا إعلانات.",
          "An extra gift every day, your choice of what arrives, and no ads.")
    }
    var seePlus: String { t("اكتشف الظرف الذهبي", "Discover Gift Plus") }

    // MARK: Settings
    var settings: String { t("الإعدادات", "Settings") }
    var language: String { t("اللغة", "Language") }
    var theme: String { t("المظهر", "Appearance") }
    var systemOption: String { t("حسب النظام", "System") }
    var lightOption: String { t("فاتح", "Light") }
    var darkOption: String { t("داكن", "Dark") }
    var arabicOption: String { "العربية" }
    var englishOption: String { "English" }
    var privacyPolicy: String { t("سياسة الخصوصية", "Privacy policy") }
    var termsOfUse: String { t("شروط الاستخدام", "Terms of use") }
    var about: String { t("عن التطبيق", "About") }
    var aboutBody: String {
        t("هدية لغريب مكان صغير للطف المجهول: تفتح كل يوم هدية تركها غريب، وتترك هدية لغريب آخر. بلا أسماء وبلا حسابات. إعلانات مكافئة اختيارية فقط لمن يريد هدية إضافية.",
          "Gift for a Stranger is a small place for anonymous kindness: each day you open a gift a stranger left, and leave one for another stranger. No names, no accounts. Optional rewarded ads only, for those who want an extra gift.")
    }
    var versionLabel: String { t("الإصدار", "Version") }
    var contactSupport: String { t("راسل الدعم", "Contact support") }

    // MARK: Legal texts

    var privacyText: String {
        if lang == .ar {
            return """
            هدية لغريب مصمم ليكون مجهولًا من الأساس.

            ما الذي نجمعه؟
            • معرّف جهاز مجهول: رقم عشوائي يُنشأ داخل التطبيق ويُحفظ على جهازك، ويُستخدم فقط لمعرفة أنك فتحت هدية اليوم أو تركت واحدة، ولمنع الإساءة. لا يرتبط باسمك ولا بأي حساب.
            • نص الهدية التي تكتبها، ونوعها.
            • إن ضغطت «أسعدتني» على هدية وصلتك، نحفظ أن هذه الهدية نالت شكرًا، ليصل مُرسلها خبر مجهول بأن هديته أسعدت غريبًا. لا يعرف من أنت أبدًا.
            • الهدايا التي تصلك تُحفظ في مجموعتك على جهازك فقط، ولا تغادره.

            كيف نستخدم نص الهدية؟
            يُحفظ نص هديتك حتى يصل إلى غريب آخر، ثم يبقى لدينا بعد التسليم لغرض واحد: مراجعة البلاغات ومنع الإساءة. لا نعرض هديتك لأي جهة أخرى، ولا نبيع أي بيانات.

            الإبلاغ والحظر
            يمكنك الإبلاغ عن أي هدية تصلك، وحظر مُرسلها بحيث لا تصلك منه هدية أخرى أبدًا. نراجع البلاغات ونزيل المحتوى المخالف خلال أربع وعشرين ساعة، وقد نمنع الجهاز المخالف من الإرسال.

            ما لا نجمعه
            لا حسابات، لا أسماء، لا بريد إلكتروني، لا موقع، ولا جهات اتصال.

            المشتريات والإعلانات
            إن اشتركت في الظرف الذهبي، نرسل إلى خادمنا معرّف اشتراكك وتاريخ انتهائه فقط لتفعيل مزاياك على هذا الجهاز؛ لا نعرف اسمك ولا حسابك. وإن اخترت مشاهدة إعلان مكافئ لفتح هدية إضافية، يعرضه شريكنا الإعلاني Appodeal وقد يستخدم معرّف الإعلان على جهازك إن وافقت على التتبع؛ يمكنك الرفض وسيعمل التطبيق كاملًا. لا إعلانات بانر ولا إعلانات إجبارية أبدًا، ومشتركو الظرف الذهبي لا يرون إعلانات.

            حذف بياناتك
            لأن كل شيء مجهول، لا توجد بيانات شخصية مرتبطة بك لحذفها. حذف التطبيق يزيل معرّف الجهاز من هاتفك. لأي استفسار، راسلنا على squidsaifsupport@gmail.com.
            """
        }
        return """
        Gift for a Stranger is anonymous by design.

        What we collect
        • An anonymous device identifier: a random code created inside the app and stored on your device. It is used only to know whether you have opened or left a gift today, and to prevent abuse. It is not linked to your name or to any account.
        • The text of the gift you write, and its category.
        • If you tap "This made me happy" on a gift you received, we record that the gift was thanked, so its sender gets an anonymous note that their gift made a stranger happy. They never learn who you are.
        • Gifts you receive are saved in your collection on your device only, and never leave it.

        How we use your gift text
        Your gift is stored until it is delivered to another stranger, and kept afterwards for one purpose only: reviewing reports and preventing abuse. We never show your gift to anyone else, and we never sell any data.

        Reporting and blocking
        You can report any gift you receive, and block its sender so you never receive a gift from them again. We review reports and remove content that breaks the rules within twenty-four hours, and may stop an offending device from sending.

        What we never collect
        No accounts, no names, no email, no location, and no contacts.

        Purchases and ads
        If you subscribe to Gift Plus, we send our server only your subscription identifier and its expiry, to enable your benefits on this device; we never learn your name or account. If you choose to watch a rewarded ad for an extra gift, our ad partner Appodeal shows it and may use your device's advertising identifier if you allow tracking; you can decline and the app still works fully. There are never banner or forced ads, and Gift Plus members see no ads.

        Deleting your data
        Because everything is anonymous, there is no personal data tied to you to delete. Deleting the app removes the device identifier from your phone. For any question, write to squidsaifsupport@gmail.com.
        """
    }

    var termsText: String {
        if lang == .ar {
            return """
            باستخدامك هدية لغريب وإرسالك هدية، فأنت توافق على هذه الشروط.

            قواعد اللطف
            • لا محتوى مسيئًا أو بذيئًا أو جنسيًا أو يحض على الكراهية أو العنف أو الأذى.
            • لا معلومات تواصل: لا أرقام، لا بريد، لا حسابات تواصل اجتماعي.
            • لا روابط ولا إعلانات ولا محتوى دعائي.
            • لا تنتحل صفة أحد، ولا تنشر معلومات خاصة عن أي شخص.
            • أكواد الخصم: أرسل فقط أكوادًا يحق لك مشاركتها، وتأكد أنها صحيحة.

            المراجعة والإزالة
            تخضع كل هدية لمراجعة تلقائية قبل قبولها. يمكن لأي مستلم الإبلاغ عن هدية وحظر مُرسلها. نراجع البلاغات ونزيل المحتوى المخالف خلال أربع وعشرين ساعة، وقد نمنع الأجهزة التي تكرر المخالفة من إرسال الهدايا نهائيًا.

            طبيعة الهدايا
            الهدايا يكتبها مستخدمون مجهولون، ولا نتبناها ولا نضمن صحتها. تحقق بنفسك من أي كود خصم قبل استخدامه، ولا تتصرف بناء على أي هدية بما يضرك.

            حدود الخدمة
            هدية واحدة فتحًا وهدية واحدة إرسالًا كل يوم. قد لا تتوفر هدايا في بعض الأوقات. نقدّم الخدمة كما هي، وقد نعدّلها أو نوقفها.

            التواصل
            لأي استفسار أو بلاغ، راسلنا على squidsaifsupport@gmail.com.
            """
        }
        return """
        By using Gift for a Stranger and sending a gift, you agree to these terms.

        The kindness rules
        • No abusive, obscene, or sexual content, and nothing that encourages hatred, violence, or harm.
        • No contact details: no phone numbers, no email, no social accounts.
        • No links, advertising, or promotional content.
        • Do not impersonate anyone, and do not share anyone's private information.
        • Discount codes: only send codes you are allowed to share, and make sure they are genuine.

        Review and removal
        Every gift passes an automatic review before it is accepted. Any recipient can report a gift and block its sender. We review reports and remove content that breaks these rules within twenty-four hours, and may permanently stop devices that repeatedly break them from sending gifts.

        About the gifts
        Gifts are written by anonymous users. We do not endorse them and cannot guarantee they are accurate. Check any discount code yourself before using it, and never act on a gift in a way that could harm you.

        Limits of the service
        One gift opened and one gift sent per day. Sometimes no gifts may be waiting. The service is provided as is, and may change or end.

        Contact
        For any question or report, write to squidsaifsupport@gmail.com.
        """
    }
}

// MARK: - Environment

private struct L10nKey: EnvironmentKey {
    static let defaultValue = L10n(lang: .ar)
}

extension EnvironmentValues {
    var l10n: L10n {
        get { self[L10nKey.self] }
        set { self[L10nKey.self] = newValue }
    }
}
