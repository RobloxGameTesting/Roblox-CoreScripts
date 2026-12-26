local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo

local IconWithTextCell = require(AppChat.Components.Cells.IconWithTextCell)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local v = {
	groupNameText = "groupName",
	iconImage = nil,
	onActivated = nil,
	LayoutOrder = 1,
	iconCellWidth = 60,
	isDisabled = false,
	cellHeight = 36,
	style = nil,
	paddingBottom = 12,
}

function GroupNameEntryCell(p)
	local joined = Cryo.Dictionary.join(v, p)

	local size_300 = if joined.isDisabled then joined.style.Tokens.Size.Size_300 else 0

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = joined.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
	}, {
		padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, size_300),
			PaddingBottom = UDim.new(0, joined.paddingBottom),
		}),
	}, {
		IconWithText = React.createElement(IconWithTextCell, {
			primaryIcon = if joined.isDisabled then nil else joined.iconImage,
			Text = joined.groupNameText,
			iconCellWidth = joined.iconCellWidth,
			showDivider = false,
			isDisabled = joined.isDisabled,

			onActivated = joined.onActivated,
			LayoutOrder = 1,
			Size = UDim2.new(1, -size_300, 0, joined.cellHeight),

			style = joined.style,
			testId = if FFlagDebugAppChatEnableDomLocators
				then DomLocators.chatDetailsListActionButton(joined.groupNameText)
				else nil,
		}),
	})
end

return memo(GroupNameEntryCell)