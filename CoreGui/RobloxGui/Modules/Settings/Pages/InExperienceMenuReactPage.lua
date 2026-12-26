local CorePackages = game:GetService("CorePackages")

local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)
local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal

local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local Package = script.Parent.Parent

local EnumReactPage = require(Package.EnumReactPage)
local PortalWithFoundationStylelink = require(Package.Components.PortalWithFoundationStylelink)
local ReactPageSignal = require(Package.ReactPageSignal)
local Traversal = require(Package.Components.Traversal)

local TraversalHistoryPage = Traversal.TraversalHistoryPage

local function InExperienceMenuReactPage(props, _)
	local reactPageSignal = ReactPageSignal(false)
	local signalState = SignalsReact.useSignalState(reactPageSignal.currentReactPage)

	local page
	if signalState == EnumReactPage.TraversalHistory then
		page = React.createElement(TraversalHistoryPage)
	end

	React.useEffect(function()
		if signalState then
			props.onMount()
			return props.onUnmount
		end
	end, { signalState })

	React.useEffect(function()
		local connection = SettingsShowSignal:connect(function(flag)
			if not flag then
				props.onUnmount()
			end
		end)
		return function()
			connection:Disconnect()
		end
	end, {})

	return React.createElement(PortalWithFoundationStylelink, { parent = props.mountTo }, {
		Page = page,
	})
end

return React.memo(React.forwardRef(InExperienceMenuReactPage))