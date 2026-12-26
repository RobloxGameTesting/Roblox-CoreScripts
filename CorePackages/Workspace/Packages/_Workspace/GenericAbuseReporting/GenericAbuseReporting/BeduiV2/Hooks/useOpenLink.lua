local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local VRService = game:GetService("VRService")

local AppLinking = require(parent.RoactServiceTags).AppLinking
local default = require(parent.LinkingProtocol).LinkingProtocol.default
local NavigationRodux = require(parent.NavigationRodux)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local AppPage = RobloxAppEnums.AppPage
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local usePreferredInput = Responsive.usePreferredInput
local useRoactService = RobloxAppHooks.useRoactService

local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function useOpenLink()
	local dispatch = useDispatch()
	local roactService = useRoactService(AppLinking)
	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	return React.useCallback(function(title: string, detail: string?)
		if detail then
			if roactService then
				if isDirectional or VRService.VREnabled then
					roactService:openURL(detail)
				else
					local v = {
						name = AppPage.GenericWebPage,
						detail = detail,
						extraProps = { title = title },
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						dispatch(NavigateDown(v))
					end
				end
			else
				default:openURL(detail)
			end
		end
	end, { roactService, dispatch, isDirectional })
end

return useOpenLink