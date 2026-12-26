local ExpChat = script:FindFirstAncestor("ExpChat")

local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local Otter = require(parent.Otter)
local Dictionary = require(parent.llama).Dictionary

local Config = require(ExpChat.Config)

local Helpers = ExpChat.BubbleChat.Helpers
local getSpringFromSettings = require(Helpers.getSpringFromSettings)
local getAbsolutePaddingbyDimension = require(Helpers.getAbsolutePaddingbyDimension)
local ClientSettingsUtility = require(ExpChat.ClientSettings.ClientSettingsUtility)

local ChatBubbleDistant = Roact.Component:extend("ChatBubbleDistant")
ChatBubbleDistant.defaultProps = {
	width = 32,
	height = 16,
}

local function getFullHeight(data)
	local height = data.height
	if data.renderInsert then
		height = math.max(height, data.insertSize.Y)
	end

	if data.chatSettings.UIPadding then
		local uiPadding = data.chatSettings.UIPadding
		local absolutePaddingbyDimension = getAbsolutePaddingbyDimension(uiPadding.PaddingTop, height)
		local absolutePaddingbyDimension2 = getAbsolutePaddingbyDimension(uiPadding.PaddingBottom, height)

		if data.renderInsert then
			height = math.max(height, data.insertSize.Y)
		end

		height += absolutePaddingbyDimension + absolutePaddingbyDimension2
	else
		if data.renderInsert then
			height = math.max(height, data.insertSize.Y)
		end

		local padding = data.chatSettings.Padding
		height += padding * 2
	end

	return height
end

function ChatBubbleDistant:init()
	self.state = {}

	self.width, self.updateWidth = Roact.createBinding(0)
	self.widthMotor = Otter.createSingleMotor(0)
	self.widthMotor:onStep(function(x)
		self.updateWidth(math.round(x))
	end)

	self.height, self.updateHeight = Roact.createBinding(getFullHeight(self.props))

	self.frameSize = Roact.joinBindings({ self.width, self.height }):map(function(list)
		return UDim2.fromOffset(list[1], list[2])
	end)

	self.transparency, self.updateTransparency = Roact.createBinding(1)
	self.transparencyMotor = Otter.createSingleMotor(1)
	self.transparencyMotor:onStep(self.updateTransparency)

	self.backgroundTransparency, self.updateBackgroundTransparency = Roact.createBinding(1)
	self.backgroundTransparencyMotor = Otter.createSingleMotor(1)
	self.backgroundTransparencyMotor:onStep(self.updateBackgroundTransparency)

	if self.props.fadingOut then
		self:fadeOut()
	end
end

function ChatBubbleDistant.getDerivedStateFromProps(data, p)
	local fullWidth

	if data.chatSettings.UIPadding then
		fullWidth = data.width
		if data.renderInsert then
			fullWidth += data.insertSize.X
		end

		local uiPadding = data.chatSettings.UIPadding
		local absolutePaddingbyDimension = getAbsolutePaddingbyDimension(uiPadding.PaddingLeft, fullWidth)
		local absolutePaddingbyDimension2 = getAbsolutePaddingbyDimension(uiPadding.PaddingRight, fullWidth)

		fullWidth += absolutePaddingbyDimension + absolutePaddingbyDimension2
	elseif data.renderInsert then
		fullWidth = data.width + data.insertSize.X + data.chatSettings.Padding * 2
	else
		fullWidth = data.width + data.chatSettings.Padding * 2
	end

	local fullHeight = getFullHeight(data)

	if fullWidth ~= p.fullWidth or fullHeight ~= p.fullHeight then
		return {
			fullWidth = fullWidth,
			fullHeight = fullHeight,
		}
	end

	return nil
end

