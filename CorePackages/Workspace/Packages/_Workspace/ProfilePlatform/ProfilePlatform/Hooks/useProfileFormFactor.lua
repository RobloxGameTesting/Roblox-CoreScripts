local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local FormFactor = require(parent.FormFactor)
local formFactor = FormFactor.Enums.FormFactor
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local splitPaneStore = if FFlagEnableSplitPane then require(parent.SplitPane).SplitPaneStore else nil
local useSignalState = require(parent.SignalsReact).useSignalState

local Enums = require(ProfilePlatform.Common.Enums)

return function()
	local result = useSelector(function(p)
		return p.FormFactor
	end)

	local signalState =
		if FFlagEnableSplitPane then useSignalState(splitPaneStore.getStore().getIsSplitPaneActive) else false

	local profileWrapperContext = useProfileWrapperContext()
	local isCommunity = profileWrapperContext.profileType == Enums.ProfileTypes.Community
	local isHomepageAd = profileWrapperContext.sourceInfo.source == Enums.Sources.HomepageAd

	local forceFullView = if FFlagAXEnableProfileTab then profileWrapperContext.forceFullView == true else nil
	local isFullView = forceFullView or isCommunity and isHomepageAd

	local result2 = React.useMemo(function()
		if result == formFactor.WIDE or signalState then
			return {
				formFactor = Enums.ProfileFormFactor.Wide,
				isFullView = isFullView,
			}
		end
		return {
			formFactor = Enums.ProfileFormFactor.PeekView,
			isFullView = isFullView,
		}
	end, { result, isFullView, signalState })

	return result2
end