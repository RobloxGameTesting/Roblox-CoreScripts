local CorePackages = game:GetService("CorePackages")
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local FocusRoot = require(CorePackages.Workspace.Packages.FocusNavigationUtils).FocusRoot

local React = require(CorePackages.Packages.React)
local RobloxAppEnums = require(CorePackages.Workspace.Packages.RobloxAppEnums)

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local DeviceType = RobloxAppEnums.DeviceType

function OverscanWrapper(props)
	return function(props2)
		local styleOverride = { deviceType = DeviceType.Console }

		return React.createElement(CoreScriptsRootProvider, { styleOverride = styleOverride }, {
			FocusNavigationCoreScriptsWrapper = React.createElement(
				FocusRoot,
				{
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
					isIsolated = true,
					isAutoFocusRoot = true,
				},
				{
					Overscan = React.createElement(props, props2),
				}
			),
		})
	end
end

return OverscanWrapper