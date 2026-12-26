local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local SignalsReact = require(parent.SignalsReact)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local View = Foundation.View
local Text = Foundation.Text

local useLocalization = require(parent.Localization).Hooks.useLocalization
local getPeriodTypeDisplayLabel = require(RobloxSubscriptionPurchaseApp.Utils.getPeriodTypeDisplayLabel)
local getFreeTrialOffer = require(RobloxSubscriptionPurchaseApp.Utils.getFreeTrialOffer)
local isSupportedTrialPeriodType = require(RobloxSubscriptionPurchaseApp.Utils.isSupportedTrialPeriodType)
local FFlagRobloxPlusDynamicFreeTrialLength = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusDynamicFreeTrialLength)

local function RobloxSubscriptionPriceRow(props)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()

	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getRobloxSubscriptionProduct)

	local localizedPriceDisplayString = signalState and signalState.LocalizedPriceDisplayString
	local periodType = signalState and signalState.PeriodType
	local isFreeTrial = props.isFreeTrial == true
	local periodTypeDisplayLabel = getPeriodTypeDisplayLabel(periodType or "", false)

	local freeTrialOffer
	if FFlagRobloxPlusDynamicFreeTrialLength and isFreeTrial then
		freeTrialOffer = getFreeTrialOffer(signalState)
	end

	local freeTrialOffer2
	if freeTrialOffer ~= nil and isSupportedTrialPeriodType(freeTrialOffer.PeriodType) then
		freeTrialOffer2 = freeTrialOffer
	end

	local duration = if freeTrialOffer2 then freeTrialOffer2.Duration else 1

	local v = { periodType = periodTypeDisplayLabel }
	if freeTrialOffer2 then
		v.trialPeriodLabel = getPeriodTypeDisplayLabel(freeTrialOffer2.PeriodType, duration > 1)
	end
	local localization = useLocalization(v)

	local localization2 = useLocalization({
		price = {
			"Feature.RobloxSubscription.Label.BlackbirdPriceTag",
			price = localizedPriceDisplayString or "",
			periodType = localization.periodType,
		},
		freeTrialPrice = {
			"Feature.RobloxSubscription.Label.RobloxPlusPriceRowV2",
			boldStart = "<b>",
			boldEnd = "</b>",
			price = localizedPriceDisplayString or "",
			periodType = localization.periodType,
		},
		freeTrialPriceV3 = if freeTrialOffer2
			then {
				"Feature.RobloxSubscription.Label.RobloxPlusPriceRowV3",
				boldStart = "<b>",
				boldEnd = "</b>",
				price = localizedPriceDisplayString or "",
				periodType = localization.periodType,
				trialDuration = duration,
				trialPeriodLabel = localization.trialPeriodLabel,
			}
			else nil,
	})

	if not localizedPriceDisplayString or not periodType then
		return nil
	end

	local v2 = if freeTrialOffer2 then localization2.freeTrialPriceV3 else localization2.freeTrialPrice
	local text = if isFreeTrial then v2 else localization2.price

	return React.createElement(View, {
		tag = "row auto-y size-full-0 align-y-center align-x-left gap-small",
		LayoutOrder = props.layoutOrder,
	}, {
		Price = React.createElement(Text, {
			Text = text,
			tag = "size-full-0 auto-y text-title-medium content-emphasis text-align-x-left",
			RichText = if isFreeTrial then true else nil,
		}),
	})
end

return RobloxSubscriptionPriceRow