function ChatBubbleDistant:render()
	local chatSettings = self.props.chatSettings
	local guiObject, gradient
	local uiCorner
	local props

	if self.props.isTextChatServiceOn then
		guiObject = chatSettings.ImageLabel
		gradient = chatSettings.UIGradient
		uiCorner = chatSettings.UICorner
		props = chatSettings.UIPadding
	else
		guiObject = chatSettings.BackgroundImage

		gradient = chatSettings.BackgroundGradient

		if chatSettings.CornerEnabled then
			uiCorner = { CornerRadius = chatSettings.CornerRadius }
		elseif chatSettings.CornerEnabled == false then
			uiCorner = { CornerRadius = UDim.new(0, 0) }
		end

		props = chatSettings.Padding and {
			PaddingTop = UDim.new(0, chatSettings.Padding),
			PaddingRight = UDim.new(0, chatSettings.Padding),
			PaddingBottom = UDim.new(0, chatSettings.Padding),
			PaddingLeft = UDim.new(0, chatSettings.Padding),
		} or nil
	end

	local cornerRadius = Config.DefaultBubbleChatChildrenCustomizationProperties.UICorner.CornerRadius
	local uiPadding = Config.DefaultBubbleChatChildrenCustomizationProperties.UIPadding

	local x = self.props.renderInsert and self.props.insertSize.X or 0
	local showCaret = self.props.chatSettings.TailVisible and self.props.showCaret

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(self.state.fullWidth, self.state.fullHeight),
		Position = UDim2.new(0.5, 0, 1, -8),
		Transparency = 1,
	}, {
		Scale = Roact.createElement("UIScale", { Scale = 0.75 }),
		Carat = self.props.chatSettings.TailVisible and showCaret and Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -1),
			Size = UDim2.fromOffset(12, 8),
			Image = "rbxasset://textures/ui/InGameChat/Caret.png",
			ImageColor3 = chatSettings.BackgroundColor3,
			ImageTransparency = self.backgroundTransparency,
		}, {
			Gradient = gradient ~= nil and Roact.createElement("UIGradient", gradient),
		}),
		RoundedFrame = Roact.createElement(
			"ImageLabel",
			Dictionary.join(guiObject, {
				Size = self.frameSize,
				BackgroundColor3 = chatSettings.BackgroundColor3,
				BackgroundTransparency =
					if guiObject and guiObject.Image ~= "" then 1 else self.backgroundTransparency or self.transparency,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				ClipsDescendants = true,
				ImageTransparency = self.backgroundTransparency or self.transparency,
				Image = guiObject and guiObject.Image or "",
			}),
			{
				UICorner = uiCorner and Roact.createElement("UICorner", {
					CornerRadius = uiCorner.CornerRadius,
				})
					or Roact.createElement("UICorner", { CornerRadius = cornerRadius }),

				Contents = Roact.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				}, {
					Padding = props and Roact.createElement("UIPadding", props)
						or Roact.createElement("UIPadding", uiPadding),

					UIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					Insert = self.props.renderInsert and self.props.renderInsert(),

					Ellipsis = Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Text = "…",
						TextColor3 = chatSettings.TextColor3,
						TextTransparency = self.transparency,
						Font = Enum.Font.BuilderSansExtraBold,
						TextScaled = false,
						TextSize = chatSettings.TextSize,
						Size = UDim2.new(1, -x, 1, 0),
						LayoutOrder = 2,
					}),
				}),

				Gradient = gradient ~= nil and Roact.createElement("UIGradient", gradient),
			}
		),
	})
end

function ChatBubbleDistant:fadeIn()
	local spring = getSpringFromSettings(self.props.chatSettings, "transparency")

	self.transparencyMotor:setGoal(spring(self.props.chatSettings.Transparency))

	local backgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(
		self.props.chatSettings,
		self.props.clientSettings
	)

	self.backgroundTransparencyMotor:setGoal(spring(backgroundTransparency))

	local spring2 = getSpringFromSettings(self.props.chatSettings, "size")
	self.widthMotor:setGoal(spring2(self.state.fullWidth))
end

function ChatBubbleDistant:fadeOut()
	self.transparencyMotor:onComplete(function()
		if self.props.onFadeOut then
			self.props.onFadeOut()
		end
	end)

	local spring = getSpringFromSettings(self.props.chatSettings, "transparency")
	self.transparencyMotor:setGoal(spring(1))
	self.backgroundTransparencyMotor:setGoal(spring(1))
end

function ChatBubbleDistant:didUpdate(p, p2)
	if p.fadingOut ~= self.props.fadingOut then
		if self.props.fadingOut then
			self:fadeOut()
		else
			self:fadeIn()
		end
	else
		if self.state.fullHeight ~= p2.fullHeight then
			self.updateHeight(self.state.fullHeight)
		end
		if self.state.fullWidth ~= p2.fullWidth then
			local spring = getSpringFromSettings(self.props.chatSettings, "size")
			self.widthMotor:setGoal(spring(self.state.fullWidth))
		end
	end
end

function ChatBubbleDistant:didMount()
	if not self.props.fadingOut then
		local spring = getSpringFromSettings(self.props.chatSettings, "size")
		local spring2 = getSpringFromSettings(self.props.chatSettings, "transparency")

		self.transparencyMotor:setGoal(spring2(self.props.chatSettings.Transparency))

		local backgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(
			self.props.chatSettings,
			self.props.clientSettings
		)

		self.backgroundTransparencyMotor:setGoal(spring2(backgroundTransparency))

		self.widthMotor:setGoal(spring(self.state.fullWidth))
	end
end

function ChatBubbleDistant:willUnmount()
	self.transparencyMotor:destroy()
	self.backgroundTransparencyMotor:destroy()
	self.widthMotor:destroy()
end

return ChatBubbleDistant