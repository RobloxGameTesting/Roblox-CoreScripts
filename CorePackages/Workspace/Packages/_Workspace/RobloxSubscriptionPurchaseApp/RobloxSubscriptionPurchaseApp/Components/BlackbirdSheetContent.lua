local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local handleBackButtonAction = require(RobloxSubscriptionPurchaseApp.Actions.handleBackButtonAction)
local View = Foundation.View
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local Button = Foundation.Button
local getIconRichText = Foundation.Utility.getIconRichText
local Enums = Foundation.Enums
local IconName = Enums.IconName
local FillBehavior = Enums.FillBehavior
local ButtonVariant = Enums.ButtonVariant
local types = require(RobloxSubscriptionPurchaseApp.types)
local RobloxSubscriptionPriceRow = require(script.Parent.RobloxSubscriptionPriceRow)
local RobloxSubscriptionFeatureList = require(script.Parent.RobloxSubscriptionFeatureList)
local LegalDisclosure = require(script.Parent.LegalDisclosure)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local performRobloxSubscriptionPurchase = require(RobloxSubscriptionPurchaseApp.Actions.performRobloxSubscriptionPurchase)
local finalizeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.finalizeRobloxSubscriptionUpsellFlow)
local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)
local isRobloxSubscriptionProductFreeTrial = require(RobloxSubscriptionPurchaseApp.Utils.isRobloxSubscriptionProductFreeTrial)
local getFreeTrialOffer = require(RobloxSubscriptionPurchaseApp.Utils.getFreeTrialOffer)
local getPeriodTypeDisplayLabel = require(RobloxSubscriptionPurchaseApp.Utils.getPeriodTypeDisplayLabel)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local SignalsReact = require(parent.SignalsReact)
local FFlagSupportFreeTrial = require(RobloxSubscriptionPurchaseApp.Flags.FFlagSupportFreeTrial)
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet
local FIntPlusReferralRewardRobux = require(parent.SharedFlags).FIntPlusReferralRewardRobux
local useReferrerName = require(RobloxSubscriptionPurchaseApp.Hooks.useReferrerName)
local PlusHeroContent = require(script.Parent.PlusHeroContent)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local pictogramsplus_robux = FoundationCloudAssets.Assets["pictograms/plus_robux"]
FoundationCloudAssets.preloadAsset("pictograms/plus_robux")
local FFlagRobloxPlusDynamicFreeTrialLength = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusDynamicFreeTrialLength)
local FFlagEnablePlusReferralLegalDisclosure = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnablePlusReferralLegalDisclosure)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagRobloxPlusSheetSubtitle = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetSubtitle)
local FFlagRobloxPlusSheetLayoutOptions = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions)
local RobloxPlusSheetKind = require(RobloxSubscriptionPurchaseApp.Enums.RobloxPlusSheetKind)
local TTSheetSlots = require(script.Parent.TTSheetSlots)
local GuiService = game:GetService("GuiService")

local signalStateSet = {
	[PromptState.SubscriptionPurchaseInProgress] = true,
	[PromptState.SubscriptionStatusPolling] = true,
}

local v = {
	showTitleIcon = true,
	leadingBenefits = nil,
	showRobuxTransferBenefit = nil,
	showPriceOnCta = false,
	compactLayout = false,
}

local function getLayoutOptions(purchaseUIOptions) -- 1 equivalent call inferred from this helper
	return {
		showTitleIcon = purchaseUIOptions.showTitleIcon ~= false,
		leadingBenefits = purchaseUIOptions.leadingBenefits,
		showRobuxTransferBenefit = purchaseUIOptions.showRobuxTransferBenefit,
		showPriceOnCta = purchaseUIOptions.showPriceOnCta == true,
		compactLayout = purchaseUIOptions.compactLayout == true,
	}
end

