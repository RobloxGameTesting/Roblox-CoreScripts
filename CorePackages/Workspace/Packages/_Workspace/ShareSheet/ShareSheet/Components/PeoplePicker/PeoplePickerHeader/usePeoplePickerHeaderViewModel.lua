local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local useLocalization = require(parent.Localization).Hooks.useLocalization

local PeoplePickerHeaderView = require(script.Parent.PeoplePickerHeaderView)

local function usePeoplePickerHeaderViewModel(data)
	local localization = useLocalization({ searchPlaceholder = "CommonUI.Controls.Action.Search" })

	return {
		goBack = data.goBack,
		onQueryChanged = data.setQuery,
		query = data.query,
		searchPlaceholder = localization.searchPlaceholder,
	}
end

return usePeoplePickerHeaderViewModel