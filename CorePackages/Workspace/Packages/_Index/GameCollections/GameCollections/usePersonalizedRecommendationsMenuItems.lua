local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local IconName = Foundation.Enums.IconName

local function usePersonalizedRecommendationsMenuItems(surfaceKey: string?)
	local localization = useLocalization({ label = "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations" })

	return React.useMemo(function()
		if surfaceKey == nil then
			return nil
		end

		local v = {
			id = "personalizedRecommendations",
			icon = IconName.Gear,
			text = localization.label,
			onActivated = function()
				local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
				AccountSettingsEntryPoints.openAccountSettings(
					AccountSettingsEntryPoints.Page.PersonalizedRecommendations,
					{ surfaceKey = surfaceKey }
				)
			end,
		}
		return { v }
	end, { surfaceKey, localization.label })
end

return usePersonalizedRecommendationsMenuItems