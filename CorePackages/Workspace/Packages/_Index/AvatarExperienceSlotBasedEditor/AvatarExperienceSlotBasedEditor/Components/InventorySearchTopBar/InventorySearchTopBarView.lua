local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local searchBar = require(parent.AvatarExperienceSearch).Components.SearchBar

local function InventorySearchTopBarView(props)
	return React.createElement(
		View,
		{ tag = "col align-y-center size-full padding-x-small" },
		{
			SearchBar = React.createElement(searchBar, {
				text = props.query,
				showCancelButton = true,
				useTopBarInputBackground = true,
				onFocus = props.onFocus,
				onClear = props.onClear,
				onCancel = props.onCancel,
				ref = props.searchBarRef,
			}),
		}
	)
end

return InventorySearchTopBarView