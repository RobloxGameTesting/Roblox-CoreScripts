local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local View = Foundation.View
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local Loading = Foundation.Loading
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local FillBehavior = Foundation.Enums.FillBehavior
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens
local types = require(RobloxSubscriptionPurchaseApp.types)
local FeatureRow = require(script.Parent.FeatureRow)
local PlusHeroContent = require(script.Parent.PlusHeroContent)
local LegalDisclosure = require(script.Parent.LegalDisclosure)
local usePlaceholderLocalization = require(RobloxSubscriptionPurchaseApp.Hooks.usePlaceholderLocalization)
local useCampaignStringsLoading = require(RobloxSubscriptionPurchaseApp.Hooks.useCampaignStringsLoading)
local CampaignLocalizations = require(RobloxSubscriptionPurchaseApp.Store.CampaignLocalizations)
local transitionToError = require(RobloxSubscriptionPurchaseApp.Actions.transitionToError)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local FFlagClaimSheetWaitForCampaignStrings = require(RobloxSubscriptionPurchaseApp.Flags.FFlagClaimSheetWaitForCampaignStrings)
local FFlagClaimSheetNoPaymentRequiredPill = require(RobloxSubscriptionPurchaseApp.Flags.FFlagClaimSheetNoPaymentRequiredPill)
local FIntClaimSheetCopyWaitSeconds = require(RobloxSubscriptionPurchaseApp.Flags.FIntClaimSheetCopyWaitSeconds)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagOnboardingSheetLayout = require(parent.SharedFlags).FFlagOnboardingSheetLayout
local FFlagOnboardingSheetCompactHero = require(parent.SharedFlags).FFlagOnboardingSheetCompactHero

if FFlagTTOnboardingSheet then
	FoundationCloudAssets.preloadAsset("pictograms/gift")
	FoundationCloudAssets.preloadAsset("pictograms/plus")
end

local requiredCampaignStrings = {
	title = "Feature.RobloxSubscription.Heading.TTGrant",
	description = "Feature.RobloxSubscription.Description.TTGrant",
	ctaText = "Feature.RobloxSubscription.Action.TTClaim",
	benefitCustomize = "Feature.RobloxSubscription.Label.TTBenefitCustomize",
	benefitDiscount = "Feature.RobloxSubscription.Label.TTBenefitDiscount",
	benefitPrivateServer = "Feature.RobloxSubscription.Label.TTBenefitPrivateServer",
	benefitRobux = "Feature.RobloxSubscription.Label.TTBenefitRobux",
}

local function getCampaignCopy(signalState, isLoading: boolean)
	local campaignCopy = {}
	for k, requiredCampaignString in requiredCampaignStrings do
		local entry = signalState[requiredCampaignString]
		campaignCopy[k] = if not isLoading and type(entry) == "string" then entry else ""
	end
	return campaignCopy
end

local function getRequiredCampaignStrings(purchaseUIOptions)
	local dict = {
		title = purchaseUIOptions.title,
		description = purchaseUIOptions.description,
		ctaText = purchaseUIOptions.ctaText,
	}
	local requiredCampaignStrings2 = {}
	for k, requiredCampaignString in requiredCampaignStrings do
		if dict[k] == nil then
			requiredCampaignStrings2[k] = requiredCampaignString
		end
	end
	return requiredCampaignStrings2
end

local list = {
	{ iconName = IconName.PaintBrush, stringName = "benefitCustomize" },
	{ iconName = IconName.Tag, stringName = "benefitDiscount" },
	{ iconName = IconName.Controller, stringName = "benefitPrivateServer" },
	{ iconName = IconName.Robux, stringName = "benefitRobux" },
}

