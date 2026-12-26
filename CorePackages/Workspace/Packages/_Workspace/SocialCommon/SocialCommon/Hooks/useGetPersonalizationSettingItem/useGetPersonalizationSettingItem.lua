local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local Foundation = require(parent.Foundation)
local IconName = Foundation.Enums.IconName

local SocialPersonalizationSurfaceKeys = require(SocialCommon.Enums.SocialPersonalizationSurfaceKeys)

local Gear = IconName.Gear

local functions = {
	[SocialPersonalizationSurfaceKeys.Friends_AddFriends_PeopleYouMayKnow] = function(p)
		return p.getShowInContextPersonalizedRecommendationsFriendsAddFriendsPeopleYouMayKnow()
	end,
	[SocialPersonalizationSurfaceKeys.Home_PeopleYouMayKnow] = function(p)
		return p.getShowInContextPersonalizedRecommendationsHomePeopleYouMayKnow()
	end,
	[SocialPersonalizationSurfaceKeys.Friends_AddFriends_Search] = function(p)
		return p.getShowInContextPersonalizedRecommendationsFriendsAddFriendsSearch()
	end,
	[SocialPersonalizationSurfaceKeys.Search_Omnisearch_People] = function(p)
		return p.getShowInContextPersonalizedRecommendationsSearchOmnisearchPeople()
	end,
}

local function useGetPersonalizationSettingItem(p)
	local surfaceKey = p.surfaceKey
	local openPersonalizationSettings = p.openPersonalizationSettings

	local appPolicy = useAppPolicy(function(p)
		if not p.getShowInContextPersonalizedRecommendationsSettings() then
			return false
		end
		local fn = functions[surfaceKey]
		return if fn then fn(p) else false
	end)

	local localization = useLocalization({
		personalizationSettingsLabel = "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations",
	})
	local personalizationSettingsLabel = localization.personalizationSettingsLabel

	return React.useMemo(function()
		if not appPolicy then
			return nil
		end
		return {
			id = "personalizationSettings",
			icon = Gear,
			text = personalizationSettingsLabel,
			onActivated = function()
				openPersonalizationSettings(surfaceKey)
			end,
		}
	end, { appPolicy, personalizationSettingsLabel, surfaceKey, openPersonalizationSettings })
end

return useGetPersonalizationSettingItem