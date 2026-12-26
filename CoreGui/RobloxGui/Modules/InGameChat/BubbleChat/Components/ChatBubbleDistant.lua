local CorePackages = game:GetService("CorePackages")

local Otter = require(CorePackages.Packages.Otter)
local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local Cryo = require(CorePackages.Packages.Cryo)

local Package = script.Parent.Parent
local Types = require(Package.Types)
local getSizeSpringFromSettings = require(Package.Helpers.getSizeSpringFromSettings)
local getTransparencySpringFromSettings = require(Package.Helpers.getTransparencySpringFromSettings)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts

local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")

local ChatBubbleDistant = Roact.PureComponent:extend("ChatBubbleDistant")

ChatBubbleDistant.validateProps = t.strictInterface({
	width = t.optional(t.number),
	height = t.optional(t.number),
	fadingOut = t.optional(t.boolean),
	onFadeOut = t.optional(t.callback),
	chatSettings = Types.IChatSettings,
	renderInsert = t.optional(t.callback),
	insertSize = t.optional(t.Vector2),
})

ChatBubbleDistant.defaultProps = {
	width = 32,
	height = 16,
}

local function getFullHeight(data) -- 2 equivalent calls inferred from this helper
	local height = data.height
	if data.renderInsert then
		height = math.max(height, data.insertSize.Y)
	end
	return height + data.chatSettings.Padding * 2
end

function ChatBubbleDistant:init(data)
	self.width, self.updateWidth = Roact.createBinding(0)
	self.widthMotor = Otter.createSingleMotor(0)
	self.widthMotor:onStep(function(x)
		self.updateWidth(math.round(x))
	end)

	self.height, self.updateHeight = Roact.createBinding(getFullHeight(data)) -- inferred equivalent call

	self.frameSize = Roact.joinBindings({ self.width, self.height }):map(function(list)
		return UDim2.fromOffset(list[1], list[2])
	end)

	self.transparency, self.updateTransparency = Roact.createBinding(1)
	self.transparencyMotor = Otter.createSingleMotor(1)
	self.transparencyMotor:onStep(self.updateTransparency)

	if data.fadingOut then
		self:fadeOut()
	end
end

function ChatBubbleDistant.getDerivedStateFromProps(data, p)
	local chatSettings = data.chatSettings

	local fullWidth
	if data.renderInsert then
		fullWidth = data.width + data.insertSize.X + chatSettings.Padding * 2
	else
		fullWidth = data.width + chatSettings.Padding * 2
	end
	local fullHeight = getFullHeight(data) -- inferred equivalent call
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
	local backgroundImage = chatSettings.BackgroundImage
	local backgroundGradient = chatSettings.BackgroundGradient

	local x = self.props.renderInsert and self.props.insertSize.X or 0

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(self.state.fullWidth, self.state.fullHeight),
		Position = UDim2.new(0.5, 0, 1, -8),
		Transparency = 1,
	}, {
		Scale = Roact.createElement("UIScale", { Scale = 0.75 }),
		Carat = chatSettings.TailVisible and Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -1),
			Size = UDim2.fromOffset(12, 8),
			Image = "rbxasset://textures/ui/InGameChat/Caret.png",
			ImageColor3 = chatSettings.BackgroundColor3,
			ImageTransparency = self.transparency,
		}),
		RoundedFrame = Roact.createElement(
			"ImageLabel",
			Cryo.Dictionary.join(backgroundImage, {
				Size = self.frameSize,
				BackgroundColor3 = chatSettings.BackgroundColor3,
				BackgroundTransparency = backgroundImage.Image == "" and self.transparency or 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				ClipsDescendants = true,
				ImageTransparency = self.transparency,
			}),
			{
				UICorner = chatSettings.CornerEnabled
					and Roact.createElement("UICorner", { CornerRadius = chatSettings.CornerRadius }),

				Contents = Roact.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, chatSettings.Padding),
						PaddingRight = UDim.new(0, chatSettings.Padding),
						PaddingBottom = UDim.new(0, chatSettings.Padding),
						PaddingLeft = UDim.new(0, chatSettings.Padding),
					}),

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
						Font = AppFonts.default:getBlack(),
						TextScaled = true,
						Size = UDim2.new(1, -x, 1, 0),
						LayoutOrder = 2,
					}),
				}),

				Gradient = backgroundGradient.Enabled and Roact.createElement("UIGradient", backgroundGradient),
			}
		),
	})
end

function ChatBubbleDistant:fadeOut()
	if not self.isFadingOut then
		self.isFadingOut = true

		self.transparencyMotor:onComplete(function()
			if self.props.onFadeOut then
				self.props.onFadeOut()
			end
		end)

		local transparencySpring = getTransparencySpringFromSettings(self.props.chatSettings)
		self.transparencyMotor:setGoal(transparencySpring(1))
	end
end

function ChatBubbleDistant:didUpdate(_, p)
	if self.props.fadingOut then
		self:fadeOut()
	else
		if self.state.fullHeight ~= p.fullHeight then
			self.updateHeight(self.state.fullHeight)
		end
		if self.state.fullWidth ~= p.fullWidth then
			local chatSettings = self.props.chatSettings
			local sizeSpring = getSizeSpringFromSettings(chatSettings)
			self.widthMotor:setGoal(sizeSpring(self.state.fullWidth))
		end
	end
end

function ChatBubbleDistant:didMount()
	if not self.props.fadingOut then
		local chatSettings = self.props.chatSettings
		local sizeSpring = getSizeSpringFromSettings(chatSettings)
		local transparencySpring = getTransparencySpringFromSettings(chatSettings)

		self.transparencyMotor:setGoal(transparencySpring(self.props.chatSettings.Transparency))
		self.widthMotor:setGoal(sizeSpring(self.state.fullWidth))
	end
end

function ChatBubbleDistant:willUnmount()
	self.transparencyMotor:destroy()
	self.widthMotor:destroy()
end

return ChatBubbleDistant