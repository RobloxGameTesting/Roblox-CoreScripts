local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local withStyle = require(parent.UIBlox).Style.withStyle

local LoadingAvatar = require(script.Parent.LoadingAvatar)
local TextPlaceholders = require(script.Parent.TextPlaceholders)

local ChatLoadingIndicator = Roact.PureComponent:extend("ChatLoadingIndicator")
ChatLoadingIndicator.defaultProps = {
	cellHeight = 64,
	avatarCellWidth = 60,
}

function ChatLoadingIndicator:init()
	function self.singleConversationPlaceholder(layoutOrder, flag)
		return withStyle(function(p)
			return Roact.createElement("Frame", {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 0, self.props.cellHeight),
				BackgroundTransparency = p.Tokens.Color.None.Transparency,
				BackgroundColor3 = p.Theme.BackgroundDefault.Color,
				BorderSizePixel = 0,
			}, {
				UIList = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 0),
					PaddingTop = UDim.new(0, 4),
				}),
				Content = Roact.createElement("Frame", {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 1, -1),
					BackgroundTransparency = 1,
				}, {
					UIList = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
					}),
					avatar = Roact.createElement(LoadingAvatar, {
						avatarImage = self.props.avatarImage,
						cellWidth = self.props.avatarCellWidth,
						cellHeight = self.props.cellHeight,
						LayoutOrder = 1,
					}),
					textPlaceholders = Roact.createElement(TextPlaceholders, {
						avatarCellWidth = self.props.avatarCellWidth,
						LayoutOrder = 2,
					}),
				}),
				bottomLineContainer = not flag and Roact.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundTransparency = 1,
					ZIndex = 2,
					ClipsDescendants = true,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, self.props.avatarCellWidth),
					}),
					bottomLine = Roact.createElement("Frame", {
						BackgroundColor3 = p.Theme.Divider.Color,
						Transparency = p.Theme.Divider.Transparency,
						Size = UDim2.new(1, 0, 1, 0),
						BorderSizePixel = 0,
					}),
				}),
			})
		end)
	end

	function self.allConversationPlaceholdersList()
		local singleConversationPlaceholders = {
			UIList = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
			}),
		}

		table.insert(singleConversationPlaceholders, self.singleConversationPlaceholder(1, false))
		table.insert(singleConversationPlaceholders, self.singleConversationPlaceholder(2, false))
		table.insert(singleConversationPlaceholders, self.singleConversationPlaceholder(3, true))

		return singleConversationPlaceholders
	end
end

function ChatLoadingIndicator:render()
	local pageBackgroundTransparency = self.props.pageBackgroundTransparency
	return withStyle(function(p)
		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = p.Theme.BackgroundDefault.Color,
			BackgroundTransparency = if pageBackgroundTransparency ~= nil
				then pageBackgroundTransparency
				else p.Tokens.Color.None.Transparency,
			BorderSizePixel = 0,
		}, self.allConversationPlaceholdersList())
	end)
end

return ChatLoadingIndicator