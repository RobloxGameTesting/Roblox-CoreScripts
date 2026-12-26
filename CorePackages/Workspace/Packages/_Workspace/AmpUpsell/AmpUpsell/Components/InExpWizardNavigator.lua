local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local RoactNavigation = require(parent.RoactNavigation)
local React = require(parent.React)
local WizardContainer = require(AmpUpsell.Components.WizardContainer)
local Enums = require(AmpUpsell.Common.Enums)
local ActionTypeEnum = Enums.ActionTypeEnum

local useNavigation = require(parent.Navigation).useNavigation
local createLazyComponent = require(parent.RoactUtils).Components.createLazyComponent
local FAEUpsellContainer = require(AmpUpsell.Components.Upsells.FacialAgeEstimation.FAEUpsellContainer)
local IDVUpsellContainer = require(AmpUpsell.Components.Upsells.IdentityVerification.IDVUpsellContainer)
local Cryo = require(parent.Cryo)
local AppScreens = require(AmpUpsell.Common.AppScreens)
local WebViewServiceWrapper = require(AmpUpsell.Components.WebViewServiceWrapper)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local AccountSettingsUpsell = require(AmpUpsell.Components.Upsells.AccountSettingsUpsell)
local VPCUpsellContainer = require(AmpUpsell.Components.Upsells.ParentalRequest.VPCUpsellContainer)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName

local _ = {
	Wizard = "Wizard",
	FAEUpsell = "FAEUpsell",
	IDVUpsell = "IDVUpsell",
	AccountSettingsUpsell = "AccountSettingsUpsell",
	SubscriptionUpsell = "SubscriptionUpsell",
	VPCUpsell = "VPCUpsell",
}

local function fn(options)
	local navigation = useNavigation()

	local openAccountSettingsUpsell = React.useCallback(function(options)
		local function openAccountSettings(title)
			navigation.push(AppScreens.GenericWebPage, {
				detail = UrlBuilder.static.settings.account(),
				extraProps = { title = title },
			})
		end

		local joined = Cryo.Dictionary.join(options or {}, { openAccountSettings = openAccountSettings })
		navigation.push("AccountSettingsUpsell", { extraProps = joined })
	end, { navigation })

	local callback = React.useCallback(function(extraProps)
		navigation.push("IDVUpsell", { extraProps = extraProps })
	end, { navigation })

	local openUpsells = {
		[ActionTypeEnum.AgeEstimation] = React.useCallback(function(extraProps)
			navigation.push("FAEUpsell", { extraProps = extraProps })
		end, { navigation }),
		[ActionTypeEnum.GovernmentId] = callback,
		[ActionTypeEnum.Subscription] = React.useCallback(function(extraProps)
			navigation.push("SubscriptionUpsell", { extraProps = extraProps })
		end, { navigation }),
		[ActionTypeEnum.ParentConsent] = React.useCallback(function(extraProps)
			navigation.push("VPCUpsell", { extraProps = extraProps })
		end, { navigation }),
		[ActionTypeEnum.ParentLink] = React.useCallback(function(extraProps)
			navigation.push("VPCUpsell", { extraProps = extraProps })
		end, { navigation }),
	}

	local joined = Cryo.Dictionary.join(options or {}, {
		openUpsells = openUpsells,
		openAccountSettingsUpsell = openAccountSettingsUpsell,
	})
	return React.createElement(WizardContainer, joined)
end

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(
	{
		{
			Wizard = {
				screen = function(p)
					local navigation = useNavigation()
					local props = navigation.getParam("extraProps")

					if not props and p and p.screenProps then
						props = p.screenProps.extraProps
					end
					return React.createElement(fn, props)
				end,
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},
		{
			FAEUpsell = {
				screen = createLazyComponent(function()
					return FAEUpsellContainer
				end),
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},
		{
			IDVUpsell = {
				screen = createLazyComponent(function()
					return function()
						local navigation = useNavigation()
						local param = navigation.getParam("extraProps")
						return React.createElement(IDVUpsellContainer, param)
					end
				end),
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},
		{
			SubscriptionUpsell = {
				screen = function(p)
					local navigation = p.navigation

					local param = navigation.getParam("extraProps") or {}
					React.useEffect(
						function()
							local initiateRobloxSubscriptionPurchase = RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
								param.purchaseUIOptions,
								{
									onFlowComplete = function(p)
										if p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded then
											if param.onSuccess then
												param.onSuccess()
											end
										elseif p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseFailed then
											if param.onFailure then
												param.onFailure()
											elseif param.onCancel then
												param.onCancel()
											end
										elseif param.onCancel then
											param.onCancel()
										end
									end,
								},
								nil,
								param.surfaceName or SurfaceName.Unspecified,
								param.surfaceContext or RobloxSubscriptionPurchaseApp.SurfaceContext.Unspecified,
								nil,
								param.analyticsContext
							)
							return function()
								if initiateRobloxSubscriptionPurchase then
									initiateRobloxSubscriptionPurchase()
								end
							end
						end,
						{
							param.analyticsContext,
							param.onCancel,
							param.onFailure,
							param.onSuccess,
							param.purchaseUIOptions,
							param.surfaceContext,
							param.surfaceName,
						}
					)
					return React.createElement(React.Fragment, {})
				end,
				navigationOptions = {
					transparent = true,
					overlayEnabled = false,
				},
			},
		},

		{
			AccountSettingsUpsell = {
				screen = createLazyComponent(function()
					return function()
						local navigation = useNavigation()
						local param = navigation.getParam("extraProps")
						return React.createElement(AccountSettingsUpsell, param)
					end
				end),
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},
		{
			VPCUpsell = {
				screen = createLazyComponent(function()
					return function()
						local navigation = useNavigation()
						local param = navigation.getParam("extraProps")
						return React.createElement(VPCUpsellContainer, param)
					end
				end),
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},

		{
			[AppScreens.GenericWebPage] = {
				screen = function()
					local navigation = useNavigation()
					local param = navigation.getParam("detail")
					local param2 = navigation.getParam("extraProps")
					local webViewServiceWrapper = WebViewServiceWrapper.new({
						url = param,
						title = param2.title or "",
						closeCallback = function()
							navigation.pop()

							if param2.onClose then
								param2.onClose()
							end
						end,
					})
					webViewServiceWrapper:open()
				end,
				navigationOptions = {
					transparent = true,
					overlayEnabled = true,
				},
			},
		},
	},
	{
		initialRouteName = "Wizard",
		transitionConfig = function()
			return {
				transitionSpec = { frequency = 100_000, dampingRatio = 1 },
			}
		end,
	}
)

local appContainer = RoactNavigation.createAppContainer(robloxStackNavigator)

return appContainer