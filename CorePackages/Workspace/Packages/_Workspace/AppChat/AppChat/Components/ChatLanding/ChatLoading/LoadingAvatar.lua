local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local withStyle = require(parent.UIBlox).Style.withStyle

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images

local LoadingAvatar = Roact.PureComponent:extend("LoadingAvatar")
local defineFastFlag = game:DefineFastFlag("AppChatLoadingIndicatorTransparency", false)

LoadingAvatar.defaultProps = {
	avatarImage = Images["component_assets/circle_49_mask"],
	cellHeight = 64,
	avatarSize = 36,
	LayoutOrder = 0,
}

function LoadingAvatar:render()
	local difference = self.props.cellHeight / 2 - self.props.avatarSize / 2

	return withStyle(function(p)
		return Roact.createElement("Frame", {
			Size = UDim2.new(0, self.props.cellHeight, 0, self.props.cellHeight),
			BackgroundTransparency = 1,
			LayoutOrder = self.props.LayoutOrder,
			BorderSizePixel = 0,
		}, {
			avatarShimmer = Roact.createElement(Skeleton, {
				Size = UDim2.fromOffset(self.props.avatarSize, self.props.avatarSize),
				Position = UDim2.fromOffset(difference, difference),
				radius = Radius.Circle,
			}),
			avatarMask = if defineFastFlag
				then nil
				else Roact.createElement(ImageSetLabel, {
					Size = UDim2.fromOffset(self.props.avatarSize, self.props.avatarSize),
					Position = UDim2.fromOffset(difference, difference),
					Image = self.props.avatarImage,
					BackgroundTransparency = 1,
					ImageColor3 = p.Theme.BackgroundDefault.Color,
				}),
		})
	end)
end

return LoadingAvatar