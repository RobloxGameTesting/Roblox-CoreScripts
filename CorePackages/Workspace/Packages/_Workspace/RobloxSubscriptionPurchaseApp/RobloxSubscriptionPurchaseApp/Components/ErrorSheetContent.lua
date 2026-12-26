local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)

local Sheet = Foundation.Sheet
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Button = Foundation.Button
local IconName = Foundation.Enums.IconName
local useTokens = Foundation.Hooks.useTokens
local FillBehavior = Foundation.Enums.FillBehavior
local ButtonVariant = Foundation.Enums.ButtonVariant

local function mapErrorReasonToCopy(signalState, localization)
	local bySignalState = {
		[ErrorReason.GenericError] = { localization.GenericErrorTitle, localization.GenericErrorBody },
		[ErrorReason.AlreadySubscribed] = { localization.AlreadySubscribedTitle, localization.AlreadySubscribedBody },
		[ErrorReason.UnsupportedPlatform] = {
			localization.UnsupportedPlatformTitle,
			localization.UnsupportedPlatformBody,
		},
		[ErrorReason.ReferralIneligible] = { localization.GenericErrorTitle, localization.ReferralIneligibleBody },
		[ErrorReason.ReferralSelfReferral] = { localization.GenericErrorTitle, localization.ReferralSelfReferralBody },
	}
	local entry = bySignalState[signalState]
	if entry then
		return { title = entry[1], body = entry[2] }
	end
	return { title = localization.GenericErrorTitle, body = localization.GenericErrorBody }
end

local function useErrorSheetSlots()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getErrorReason)
	local tokens = useTokens()
	local localization = useLocalization({
		okButton = "Features.Transfers.Action.Ok",
		GenericErrorTitle = "Feature.RobloxSubscription.Title.GenericError",
		GenericErrorBody = "Feature.RobloxSubscription.Body.GenericError",
		AlreadySubscribedTitle = "Feature.RobloxSubscription.Title.AlreadySubscribed",
		AlreadySubscribedBody = "Feature.RobloxSubscription.Body.AlreadySubscribed",
		UnsupportedPlatformTitle = "Feature.RobloxSubscription.Title.UnsupportedPlatform",
		UnsupportedPlatformBody = "Feature.RobloxSubscription.Body.UnsupportedPlatform",
		ReferralIneligibleBody = "Feature.RobloxSubscription.Description.NoLongerValidReferralGenericError",
		ReferralSelfReferralBody = "Feature.RobloxSubscription.Message.AlreadySubscribed",
	})

	local mappedErrorReason = React.useMemo(function()
		return mapErrorReasonToCopy(signalState, localization)
	end, { signalState, localization })

	local onActivated = React.useCallback(function()
		completeRobloxSubscriptionUpsellFlow()
	end, {})

	return React.useMemo(function()
		return {
			Header = React.createElement(
				Sheet.Header,
				{ hasCloseAffordance = true },
				{
					TitleRow = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "auto-xy gap-small row" },
						{
							Title = React.createElement(Text, {
								Text = mappedErrorReason.title,
								tag = "auto-xy text-heading-small content-emphasis text-align-x-center",
							}),
						}
					),
				}
			),
			Content = React.createElement(
				Sheet.Content,
				{ LayoutOrder = 2 },
				{
					Body = React.createElement(
						View,
						{ tag = "col size-full-0 auto-y align-x-center gap-medium padding-x-large" },
						{
							CenterIcon = React.createElement(Icon, {
								LayoutOrder = 1,
								name = IconName.TriangleExclamation,
								size = tokens.Size.Size_1200,
							}),
							BodyText = React.createElement(Text, {
								LayoutOrder = 2,
								Text = mappedErrorReason.body,
								tag = "size-full-0 auto-y text-body-medium content-default text-align-x-center text-wrap",
							}),
						}
					),
				}
			),
			Actions = React.createElement(
				Sheet.Actions,
				{ LayoutOrder = 3 },
				{
					React.createElement(
						View,
						{
							LayoutOrder = 1,
							tag = "row wrap auto-xy align-y-center align-x-center size-full-0 gap-medium",
						},
						{
							React.createElement(Button, {
								LayoutOrder = 1,
								text = localization.okButton,
								onActivated = onActivated,
								fillBehavior = FillBehavior.Fill,
								variant = ButtonVariant.Emphasis,
							}),
						}
					),
				}
			),
		}
	end, { mappedErrorReason, localization.okButton, onActivated })
end

return useErrorSheetSlots