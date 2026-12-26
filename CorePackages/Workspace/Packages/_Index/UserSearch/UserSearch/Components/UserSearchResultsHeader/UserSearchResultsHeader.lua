local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local CollectionHeader = require(parent.CollectionViews).CollectionHeader

local Foundation = require(parent.Foundation)
local View = Foundation.View

local SocialCommon = require(parent.SocialCommon)
local useGetPersonalizationSettingItem = SocialCommon.Hooks.useGetPersonalizationSettingItem

local function openPersonalizationSettings(surfaceKey: string)
	local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
	AccountSettingsEntryPoints.openAccountSettings(AccountSettingsEntryPoints.Page.PersonalizedRecommendations, {
		surfaceKey = surfaceKey,
	})
end

local function UserSearchResultsHeader(props)
	local getPersonalizationSettingItem = useGetPersonalizationSettingItem({
		surfaceKey = props.personalizationSettingsSurfaceKey or "",
		openPersonalizationSettings = openPersonalizationSettings,
	})
	local menuItems = React.useMemo(function()
		return if getPersonalizationSettingItem then { getPersonalizationSettingItem } else nil
	end, { getPersonalizationSettingItem })

	if not menuItems then
		return nil
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		Header = React.createElement(CollectionHeader, {
			title = props.title,
			menuItems = menuItems,
		}),
	})
end

return UserSearchResultsHeader