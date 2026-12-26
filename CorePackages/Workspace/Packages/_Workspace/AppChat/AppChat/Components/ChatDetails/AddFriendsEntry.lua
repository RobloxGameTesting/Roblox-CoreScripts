local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local IconWithTextCell = require(AppChat.Components.Cells.IconWithTextCell)

local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local v = {
	Text = "(translated 'add friends' text here)",
	iconImage = nil,
	iconSize = 36,
	iconCellWidth = 60,
	cellHeight = 64,
	onActivated = nil,
	LayoutOrder = 0,
	style = nil,
}

function AddFriendsEntry(entry)
	local joined = Cryo.Dictionary.join(v, entry)
	return React.createElement(IconWithTextCell, {
		Size = UDim2.new(1, 0, 0, joined.cellHeight),
		primaryIcon = joined.iconImage,
		primaryIconSize = joined.iconSize,
		iconCellWidth = joined.iconCellWidth,
		Text = joined.Text,
		onActivated = joined.onActivated,
		LayoutOrder = joined.LayoutOrder,
		style = joined.style,
		showDivider = false,
		testId =
			if FFlagDebugAppChatEnableDomLocators then DomLocators.chatDetailsListActionButton(joined.Text) else nil,
	})
end

return memo(AddFriendsEntry)