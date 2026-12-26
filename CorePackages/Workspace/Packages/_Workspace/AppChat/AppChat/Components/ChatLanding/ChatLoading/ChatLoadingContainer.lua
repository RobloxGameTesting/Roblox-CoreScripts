local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local withStyle = require(parent.UIBlox).Style.withStyle
local ChatLoadingIndicator = require(script.Parent.ChatLoadingIndicator)

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local ChatLoadingContainer = Roact.PureComponent:extend("ChatLoadingContainer")

ChatLoadingContainer.defaultProps = {
	topBarHeight = 0,
	cellHeight = 64,
	cellWidth = 375,
	topPadding = if FFlagAppIaScrollAway then 0 else nil,
}

function ChatLoadingContainer:render()
	local pageBackgroundTransparency = self.props.pageBackgroundTransparency
	return withStyle(function(p)
		return Roact.createElement("Frame", {
			Name = "ChatLoadingContainer",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = p.Theme.BackgroundDefault.Color,
			BackgroundTransparency = if pageBackgroundTransparency ~= nil
				then pageBackgroundTransparency
				else p.Tokens.Color.None.Transparency,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				FillDirection = Enum.FillDirection.Vertical,
			}),
			UIPadding = if FFlagAppIaScrollAway and self.props.topPadding > 0
				then Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, self.props.topPadding),
				})
				else nil,

			ChatLoadingFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				ChatLoadingIndicator = Roact.createElement(ChatLoadingIndicator, {
					cellHeight = self.props.cellHeight,
					cellWidth = self.props.cellWidth,
					pageBackgroundTransparency = pageBackgroundTransparency,
				}),
			}),
		})
	end)
end

return ChatLoadingContainer