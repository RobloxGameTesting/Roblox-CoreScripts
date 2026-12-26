local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local ExpChatShared = require(parent.ExpChatShared)

local useCursor = UIBlox.App.SelectionCursor.useCursor

local Config = require(ExpChat.Config)

local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatChannelChipMaxWidth = require(ExpChat.Flags.FFlagExpChatChannelChipMaxWidth)

return function(props)
	local selectionImageObject = useCursor()
	local flag = (props.targetTextChannelDisplayName or "") ~= ""
	local v = GetFFlagTextChatEnableUniverseChatTabs() and not props.developerChannelTabsEnabled
	local visible = flag and (not props.isChannelBarVisible or v)

	local chip = React.createElement(
		"TextButton",
		{
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Font = Config.ChatInputBarFont,
			SelectionImageObject = selectionImageObject,
			Size = UDim2.fromScale(0, 1),
			Text = props.targetTextChannelDisplayName or "",
			TextColor3 = Config.ChatInputBarTextColor3,
			TextSize = Config.ChatInputBarTextSize,
			TextTransparency = props.transparency or 1,
			TextTruncate = if FFlagExpChatChannelChipMaxWidth then Enum.TextTruncate.SplitWord else nil,
			TextWrapped = not FFlagExpChatChannelChipMaxWidth,
			Visible = visible,
			[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
			[React.Event.Activated] = props.onChannelChipActivated,
		},
		if FFlagExpChatChannelChipMaxWidth then {
			FlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink }),
		} else nil
	)

	if not FFlagExpChatChannelChipMaxWidth then
		return chip
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.4, 0),
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Chip = chip,
	})
end