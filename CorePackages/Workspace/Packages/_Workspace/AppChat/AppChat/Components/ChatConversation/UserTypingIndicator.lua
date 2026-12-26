local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local withStyle = require(parent.UIBlox).Style.withStyle
local Otter = require(parent.Otter)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local MessageCharacterLimit = require(script.Parent.MessageCharacterLimit)

local UserTypingIndicator = Roact.PureComponent:extend("UserTypingIndicator")

local options = {
	dampingRatio = 1.5,
	frequency = 1.6,
}

UserTypingIndicator.defaultProps = {
	AnchorPoint = Vector2.new(0, 0),
	LayoutOrder = 1,
	Position = UDim2.new(0, 0, 0, 0),
	ZIndex = 1,

	usersTyping = {},
	oneUserTyping = "PLACEHOLDER {DISPLAY_NAME} is typing...",
	twoUsersTyping = "PLACEHOLDER {DISPLAY_NAME_1} and {DISPLAY_NAME_2} are typing...",
	severalUsersTyping = "PLACEHOLDER Several users are typing...",
	maxCharacterLength = MessageCharacterLimit,
	height = 40,
}
function UserTypingIndicator:init()
	function self.getDisplayText()
		if self.props.usersTyping then
			if #self.props.usersTyping == 1 then
				return self.props.oneUserTyping
			elseif #self.props.usersTyping == 2 then
				return self.props.twoUsersTyping
			elseif #self.props.usersTyping > 2 then
				return self.props.severalUsersTyping
			end
		end
		return ""
	end

	local binding, v = Roact.createBinding(1)

	self.motor = Otter.createSingleMotor(1)
	self.motor:start()

	self.motor:onStep(v)
	self.animationProgress = binding

	function self.updateAnimationGoal()
		local v = if #self.props.usersTyping > 0 then 0 else 1
		self.motor:setGoal(Otter.spring(v, options))
	end

	self.updateAnimationGoal()
end

function UserTypingIndicator:didUpdate(p, _)
	if #p.usersTyping ~= #self.props.usersTyping then
		self.updateAnimationGoal()
	end
end

function UserTypingIndicator:render()
	return withStyle(function(props)
		local font = props.Font
		local textSize = font.BaseSize * font.Footer.RelativeSize

		return Roact.createElement("Frame", {
			AnchorPoint = self.props.AnchorPoint,
			BackgroundTransparency = 1,
			LayoutOrder = self.props.LayoutOrder,
			Position = self.props.Position,
			Size = UDim2.new(1, 0, 0, self.props.height),
			ZIndex = self.props.ZIndex,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),

			Padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
			}),

			ImageContainer = Roact.createElement(ImageSetLabel, {
				Size = UDim2.new(0.9, 0, 1, 0),
				BackgroundColor3 = props.Theme.NavigationBar.Color,
				BorderColor3 = props.Theme.Divider.Color,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 9, 9),
				Image = Images["component_assets/circle_17"],
				ImageColor3 = props.Theme.BackgroundUIDefault.Color,
				ImageTransparency = self.animationProgress:map(function(value)
					return value
				end),
				Position = self.animationProgress:map(function(yScale)
					return UDim2.new(0, 0, yScale, 0)
				end),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 12),
				}),

				TextLabel = Roact.createElement("TextLabel", {
					Text = self.getDisplayText(),
					TextSize = textSize,
					FontFace = normalizeFontFace(props.Tokens.Typography.CaptionSmall.Font),
					TextColor3 = props.Theme.TextMuted.Color,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					BackgroundTransparency = 1,
					TextTransparency = self.animationProgress:map(function(value)
						return value
					end),
				}),
			}),
		})
	end)
end

function UserTypingIndicator:willUnmount()
	if self.motor then
		self.motor:destroy()
	end
end

return UserTypingIndicator