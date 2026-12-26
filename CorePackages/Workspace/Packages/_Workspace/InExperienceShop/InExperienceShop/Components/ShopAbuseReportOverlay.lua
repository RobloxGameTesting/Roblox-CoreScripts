local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Http = require(parent.Http)
local requestInternalWrapper = Http.NetworkLayers.requestInternalWrapper
local CoreScriptsRootProvider = require(parent.CoreScriptsRoactCommon).CoreScriptsRootProvider
local RoactNavigation = require(parent.RoactNavigation)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactServices = require(parent.RoactServices).RoactServices
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local DynamicReportContainer = require(parent.GenericAbuseReporting.DynamicReportContainer)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)

local value = {
	isFocused = function(): boolean
		return true
	end,
	addListener = function(_: string, _)
		return {
			remove = function() end,
		}
	end,
}

local function ShopAbuseReportOverlay(props)
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, {
		Providers = React.createElement(CoreScriptsRootProvider, {}, {
			Navigation = React.createElement(RoactNavigation.Provider, { value = value }, {
				Services = React.createElement(RoactServices.ServiceProvider, {
					services = {
						[RoactNetworking] = requestInternalWrapper(HttpService),
					},
				}, {
					FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
						frameProps = { Size = UDim2.fromScale(1, 1) },
						surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
						isIsolated = true,
						isAutoFocusRoot = true,
					}, {
						DynamicReport = React.createElement(DynamicReportContainer, {
							abuseVector = props.abuseVector,
							targetId = props.targetId,
							onClose = props.onClose,
						}),
					}),
				}),
			}),
		}),
	})
end

return ShopAbuseReportOverlay