local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local Service = require(ChromeShared.Service)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local useObservableValue = require(ChromeShared.Hooks.useObservableValue)

local function NineDotNotificationBadge(props)
	local clone = table.clone(props.iconHostProps)
	clone.showNineDotActivityIndicator = useObservableValue(
		Service:nineDotActivityIndicatorVisible()
	) == true
	return React.createElement(props.NotificationBadge, clone)
end

return NineDotNotificationBadge