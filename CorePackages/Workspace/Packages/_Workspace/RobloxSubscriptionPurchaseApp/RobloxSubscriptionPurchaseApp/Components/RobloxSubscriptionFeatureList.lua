local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local LuauPolyfill = require(parent.LuauPolyfill)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local getPeriodTypeDisplayLabel = require(RobloxSubscriptionPurchaseApp.Utils.getPeriodTypeDisplayLabel)
local getFreeTrialOffer = require(RobloxSubscriptionPurchaseApp.Utils.getFreeTrialOffer)
local getTrialUnlockDays = require(RobloxSubscriptionPurchaseApp.Utils.getTrialUnlockDays)
local isSupportedTrialPeriodType = require(RobloxSubscriptionPurchaseApp.Utils.isSupportedTrialPeriodType)
local SignalsReact = require(parent.SignalsReact)

local defineFastFlag = game:DefineFastFlag("RobloxPlusUpdateDiscountIcons", false)
local FFlagRobloxPlusEnableNewFeatureList = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusEnableNewFeatureList)
local FFlagRobloxPlusTrialDiscountTiming = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusTrialDiscountTiming)
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet
local FFlagRobloxPlusAppIconBenefit = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusAppIconBenefit)
local FFlagRobloxPlusSheetLayoutOptions = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions)
local FFlagAppIconSelectionPage = require(parent.SharedFlags).FFlagAppIconSelectionPage

local UniversalAppPolicy = if FFlagRobloxPlusAppIconBenefit then require(parent.UniversalAppPolicy) else nil

local Array = LuauPolyfill.Array

local FeatureRow = require(script.Parent.FeatureRow)
local types = require(RobloxSubscriptionPurchaseApp.types)

local View = Foundation.View
local IconName = Foundation.Enums.IconName

local function getVirtualTransactionDiscounts(featureConfig)
	if not featureConfig or not featureConfig.VirtualTransactionDiscounts then
		return nil, nil
	end

	local v
	local foundVirtualTransactionDiscount

	for _, virtualTransactionDiscount in ipairs(featureConfig.VirtualTransactionDiscounts) do
		if
			typeof(virtualTransactionDiscount) == "table"
			and typeof(virtualTransactionDiscount.PeriodIndex) == "number"
		then
			if virtualTransactionDiscount.PeriodIndex == 0 then
				v = v or virtualTransactionDiscount
			elseif
				virtualTransactionDiscount.PeriodIndex > 0
				and (
					foundVirtualTransactionDiscount == nil
					or virtualTransactionDiscount.PeriodIndex < foundVirtualTransactionDiscount.PeriodIndex
				)
			then
				foundVirtualTransactionDiscount = virtualTransactionDiscount
			end
		end
	end

	return v, foundVirtualTransactionDiscount
end

local function getPrivateServerDiscount(featureConfig) -- 1 equivalent call inferred from this helper
	if not featureConfig or not featureConfig.PrivateServerDiscounts then
		return nil
	end

	return Array.find(featureConfig.PrivateServerDiscounts, function(privateServerDiscount)
		return typeof(privateServerDiscount) == "table"
			and typeof(privateServerDiscount.PeriodIndex) == "number"
			and privateServerDiscount.PeriodIndex == 0
	end)
end

