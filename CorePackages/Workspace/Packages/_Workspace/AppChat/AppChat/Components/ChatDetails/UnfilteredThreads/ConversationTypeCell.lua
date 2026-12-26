local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize

local BaseCell = require(AppChat.Components.Cells.BaseCell)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local v = {
	bodyText = "Placeholder body",
	iconImage = nil,
	iconSize = IconSize.Small,
	iconCellWidth = 30,
	shouldShowIcon = true,
	cellHeight = 28,
	onIconActivated = function() end,
}

local function ConversationTypeCell(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style
	local theme = joinedStyle.Theme
	local size_300 = joinedStyle.Tokens.Size.Size_300
	local tokens = useTokens()
	local isInExperience = useIsInExperience()
	local state, setState = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	return React.createElement(BaseCell, {
		Size = UDim2.new(1, 0, 0, joined.cellHeight),
		BackgroundColor3 = if isInExperience then tokens.Color.None.Color3 else theme.BackgroundDefault.Color,
		BackgroundTransparency =
			if isInExperience then tokens.Color.None.Transparency else joinedStyle.Theme.BackgroundDefault.Transparency,
		LayoutOrder = joined.layoutOrder,
		Selectable = false,
		dividerColor3 = theme.Divider.Color,
		dividerTransparency = theme.Divider.Transparency,
		isDisabled = true,
		showDivider = false,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, size_300),
			PaddingRight = UDim.new(0, size_300),
		}),
		Content = React.createElement(Foundation.View, {
			tag = "row size-full align-y-center",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, {
			Text = React.createElement(Foundation.Text, {
				LayoutOrder = 1,
				Text = joined.bodyText,
				sizeConstraint = {
					MaxSize = state:map(function(value: number): Vector2
						local difference = value - (if joined.shouldShowIcon then joined.iconCellWidth else 0)
						return Vector2.new(if difference > 0 then difference else math.huge, math.huge)
					end),
				},
				tag = "size-0-full auto-x content-emphasis text-align-x-left text-title-large text-truncate-end",
			}),
			InfoIcon = if joined.shouldShowIcon
				then React.createElement(IconButton, {
					backgroundTransparency = 1,
					icon = joined.iconImage,
					iconColor3 = theme.IconDefault.Color,
					iconSize = joined.iconSize,
					iconTransparency = theme.IconDefault.Transparency,
					layoutOrder = 2,
					size = UDim2.fromOffset(joined.iconCellWidth, joined.iconCellWidth),
					onActivated = joined.onIconActivated,
				})
				else nil,
		}),
	})
end

return ConversationTypeCell