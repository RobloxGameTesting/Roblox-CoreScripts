local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local DiscoveryRouting = require(parent.DiscoveryRouting)
local OpenInfoPeekView = DiscoveryRouting.OpenInfoPeekView
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local Responsive = require(parent.Responsive)
local useIsSpatial = Responsive.useIsSpatial

local function useOpenInformationPopover(titleText: string?, bodyText: string?)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local isSpatial = useIsSpatial()

	local localization = useLocalization({ gotIt = "Feature.Avatar.Action.GotIt" })

	local callback = React.useCallback(function()
		if isSpatial then
			navigation.navigate(AvatarScreen.GenericPrompt, {
				titleText = titleText,
				bodyText = bodyText,
				buttonText = localization.gotIt,
			})
		else
			dispatch(OpenInfoPeekView(titleText or "", bodyText or ""))
		end
	end, { titleText, bodyText, localization.gotIt, dispatch, navigation, isSpatial })

	if bodyText == nil or bodyText == "" then
		return nil
	end

	return callback
end

return useOpenInformationPopover