local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local ReactIs = require(parent.ReactIs)
local Otter = require(parent.Otter)
local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)

local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local BubbleChat = script:FindFirstAncestor("BubbleChat")
local getSpringFromSettings = require(BubbleChat.Helpers.getSpringFromSettings)
local sendBubbleChatRenderedTelemetry = require(BubbleChat.Helpers.sendBubbleChatRenderedTelemetry)
local getBorderlessBubbleChatAnimation = require(BubbleChat.Helpers.getBorderlessBubbleChatAnimation)
local getServerTimeNowMillis = require(BubbleChat.Helpers.getServerTimeNowMillis)

local list = { MessageEffect.BorderlessBubbleChat }

local function getScale(isDistant: boolean): number -- 1 equivalent call inferred from this helper
	return if isDistant then 0.75 else 1
end

local function combineTransparencies(a: number, b: number): number -- 3 equivalent calls inferred from this helper
	return 1 - (1 - a) * (1 - b)
end

local BorderlessBubbleChat = Roact.Component:extend("BorderlessBubbleChat")
BorderlessBubbleChat.defaultProps = {
	text = "",
	timestamp = 0,
	isDistant = false,
	distanceTransparency = 0,
}

function BorderlessBubbleChat:init()
	self.animation, self.updateAnimation = Roact.createBinding(self:getAnimation())
	self.animationConnection = nil

	self.transparency, self.updateTransparency = Roact.createBinding(0)
	self.transparencyMotor = Otter.createSingleMotor(0)
	self.transparencyMotor:onStep(self.updateTransparency)

	self.animatedTransparency = Roact.joinBindings({ self.transparency, self.animation }):map(function(list)
		return combineTransparencies(list[1], list[2].transparency) -- inferred equivalent call
	end)
	self.textPosition = self.animation:map(function(value)
		return UDim2.new(0.5, 0, 1, value.yOffset)
	end)
	self.animationScale = self.animation:map(function(value)
		return value.scale
	end)
end

function BorderlessBubbleChat:getAnimation()
	local borderlessBubbleChatAnimation = getBorderlessBubbleChatAnimation(
		(getServerTimeNowMillis() - self.props.receivedAtMillis) / 1000
	)

	if UserGameSettings.ReducedMotion then
		borderlessBubbleChatAnimation.scale = 1
		borderlessBubbleChatAnimation.yOffset = 0
	end
	return borderlessBubbleChatAnimation
end

function BorderlessBubbleChat:stopAnimating()
	if self.animationConnection then
		self.animationConnection:Disconnect()
		self.animationConnection = nil
	end
end

function BorderlessBubbleChat:render()
	if self.props.textChatMessageInstance then
		sendBubbleChatRenderedTelemetry(self.props.textChatMessageInstance, list)
	end

	local distanceTransparency = self.props.distanceTransparency
	local textTransparency = if ReactIs.isBinding(distanceTransparency)
		then Roact.joinBindings({ self.animatedTransparency, distanceTransparency }):map(function(list)
			return combineTransparencies(list[1], list[2]) -- inferred equivalent call
		end)
		else self.animatedTransparency:map(function(value)
			return combineTransparencies(value, distanceTransparency) -- inferred equivalent call
		end)

	return Roact.createElement("Frame", {
		LayoutOrder = self.props.timestamp,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(48, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Scale = Roact.createElement("UIScale", {
			Scale = if ReactIs.isBinding(self.props.isDistant)
				then self.props.isDistant:map(getScale)
				else getScale(self.props.isDistant), -- inferred equivalent call
		}),
		Text = Roact.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = self.textPosition,
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = self.props.text,
			TextSize = 48,
			TextTransparency = textTransparency,
			AutoLocalize = false,
		}, {
			AnimationScale = Roact.createElement("UIScale", { Scale = self.animationScale }),
		}),
	})
end

function BorderlessBubbleChat:reportFadeOut()
	if self.props.onFadeOut then
		self.props.onFadeOut(self.props.messageId)
	end
end

function BorderlessBubbleChat:fadeOut()
	if self.isFadingOut then
		return
	end
	self.isFadingOut = true

	if self:getAnimation().isComplete then
		self:reportFadeOut()
		return
	end

	self.transparencyMotor:onComplete(function()
		self:reportFadeOut()
	end)

	local spring = getSpringFromSettings(self.props.chatSettings, "transparency")
	self.transparencyMotor:setGoal(spring(1))
end

function BorderlessBubbleChat:didMount()
	if not self.animation:getValue().isComplete then
		self.animationConnection = RunService.RenderStepped:Connect(function()
			local animation = self:getAnimation()
			self.updateAnimation(animation)
			if animation.isComplete then
				self:stopAnimating()
			end
		end)
	end

	if self.props.fadingOut then
		self:fadeOut()
	end
end

function BorderlessBubbleChat:didUpdate()
	if self.props.fadingOut then
		self:fadeOut()
	end
end

function BorderlessBubbleChat:willUnmount()
	self:stopAnimating()
	self.transparencyMotor:destroy()
end

return BorderlessBubbleChat