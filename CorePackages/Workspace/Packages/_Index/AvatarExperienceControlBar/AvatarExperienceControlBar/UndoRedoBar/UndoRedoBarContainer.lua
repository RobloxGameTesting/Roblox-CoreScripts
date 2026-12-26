local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)

local useUndoRedoBarViewModel = require(script.Parent.useUndoRedoBarViewModel)
local IconOnlyMenu = require(AvatarExperienceControlBar.Components.IconOnlyMenu)
local BaseControlBarContainer = require(AvatarExperienceControlBar.BaseControlBarContainer)

local FFlagAXResetAvatarButton = require(parent.AvatarExperienceFlags).FFlagAXResetAvatarButton

local function UndoRedoBarContainer(props)
	local undoRedoBarViewModel = useUndoRedoBarViewModel()
	if FFlagAXResetAvatarButton then
		return (React.createElement(BaseControlBarContainer, {
			config = undoRedoBarViewModel.items,
			onActiveMenuItemChanged = function() end,
			LayoutOrder = props.LayoutOrder,
		}))
	end
	return (React.createElement(IconOnlyMenu, {
		items = undoRedoBarViewModel.items,
		direction = if props.direction then props.direction else "horizontal",
		LayoutOrder = props.LayoutOrder,
	}))
end

return React.memo(UndoRedoBarContainer)