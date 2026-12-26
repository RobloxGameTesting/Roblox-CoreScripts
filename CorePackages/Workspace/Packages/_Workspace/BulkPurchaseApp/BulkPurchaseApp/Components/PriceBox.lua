local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local IAPExperience = require(parent.IAPExperience)
local DiscountSummary = IAPExperience.DiscountSummary

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local BlackbirdUpsellBanner = RobloxSubscriptionPurchaseApp.Components.BlackbirdUpsellBanner
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local OfferExpiryBadge = AvatarExperienceCommon.Components.OfferExpiryBadge
local useDiscountSummaryProps = require(BulkPurchaseApp.Hooks.useDiscountSummaryProps)

local PriceBoxLine = require(script.Parent.PriceBoxLine)
local PriceBoxLineVariantEnum = require(BulkPurchaseApp.Enums.PriceBoxLineVariantEnum)
local FFlagAddTimerToBulkPurchaseBuyButton = require(BulkPurchaseApp.Flags.FFlagAddTimerToBulkPurchaseBuyButton)
local FIntBulkPurchaseEnabledCountdownMS = require(BulkPurchaseApp.Flags.FIntBulkPurchaseEnabledCountdownMS)
local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)
local FFlagBulkPurchaseTestPurchaseHint = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseTestPurchaseHint)

local options = {
	heading = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.TotalCost",
	currentBalanceLine = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.CurrentBalance",
	projectedBalanceLine = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.NewBalance",
	missingRobuxLine = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.MissingRobux",
	confirmCTA = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.ConfirmCTA",
	buyRobuxCTA = "CoreScripts.BulkPurchasePrompt.RequestPrompt.PriceBox.BuyRobuxCTA",
	testPurchaseDisclaimer = "IAPExperience.PurchasePrompt.Text.TestPurchase",
}

local Types = require(BulkPurchaseApp.Store.Types)

local function PriceBox(props)
	local localization = useLocalization(options)
	local discountSummaryProps = useDiscountSummaryProps(
		props.discountInformation,
		props.totalCost,
		if FFlagAXAddOffersToBulkPurchase and props.offerData then props.offerData.savingsSummary else nil
	)

	local children
	if FFlagAXAddOffersToBulkPurchase then
		local tokens = useTokens()
		children = React.useMemo(function()
			local children = {}

			local offersAvailable = if props.offerData then props.offerData.offersAvailable else nil
			local toggleOfferSelected = props.toggleOfferSelected
			if offersAvailable and toggleOfferSelected then
				for k, v in offersAvailable do
					children["Offer_" .. k] = React.createElement(
						"TextButton",
						{
							Text = "",
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Selectable = false,
							LayoutOrder = 0,
							[React.Event.Activated] = function()
								toggleOfferSelected(k)
							end,
						},
						{
							Content = React.createElement(Foundation.View, {
								tag = "row gap-medium auto-xy align-y-center",
								Position = UDim2.fromOffset(tokens.Stroke.Standard, 0),
							}, {
								Checkbox = React.createElement(Foundation.Checkbox, {
									label = v.localizedDescription,
									isChecked = v.selected,
									onActivated = function()
										toggleOfferSelected(k)
									end,
									size = Foundation.Enums.InputSize.Small,
									LayoutOrder = 1,
								}),
								ExpiryBadge = if v.expirationTimeUtc
									then React.createElement(OfferExpiryBadge, {
										layoutOrder = 2,
										expirationTimeInUTC = v.expirationTimeUtc,
									})
									else nil,
							}),
						}
					)
				end
			end

			return children
		end, { props.offerData, props.toggleOfferSelected })
	end

	return React.createElement(
		View,
		{ tag = "col align-x-center gap-xxlarge size-full-0 auto-y padding-xxlarge radius-medium bg-surface-100" },
		{
			LineItems = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col gap-large size-full-0 auto-y" },
				{
					BalanceLines = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y" },
						{
							PriceBoxCurrentBalance = React.createElement(PriceBoxLine, {
								text = localization.currentBalanceLine,
								amount = props.currentBalance,
								LayoutOrder = 1,
							}),
							PriceBoxProjectedBalance = React.createElement(PriceBoxLine, {
								text = if props.missingRobux
									then localization.missingRobuxLine
									else localization.projectedBalanceLine,
								amount = math.abs(props.totalCost - props.currentBalance),
								variant = if props.missingRobux then PriceBoxLineVariantEnum.Danger else nil,
								LayoutOrder = 2,
							}),
						}
					),
					OfferCheckboxes = if FFlagAXAddOffersToBulkPurchase and next(children) ~= nil
						then React.createElement(
							Foundation.View,
							{ tag = "col gap-medium size-full-0 auto-y padding-top-medium", LayoutOrder = 2 },
							children
						)
						else nil,

					DiscountSummary = if discountSummaryProps
						then React.createElement(View, {
							LayoutOrder = if FFlagAXAddOffersToBulkPurchase then 3 else 2,
							tag = "size-full-0 auto-y",
						}, {
							Content = React.createElement(DiscountSummary, discountSummaryProps),
						})
						else nil,

					PriceBoxHeader = React.createElement(PriceBoxLine, {
						text = localization.heading,
						amount = props.totalCost,
						originalPrice =
							if props.discountInformation then props.discountInformation.originalPrice else nil,
						variant = PriceBoxLineVariantEnum.Highlight,
						LayoutOrder = if FFlagAXAddOffersToBulkPurchase then 4 else 3,
					}),
				}
			),
			PriceBoxConfirmButton = React.createElement(Foundation.Button, {
				text = if props.missingRobux then localization.buyRobuxCTA else localization.confirmCTA,
				onActivated = props.onAccept or function() end,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				size = Foundation.Enums.InputSize.Medium,
				width = UDim.new(1, 0),
				ref = props.buttonRef,
				isDisabled = props.isDisabled,
				LayoutOrder = 2,
				inputDelay = if FFlagAddTimerToBulkPurchaseBuyButton
					then math.max(0, FIntBulkPurchaseEnabledCountdownMS) / 1000
					else nil,
			}),

			BlackbirdUpsellBanner = if FFlagAXAddPlusUpsellToBulkPurchase and props.shouldShowBlackbirdUpsellBanner and props.blackbirdUpsellBannerProductInfo and props.onBlackbirdUpsellActivated
				then React.createElement(BlackbirdUpsellBanner, {
					productInfo = props.blackbirdUpsellBannerProductInfo,
					onActivated = props.onBlackbirdUpsellActivated,
					LayoutOrder = 3,
				})
				else nil,

			TestPurchaseDisclaimer = if FFlagBulkPurchaseTestPurchaseHint and props.isTestPurchase
				then React.createElement(Foundation.Text, {
					LayoutOrder = 4,
					Text = localization.testPurchaseDisclaimer,
					tag = "wrap size-full-0 auto-y text-caption-small text-wrap text-align-x-center",
				})
				else nil,
		}
	)
end

return PriceBox