local function useBlackbirdSheetSlots()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local fn = robloxSubscriptionStore.getOnCtaOverride()

	local purchaseUIOptions = SignalsReact.useSignalState(robloxSubscriptionStore.getPurchaseUIOptions)
	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getPromptState)

	local signalState2
	if FFlagEnablePlusReferralLandingSheet then
		signalState2 = SignalsReact.useSignalState(robloxSubscriptionStore.getReferrerId)
	end

	local username = if FFlagEnablePlusReferralLandingSheet then useReferrerName(signalState2) else nil

	local localization = useLocalization({
		title = "Feature.RobloxSubscription.Title.GetBlackbird",
		buttonText = "Feature.RobloxSubscription.Action.Subscribe",
		getFreeTrialText = "Feature.RobloxSubscription.Action.TryItForFree",
		referralTitle = FFlagEnablePlusReferralLandingSheet
			and "Feature.RobloxSubscription.Heading.ReferralRecipientJoin"
			or nil,

		referralInvite = if FFlagEnablePlusReferralLandingSheet
			then {
				"Feature.RobloxSubscription.Description.ReferralRecipientInvite",
				username = username or "",
				amount = tostring(FIntPlusReferralRewardRobux),
			}
			else nil,
	})

	local signalState3 = SignalsReact.useSignalState(robloxSubscriptionStore.getRobloxSubscriptionProduct)
	local robloxSubscriptionProductFreeTrial = isRobloxSubscriptionProductFreeTrial(signalState3)

	local freeTrialOffer = if FFlagRobloxPlusDynamicFreeTrialLength then getFreeTrialOffer(signalState3) else nil

	local referralInvite
	if FFlagEnablePlusReferralLandingSheet and username and username ~= "" then
		referralInvite = localization.referralInvite
	end

	local text
	if purchaseUIOptions.description then
		text = purchaseUIOptions.description
	elseif FFlagEnablePlusReferralLandingSheet and referralInvite then
		text = referralInvite
	end

	local subtitle = if FFlagRobloxPlusSheetSubtitle then purchaseUIOptions.subtitle else nil
	local text2 = if robloxSubscriptionProductFreeTrial then localization.getFreeTrialText else localization.buttonText
	local v2 = if FFlagRobloxPlusSheetLayoutOptions then getLayoutOptions(purchaseUIOptions) else v -- inferred equivalent call
	local showTitleIcon = v2.showTitleIcon
	local showPriceOnCta = v2.showPriceOnCta
	local compactLayout = v2.compactLayout

	local localizedPriceDisplayString
	if showPriceOnCta and signalState3 then
		localizedPriceDisplayString = signalState3.LocalizedPriceDisplayString
	end

	local periodType = if showPriceOnCta and signalState3 then signalState3.PeriodType else nil

	local v3 = showPriceOnCta and not robloxSubscriptionProductFreeTrial and localizedPriceDisplayString ~= nil
	local v4 = showPriceOnCta and robloxSubscriptionProductFreeTrial

	local localization2
	if FFlagRobloxPlusSheetLayoutOptions then
		localization2 = useLocalization({
			periodType = if v3 then getPeriodTypeDisplayLabel(tostring(periodType or ""), false) else nil,
		})
	end

	local localization3
	if FFlagRobloxPlusSheetLayoutOptions then
		localization3 = useLocalization({
			priceTag = if v3 and localization2
				then {
					"Feature.RobloxSubscription.Label.BlackbirdPriceTag",
					price = localizedPriceDisplayString,
					periodType = localization2.periodType,
				}
				else nil,
		})
	end

	local state = 0
	local setState
	if FFlagRobloxPlusSheetLayoutOptions then
		state, setState = React.useState(0)
	end
	local v5
	if purchaseUIOptions.ctaText then
		v5 = purchaseUIOptions.ctaText
	elseif v3 and localization3 then
		v5 = localization3.priceTag
	else
		v5 = text2
	end

	local v6 = purchaseUIOptions.showLegalDisclosure == nil or purchaseUIOptions.showLegalDisclosure

	local noPurchaseMethodRequired = purchaseUIOptions.noPurchaseMethodRequired ~= nil
		and purchaseUIOptions.noPurchaseMethodRequired

	local callback = React.useCallback(function(flag)
		if flag then
			if FFlagEnableSubscriptionPurchaseFlowEventIngest then
				logSubscriptionPurchaseFlowEvent("SubscriptionUpsellModalShown")
			end
			logRobloxSubscriptionUpsellCounter(
				RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellModalShownCounter
			)
		end
	end, {})

	local function onSubscribe()
		if FFlagEnableSubscriptionPurchaseFlowEventIngest then
			logSubscriptionPurchaseFlowEvent("SubscriptionUpsellSubscribeClicked")
		end
		logRobloxSubscriptionUpsellCounter(
			RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellModalBuyButtonClickedCounter
		)

		if fn then
			robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseRequested)
			fn(function()
				robloxSubscriptionStore.setDidTryPurchasing(true)
				finalizeRobloxSubscriptionUpsellFlow(true)
			end, function()
				completeRobloxSubscriptionUpsellFlow()
			end)
			return
		end

		performRobloxSubscriptionPurchase()
	end

	local isLoading = signalStateSet[signalState] == true
	local v7 = FFlagEnablePlusReferralLandingSheet and referralInvite ~= nil

	local v8
	if FFlagEnablePlusReferralLandingSheet then
		v8 = GuiService.ViewportDisplaySize ~= Enum.DisplaySize.Small
	else
		v8 = false
	end

	local tTSheetSlots
	if FFlagTTOnboardingSheet then
		tTSheetSlots = TTSheetSlots({
			purchaseUIOptions = purchaseUIOptions,
			isLoading = isLoading,
			onActivated = onSubscribe,
			onButtonMounted = callback,
		})
	end

	if tTSheetSlots and purchaseUIOptions.sheetKind == RobloxPlusSheetKind.TT then
		return tTSheetSlots
	end

	local actionsContainer = React.createElement(
		View,
		{
			LayoutOrder = 1,
			tag = compactLayout and "row wrap align-x-center gap-small size-full-0 auto-xy"
				or "row wrap align-x-center gap-medium size-full-0 auto-xy",
		},
		{
			SubscribeButton = React.createElement(Button, {
				LayoutOrder = 1,
				ref = callback,
				text = v5,
				onActivated = onSubscribe,
				fillBehavior = FillBehavior.Fill,
				variant = ButtonVariant.Emphasis,
				isLoading = isLoading,
			}),
			LegalDisclosure = if v6
				then React.createElement(LegalDisclosure, {
					layoutOrder = 2,
					ctaText = v5,
					isFreeTrial = if FFlagSupportFreeTrial then robloxSubscriptionProductFreeTrial else nil,
					isReferral = if FFlagEnablePlusReferralLegalDisclosure then v7 else nil,
					shortenFreeTrialTerms = noPurchaseMethodRequired,
					trialDuration = if freeTrialOffer then freeTrialOffer.Duration else nil,
					trialPeriodType = if freeTrialOffer then freeTrialOffer.PeriodType else nil,
					billingPeriodType = if freeTrialOffer and signalState3 then signalState3.PeriodType else nil,
				})
				else nil,
		}
	)

	local children = {
		Subtitle = if subtitle
			then React.createElement(Text, {
				LayoutOrder = 0,
				Text = subtitle,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			})
			else nil,

		HeroContent = if v7
			then React.createElement(PlusHeroContent, {
				layoutOrder = 1,
				pictogram = pictogramsplus_robux,
				title = `{localization.referralTitle} {getIconRichText(IconName.Robux)} {tostring(FIntPlusReferralRewardRobux)}`,
				titleRichText = true,

				subtitle = referralInvite,
			})
			else nil,

		PriceRow = if v7 then React.createElement(RobloxSubscriptionPriceRow, {
				layoutOrder = if FFlagEnablePlusReferralLandingSheet then 4 else 1,
				isFreeTrial = robloxSubscriptionProductFreeTrial,
			})
			elseif text ~= nil and v4 then React.createElement(View, {
				LayoutOrder = if FFlagEnablePlusReferralLandingSheet then 4 else 1,
				tag = "col gap-small size-full-0 auto-y",
			}, {
				Description = React.createElement(Text, {
					LayoutOrder = 1,
					Text = text,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
				}),
				TrialPriceRow = React.createElement(RobloxSubscriptionPriceRow, {
					layoutOrder = 2,
					isFreeTrial = robloxSubscriptionProductFreeTrial,
				}),
			})
			elseif text ~= nil then React.createElement(Text, {
				LayoutOrder = if FFlagEnablePlusReferralLandingSheet then 4 else 1,
				Text = text,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			})
			else React.createElement(RobloxSubscriptionPriceRow, {
				layoutOrder = if FFlagEnablePlusReferralLandingSheet then 4 else 1,
				isFreeTrial = robloxSubscriptionProductFreeTrial,
			}),
		FeatureList = React.createElement(RobloxSubscriptionFeatureList, {
			layoutOrder = if FFlagEnablePlusReferralLandingSheet then 5 else 2,
			noPurchaseMethodRequired = noPurchaseMethodRequired,
			compact = v7 and v8,
			leadingBenefits = v2.leadingBenefits,
			showRobuxTransfer = v2.showRobuxTransferBenefit,
			dense = if compactLayout then true else nil,
		}),

		Actions = if compactLayout
			then React.createElement(
				View,
				{ LayoutOrder = 6, tag = "size-full-0 auto-y padding-top-medium padding-bottom-medium" },
				{ ActionsContainer = actionsContainer }
			)
			else nil,
	}

	return {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				View = if not v7
					then React.createElement(
						View,
						{ LayoutOrder = 1, tag = "row gap-small auto-xy" },
						{
							BackButton = if purchaseUIOptions.showBackButton
								then React.createElement(Text, {
									LayoutOrder = 1,
									Text = `{getIconRichText(IconName.ChevronLargeLeft)}`,
									tag = "gap-small auto-xy text-heading-small text-align-x-center content-emphasis",
									RichText = true,
									onActivated = handleBackButtonAction,
								})
								else nil,

							Title = React.createElement(Text, {
								LayoutOrder = 2,
								Text = if not showTitleIcon
									then purchaseUIOptions.title or localization.title
									else `{getIconRichText(IconName.RobloxPlus)} {purchaseUIOptions.title or localization.title}`,
								tag = "auto-xy text-heading-small text-align-x-center content-emphasis",
								RichText = true,
							}),
						}
					)
					else nil,
			}
		),

		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				ContentContainer = if compactLayout
					then React.createElement(View, { Size = UDim2.new(1, 0, 0, state) }, {
						Measured = React.createElement(View, {
							tag = "col size-full-0 auto-y",
							onAbsoluteSizeChanged = function(guiObject)
								setState(math.ceil(guiObject.AbsoluteSize.Y))
							end,
						}, children),
					})
					else React.createElement(View, {
						tag = v7 and not v8 and "col gap-xsmall size-full-0 auto-y padding-bottom-large"
							or v7 and v8 and "col gap-xsmall size-full-0"
							or text ~= nil and "col size-full-0 auto-y"
							or subtitle ~= nil and "col gap-small size-full-0 auto-y"
							or "col",

						Size = if v7 and v8 then UDim2.new(1, 0, 0, 300)
							elseif v7 or text ~= nil then nil
							elseif subtitle ~= nil then nil
							else UDim2.new(1, 0, 0, 140),
					}, children),
			}
		),

		Actions = if compactLayout
			then nil
			else React.createElement(
				Sheet.Actions,
				{ LayoutOrder = 3 },
				{ ActionsContainer = actionsContainer }
			),
	}
end

return useBlackbirdSheetSlots