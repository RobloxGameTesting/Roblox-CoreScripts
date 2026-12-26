local createEnum = require(script.Parent.createEnum)

local enum = createEnum("PromptState", {
	"None",
	"RobuxUpsell",
	"LargeRobuxUpsell",
	"PromptPurchase",
	"PromptSubscriptionPurchase",
	"PurchaseInProgress",
	"PollingBalance",
	"UpsellInProgress",
	"U13PaymentModal",
	"U13MonthlyThreshold1Modal",
	"U13MonthlyThreshold2Modal",
	"RequireEmailVerification",
	"ParentalConsentWarningPaymentModal13To17",
	"PurchaseComplete",
	"LeaveRobloxWarning",
	"EnablePurchaseVPCModal",
	"Error",
	"InitializingPurchase",
	"BlackbirdUpsellInProgress",
})

return enum