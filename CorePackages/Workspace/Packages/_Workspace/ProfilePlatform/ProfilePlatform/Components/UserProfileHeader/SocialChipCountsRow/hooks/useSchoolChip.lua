local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local Navigation = require(parent.Navigation)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)

local useNavigation = Navigation.useNavigation
local useLocalization = Localization.Hooks.useLocalization
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts

local function useSchoolChip(p)
	local navigation = useNavigation()
	local school = useProfileJsonComponent(Enums.Components.UserProfileHeader).school

	local localization = useLocalization({ classmates = TextKeys.Classmates })

	local classmates = React.useMemo(function()
		local isSameSchool = if school then school.isSameSchool else nil
		if isSameSchool then
			return localization.classmates
		end
		return nil
	end, { school, localization })

	local onActivated = React.useCallback(function()
		p.fireAnalyticsEvent(EventNames.SchoolButton)
		navigation.navigate(AppPage.Schools, {
			extraProps = { source = Contexts.PlayerProfile },
		})
	end, { p, navigation })

	return React.useMemo(function()
		if classmates == nil then
			return nil
		end

		return {
			text = classmates,
			layoutOrder = 0,
			isDisabled = false,
			onActivated = onActivated,
		}
	end, { classmates, onActivated })
end

return useSchoolChip