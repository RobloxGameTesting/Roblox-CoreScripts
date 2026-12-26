local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local Responsive = require(parent.Responsive)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local TextKeys = require(ProfilePlatform.Common.TextKeys)

local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local Sources = SocialLuaAnalytics.Analytics.Enums.Sources

local function getEnterFrom(text: string?) -- 1 equivalent call inferred from this helper
	if text then
		if string.find(text, "^ExperienceDetailsPage") or string.find(text, "^GameDetails") then
			return "games"
		end
		if text == "ItemDetailsPage" then
			return "catalog"
		end
	end
	return Sources.ProfilePlatform
end

local function makeViewGroupPage(groupId: string, onClose, text: string?)
	local isDirectional = Responsive.GetInputModeStore(false).getPreferredInputType(false) == Responsive.Input.Directional
	local viewGroupPage

	if FFlagEnableGroupOverviewPane and not isDirectional then
		viewGroupPage = {
			name = AppPage.Groups,
			extraProps = {
				groupId = groupId,
				source = Sources.ProfilePlatform,
				enterFrom = if FFlagEnableGroupSidebarSdui then getEnterFrom(text) else nil, -- inferred equivalent call
			},
		}
	else
		viewGroupPage = {
			name = AppPage.GenericWebPage,
			detail = UrlBuilder.user.group({ groupId = groupId }),
			extraProps = {
				titleKey = TextKeys.Community,
				onClose = onClose,
			},
		}
	end

	return viewGroupPage
end

return makeViewGroupPage