local function RobloxSubscriptionFeatureList(props)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getRobloxSubscriptionProduct)

	local periodType = signalState and signalState.PeriodType and tostring(signalState.PeriodType) or ""
	local periodTypeDisplayLabel = getPeriodTypeDisplayLabel(periodType, true)

	local freeTrialOffer = if FFlagRobloxPlusTrialDiscountTiming then getFreeTrialOffer(signalState) else nil
	local supportedTrialPeriodType = FFlagRobloxPlusTrialDiscountTiming
		and freeTrialOffer ~= nil
		and isSupportedTrialPeriodType(freeTrialOffer.PeriodType)

	local localization = useLocalization({ periodType = periodTypeDisplayLabel })

	local featureConfig = signalState
		and signalState.ProductTypeDetails
		and signalState.ProductTypeDetails.RobloxSubscriptionProductDetails
		and signalState.ProductTypeDetails.RobloxSubscriptionProductDetails.FeatureConfig

	local virtualTransactionDiscounts, foundVirtualTransactionDiscount = getVirtualTransactionDiscounts(featureConfig)
	local privateServerDiscount = getPrivateServerDiscount(featureConfig) -- inferred equivalent call

	local trialUnlockDays
	if supportedTrialPeriodType then
		trialUnlockDays = getTrialUnlockDays(
			freeTrialOffer,
			foundVirtualTransactionDiscount and foundVirtualTransactionDiscount.PeriodIndex,
			periodType
		)
	end

	local showAppIconSetting = FFlagRobloxPlusAppIconBenefit
		and FFlagAppIconSelectionPage
		and UniversalAppPolicy.getAppFeaturePolicies().getShowAppIconSetting()

	local localization2 = useLocalization({
		baseVirtualTransactionDiscountText = {
			"Feature.RobloxSubscription.Label.BlackbirdVTDiscountFirst",
			discountPercent = virtualTransactionDiscounts and virtualTransactionDiscounts.DiscountPercent or 0,
		},
		nextVirtualTransactionDiscountText = {
			"Feature.RobloxSubscription.Label.BlackbirdVTDiscountSecond",
			discountPercent = foundVirtualTransactionDiscount and foundVirtualTransactionDiscount.DiscountPercent or 0,
			periodIndex = foundVirtualTransactionDiscount and foundVirtualTransactionDiscount.PeriodIndex or 0,
			periodType = localization.periodType,
		},
		robuxTransfersText = "Feature.RobloxSubscription.Label.BlackbirdTr",
		privateServerDiscountText = "Feature.RobloxSubscription.Label.BlackbirdPSDiscount",
		discountFeatureText = "Feature.RobloxSubscription.Description.Benefit.DiscountV2",
		discountFeatureTextV3 = if supportedTrialPeriodType
			then {
				"Feature.RobloxSubscription.Description.Benefit.DiscountV3",
				trialUnlockDays = trialUnlockDays,
			}
			else nil,

		customizeFeatureText = showAppIconSetting
			and "Feature.RobloxSubscription.Description.Benefit.CustomizeWithAppIcon"
			or "Feature.RobloxSubscription.Description.Benefit.Customize",
	})

	local featureRows = {}

	local function addRow(iconName, text) -- 9 equivalent calls inferred from this helper
		table.insert(
			featureRows,
			FeatureRow({
				layoutOrder = #featureRows + 1,
				iconName = iconName,
				text = text,
				compact = if FFlagRobloxPlusSheetLayoutOptions then props.dense else nil,
			})
		)
	end

	if FFlagRobloxPlusSheetLayoutOptions then
		local leadingBenefits = props.leadingBenefits or {}
		for _, leadingBenefit in leadingBenefits do
			addRow(leadingBenefit.iconName, leadingBenefit.text) -- inferred equivalent call
		end
	end

	if FFlagRobloxPlusEnableNewFeatureList then
		if props.noPurchaseMethodRequired then
			if virtualTransactionDiscounts then
				addRow(IconName.Tag, localization2.baseVirtualTransactionDiscountText) -- inferred equivalent call
			end
		else
			if virtualTransactionDiscounts and foundVirtualTransactionDiscount then
				addRow( -- inferred equivalent call
					IconName.Tag,
					if supportedTrialPeriodType then localization2.discountFeatureTextV3 else localization2.discountFeatureText
				)
			elseif virtualTransactionDiscounts and not foundVirtualTransactionDiscount then
				addRow(IconName.Tag, localization2.baseVirtualTransactionDiscountText) -- inferred equivalent call
			end

			addRow(IconName.PaintBrush, localization2.customizeFeatureText) -- inferred equivalent call
		end
	else
		if virtualTransactionDiscounts and typeof(virtualTransactionDiscounts.DiscountPercent) == "number" then
			addRow( -- inferred equivalent call
				if defineFastFlag then IconName.Tag else IconName.TagSparkle,
				localization2.baseVirtualTransactionDiscountText
			)
		end

		if
			foundVirtualTransactionDiscount
			and typeof(foundVirtualTransactionDiscount.DiscountPercent) == "number"
			and not props.noPurchaseMethodRequired
		then
			addRow( -- inferred equivalent call
				if defineFastFlag then IconName.TagArrowUp else IconName.TagSparkleArrowUp,
				localization2.nextVirtualTransactionDiscountText
			)
		end
	end

	if privateServerDiscount and typeof(privateServerDiscount.DiscountPercent) == "number" then
		addRow(IconName.Controller, localization2.privateServerDiscountText) -- inferred equivalent call
	end

	if
		featureConfig
		and featureConfig.IsRobuxTransferEnabled
		and (not FFlagRobloxPlusSheetLayoutOptions or props.showRobuxTransfer ~= false)
	then
		addRow(IconName.Robux, localization2.robuxTransfersText) -- inferred equivalent call
	end

	return React.createElement(View, {
		tag = (
			FFlagEnablePlusReferralLandingSheet and props.compact
			or FFlagRobloxPlusSheetLayoutOptions and props.dense
		)
			and "col auto-y size-full-0 align-x-left gap-small padding-top-small"
			or "col auto-y size-full-0 align-x-left gap-medium padding-top-large",

		LayoutOrder = props.layoutOrder,
	}, featureRows)
end

return RobloxSubscriptionFeatureList