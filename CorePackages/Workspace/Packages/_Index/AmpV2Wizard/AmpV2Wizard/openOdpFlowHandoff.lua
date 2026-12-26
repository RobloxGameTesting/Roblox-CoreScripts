local Package = script.Parent.Parent
local AppPage = require(Package.RobloxAppEnums).AppPage
local NavigationRodux = require(Package.NavigationRodux)
local FFlagSignalsNavP3Dispatch = require(Package.SharedFlags).FFlagSignalsNavP3Dispatch
local NavigationCommands = require(Package.RobloxAppNavigation).NavigationCommands

return function(extraProps)
	return function(object)
		local v = { name = AppPage.AmpV2Wizard, extraProps = extraProps }

		local page
		if FFlagSignalsNavP3Dispatch then
			page = NavigationRodux.GetLegacyNavigationStore(false).getCurrentPage(false)
		else
			page = NavigationRodux.Selectors.selectCurrentLegacyPage(object:getState())
		end
		local pageExtraProps = page.extraProps
		local odpSessionId
		if extraProps.flow and extraProps.flow.name == "OdpCheckpointResume" then
			odpSessionId = extraProps.flow.props.odpSessionId
		end

		if
			odpSessionId
			and page.name == AppPage.AmpV2Wizard
			and pageExtraProps
			and pageExtraProps.flow
			and pageExtraProps.flow.name == "OdpCheckpointResume"
			and pageExtraProps.flow.props.odpSessionId == odpSessionId
		then
			return
		end
		local isGenericWebPage = page.name == AppPage.GenericWebPage
		if FFlagSignalsNavP3Dispatch then
			if isGenericWebPage then
				NavigationCommands.fromWebView(NavigationCommands.fromLegacyPage(v), true)
			else
				NavigationCommands.down(NavigationCommands.fromLegacyPage(v), true)
			end
		elseif isGenericWebPage then
			object:dispatch(NavigationRodux.Thunks.NavigateFromWebView(v, true))
		else
			object:dispatch(NavigationRodux.Thunks.NavigateDown(v, true))
		end
	end
end