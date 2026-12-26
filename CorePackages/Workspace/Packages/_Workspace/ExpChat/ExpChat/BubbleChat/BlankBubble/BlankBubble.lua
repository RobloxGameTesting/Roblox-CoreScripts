local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Dictionary = require(parent.llama).Dictionary
local Roact = require(parent.Roact)
local Otter = require(parent.Otter)

local Config = require(ExpChat.Config)

local BubbleChat = script:FindFirstAncestor("BubbleChat")
local getSpringFromSettings = require(BubbleChat.Helpers.getSpringFromSettings)
local ClientSettingsUtility = require(ExpChat.ClientSettings.ClientSettingsUtility)

local BlankBubble = Roact.PureComponent:extend("BlankBubble")

function BlankBubble:init(p)
	self.state = {}
	self.width, self.updateWidth = Roact.createBinding(0)
	self.widthMotor = Otter.createSingleMotor(0)
	self.widthMotor:onStep(function(x)
		self.updateWidth(math.round(x))
	end)

	self.frameSize = self.width:map(function(xOffset): UDim2
		if self.props.insertSize then
			return UDim2.fromOffset(xOffset, self.props.insertSize.Y + self.props.chatSettings.Padding * 2)
		end
		return UDim2.fromOffset(xOffset, 0)
	end)

	self.transparency, self.updateTransparency = Roact.createBinding(1)
	self.transparencyMotor = Otter.createSingleMotor(1)
	self.transparencyMotor:onStep(self.updateTransparency)

	self.backgroundTransparency, self.updateBackgroundTransparency = Roact.createBinding(1)
	self.backgroundTransparencyMotor = Otter.createSingleMotor(1)
	self.backgroundTransparencyMotor:onStep(self.updateBackgroundTransparency)

	if p.fadingOut then
		self:fadeOut()
	end
end

function BlankBubble.getDerivedStateFromProps(props, p)
	local fullWidth = 0
	if props.insertSize then
		fullWidth = props.insertSize.X + props.chatSettings.Padding * 2
	end

	if fullWidth ~= p.fullWidth then
		return { fullWidth = fullWidth }
	end

	return nil
end

function BlankBubble:render()
	local chatSettings = self.props.chatSettings
	local imageLabel = chatSettings.ImageLabel
	local uiGradient = chatSettings.UIGradient
	local uiCorner = chatSettings.UICorner
	local cornerRadius = Config.DefaultBubbleChatChildrenCustomizationProperties.UICorner.CornerRadius

	local yOffset = 0
	if self.props.insertSize then
		yOffset = self.props.insertSize.Y + self.props.chatSettings.Padding * 2
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(self.state.fullWidth, yOffset),
		Position = UDim2.new(0.5, 0, 1, -8),
		Transparency = 1,
	}, {
		Scale = Roact.createElement("UIScale", {
			Scale = if self.props.isDistant then 0.75 else 1,
		}),
		Caret = self.props.chatSettings.TailVisible and Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -1),
			Size = UDim2.fromOffset(12, 8),
			Image = "rbxasset://textures/ui/InGameChat/Caret.png",
			ImageColor3 = chatSettings.BackgroundColor3,
			ImageTransparency = self.backgroundTransparency,
		}, {
			Gradient = uiGradient ~= nil and Roact.createElement("UIGradient", uiGradient),
		}),
		RoundedFrame = Roact.createElement(
			"ImageLabel",
			Dictionary.join(imageLabel, {
				Size = self.frameSize,
				BackgroundColor3 = chatSettings.BackgroundColor3,
				BackgroundTransparency = if imageLabel and imageLabel.Image ~= ""
					then 1
					else self.backgroundTransparency or self.transparency,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				ClipsDescendants = true,
				ImageTransparency = self.backgroundTransparency or self.transparency,
				Image = imageLabel and imageLabel.Image or "",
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
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, self.props.chatSettings.Padding),
						PaddingRight = UDim.new(0, self.props.chatSettings.Padding),
						PaddingBottom = UDim.new(0, self.props.chatSettings.Padding),
						PaddingLeft = UDim.new(0, self.props.chatSettings.Padding),
					}),

					Insert = self.props.renderInsert and self.props.renderInsert(),
				}),

				Gradient = uiGradient ~= nil and Roact.createElement("UIGradient", uiGradient),
			}
		),
	})
end

function BlankBubble:fadeIn()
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

function BlankBubble:fadeOut()
	self.transparencyMotor:onComplete(function()
		if self.props.onFadeOut then
			self.props.onFadeOut()
		end
	end)

	local spring = getSpringFromSettings(self.props.chatSettings, "transparency")
	self.transparencyMotor:setGoal(spring(1))
	self.backgroundTransparencyMotor:setGoal(spring(1))
end

function BlankBubble:didUpdate(p, p2)
	if p.fadingOut ~= self.props.fadingOut then
		if self.props.fadingOut then
			self:fadeOut()
		else
			self:fadeIn()
		end
	end
	if self.state.fullWidth ~= p2.fullWidth then
		local spring = getSpringFromSettings(self.props.chatSettings, "size")
		self.widthMotor:setGoal(spring(self.state.fullWidth))
	end
end

function BlankBubble:didMount()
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

function BlankBubble:willUnmount()
	self.transparencyMotor:destroy()

	self.backgroundTransparencyMotor:destroy()

	self.widthMotor:destroy()
end

return BlankBubble