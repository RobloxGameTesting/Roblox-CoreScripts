local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(SocialTabsPage.Common.Types)

local function useLocalizedTabs(items)
	local tabLabelKeysById = React.useMemo(function()
		local tabLabelKeysById = {}
		for _, item in items do
			tabLabelKeysById[item.id] = item.tabLabelKey
		end
		return tabLabelKeysById
	end, { items })

	local localization = useLocalization(tabLabelKeysById)

	return React.useMemo(function()
		return Cryo.List.map(items, function(item)
			return {
				id = item.id,
				text = localization[item.id],
			}
		end)
	end, { items, localization })
end

return useLocalizedTabs