local function useTTSheetSlots(props)
	local padding
	local offset = 0
	if FFlagOnboardingSheetLayout then
		local tokens = useTokens()
		local v = tokens.Padding.Medium
		if FFlagOnboardingSheetCompactHero then
			offset = 180 * tokens.Config.UI.Scale + tokens.Padding.XLarge
			v = tokens.Padding.XLarge
		end
		local udim = UDim.new(0, v - tokens.Margin.Small)
		padding = {
			top = UDim.new(0, tokens.Padding.Medium - tokens.Padding.Small - tokens.Margin.Small),
			bottom = udim,
			left = udim,
			right = udim,
		}
	end
	local signalState = SignalsReact.useSignalState(CampaignLocalizations.getCampaignLocalizations)
	local purchaseUIOptions = props.purchaseUIOptions

	local isLoading = false
	local isMissing = false
	local state = false
	local callback
	if FFlagClaimSheetWaitForCampaignStrings then
		local campaignStringsLoading = useCampaignStringsLoading(
			signalState,
			getRequiredCampaignStrings(purchaseUIOptions),
			FIntClaimSheetCopyWaitSeconds
		)
		isLoading = campaignStringsLoading.isLoading
		isMissing = campaignStringsLoading.isMissing

		local setState
		state, setState = React.useState(false)
		local onButtonMounted = props.onButtonMounted
		callback = React.useCallback(function(p)
			setState(p ~= nil)
			onButtonMounted(p)
		end, { onButtonMounted })
	end

	local texts
	if FFlagClaimSheetWaitForCampaignStrings then
		texts = getCampaignCopy(signalState, isLoading)
	else
		texts = usePlaceholderLocalization(requiredCampaignStrings)
	end

	local featureRobloxSubscriptionDisclosureTTClaimTerms = signalState["Feature.RobloxSubscription.Disclosure.TTClaimTerms"]

	local featureRobloxSubscriptionLabelNoPaymentRequired
	if FFlagClaimSheetNoPaymentRequiredPill then
		featureRobloxSubscriptionLabelNoPaymentRequired = signalState["Feature.RobloxSubscription.Label.NoPaymentRequired"]
	end

	local title = purchaseUIOptions.title or texts.title
	local description = purchaseUIOptions.description or texts.description

	local ctaText = purchaseUIOptions.ctaText or texts.ctaText

	local v = FFlagClaimSheetWaitForCampaignStrings and ctaText == ""
	if FFlagClaimSheetWaitForCampaignStrings then
		React.useEffect(function()
			if isMissing and state then
				logRobloxSubscriptionUpsellCounter(
					RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionTTSheetCopyMissingCounter
				)

				if v then
					transitionToError(ErrorReason.GenericError, "useTTSheetSlots")
				end
			end
		end, { isMissing, state, v })
	end

	local children = {}
	for layoutOrder, item in list do
		if not FFlagClaimSheetWaitForCampaignStrings or texts[item.stringName] ~= "" then
			children[`Benefit{layoutOrder}`] = React.createElement(FeatureRow, {
				layoutOrder = layoutOrder,
				iconName = item.iconName,
				text = texts[item.stringName],
			})
		end
	end

	local pictogramsgift = FoundationCloudAssets.Assets["pictograms/gift"]
	local pictogramsplus = FoundationCloudAssets.Assets["pictograms/plus"]

	local actionsContainer = React.createElement(
		View,
		{
			LayoutOrder = 1,
			tag = {
				["row wrap align-x-center gap-small size-full-0 auto-xy"] = FFlagOnboardingSheetLayout
					and not FFlagOnboardingSheetCompactHero,
				["row wrap align-x-center gap-medium size-full-0 auto-xy"] = not FFlagOnboardingSheetLayout
					or FFlagOnboardingSheetCompactHero,
			},
		},
		{
			Claim = React.createElement(Button, {
				LayoutOrder = 1,
				ref = if FFlagClaimSheetWaitForCampaignStrings then callback else props.onButtonMounted,
				text = ctaText,
				onActivated = props.onActivated,
				isLoading = props.isLoading or FFlagClaimSheetWaitForCampaignStrings and isLoading,
				isDisabled = if FFlagClaimSheetWaitForCampaignStrings and v and not isLoading then true else nil,

				fillBehavior = FillBehavior.Fill,
				variant = ButtonVariant.Emphasis,
				testId = "BlackbirdSheet--tt-claim",
			}),
			LegalDisclosure = if featureRobloxSubscriptionDisclosureTTClaimTerms and featureRobloxSubscriptionDisclosureTTClaimTerms ~= "" and (not FFlagClaimSheetWaitForCampaignStrings or not v)
				then React.createElement(LegalDisclosure, {
					layoutOrder = 2,
					ctaText = ctaText,
					textTemplate = featureRobloxSubscriptionDisclosureTTClaimTerms,
				})
				else nil,
		}
	)

	return {
		Header =
			if FFlagOnboardingSheetLayout then nil else React.createElement(Sheet.Header, { hasCloseAffordance = true }),
		FullBleed = if FFlagOnboardingSheetLayout
			then React.createElement(Sheet.FullBleed, {
				media = "",

				height = if FFlagOnboardingSheetCompactHero then UDim.new(0, offset) else nil,
				aspectRatio = if FFlagOnboardingSheetCompactHero then nil else 16 / 9,
			}, {
				Hero = React.createElement(View, {
					tag = {
						["row align-x-center align-y-bottom size-full radius-top-large bg-shift-100"] = FFlagOnboardingSheetCompactHero,
						["row align-x-center align-y-center size-full radius-top-large bg-shift-100"] = not FFlagOnboardingSheetCompactHero,
					},
					testId = "BlackbirdSheet--tt-hero",
				}, {
					Pictogram = React.createElement(PlusHeroContent, {
						layoutOrder = 1,
						pictogram = pictogramsgift,
						accentPictogram = pictogramsplus,
						twoCardPictogramSize = Vector2.new(320, 180),
					}),
				}),
			})
			else nil,

		Content = React.createElement(Sheet.Content, {
			isContentFullBleed = if FFlagOnboardingSheetLayout then true else nil,
		}, {
			Body = React.createElement(View, {
				tag = {
					["col gap-medium size-full-0 auto-y padding-x-xlarge"] = FFlagOnboardingSheetLayout
						and FFlagOnboardingSheetCompactHero,

					["col gap-medium size-full-0 auto-y padding-x-medium"] = FFlagOnboardingSheetLayout
						and not FFlagOnboardingSheetCompactHero,
					["col gap-large size-full-0 auto-y"] = not FFlagOnboardingSheetLayout,
				},
			}, {
				Hero = React.createElement(PlusHeroContent, {
					layoutOrder = 1,
					pictogram = if FFlagOnboardingSheetLayout then nil else pictogramsgift,
					accentPictogram = if FFlagOnboardingSheetLayout then nil else pictogramsplus,
					title = if FFlagClaimSheetWaitForCampaignStrings and title == "" then nil else title,
					subtitle = if FFlagClaimSheetWaitForCampaignStrings and description == "" then nil else description,
					omitsMissingTitle = if FFlagClaimSheetWaitForCampaignStrings then true else nil,
					widensTitleGap =
						if FFlagOnboardingSheetLayout and FFlagOnboardingSheetCompactHero then true else nil,

					badgeText = if not isLoading and featureRobloxSubscriptionLabelNoPaymentRequired ~= ""
						then featureRobloxSubscriptionLabelNoPaymentRequired
						else nil,
				}),
				CopyLoading = if FFlagClaimSheetWaitForCampaignStrings and isLoading
					then React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "align-x-center size-full-0 auto-y",
							testId = "BlackbirdSheet--tt-copy-loading",
						},
						{
							Spinner = React.createElement(Loading, { size = IconSize.Large }),
						}
					)
					else nil,

				Benefits = React.createElement(
					View,
					{
						LayoutOrder = 2,
						tag = {
							["col align-x-left gap-xsmall size-full-0 auto-y"] = FFlagOnboardingSheetLayout
								and not FFlagOnboardingSheetCompactHero,
							["col align-x-left gap-small size-full-0 auto-y"] = not FFlagOnboardingSheetLayout
								or FFlagOnboardingSheetCompactHero,
						},
					},
					children
				),
			}),
		}),
		Actions = React.createElement(Sheet.Actions, nil, {
			ActionsContainer = if FFlagOnboardingSheetLayout
				then React.createElement(View, {
					LayoutOrder = 1,
					tag = "size-full-0 auto-y",
					padding = padding,
				}, { ActionsContainer = actionsContainer })
				else actionsContainer,
		}),
	}
end

return useTTSheetSlots