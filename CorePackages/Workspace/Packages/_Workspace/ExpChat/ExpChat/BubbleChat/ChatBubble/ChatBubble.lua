local ExpChat = script:FindFirstAncestor("ExpChat")
local TextChatService = game:GetService("TextChatService")

local Flags = ExpChat.Flags
local getEnablePerBubbleCustomization = require(Flags.getEnablePerBubbleCustomization)

local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local Otter = require(parent.Otter)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)

local Config = require(ExpChat.Config)

local memoize = require(ExpChat.memoize)

local Helpers = ExpChat.BubbleChat.Helpers
local getSpringFromSettings = require(Helpers.getSpringFromSettings)
local getTextBounds = require(Helpers.getTextBounds)
local getDictFromBubbleChatMessageProperties = require(Helpers.getDictFromBubbleChatMessageProperties)
local shouldSendHighFrequencyTelemetry = require(ExpChat.shouldSendHighFrequencyTelemetry)

local ClientSettingsUtility = require(ExpChat.ClientSettings.ClientSettingsUtility)
local getFFlagExpChatUseUpdatedMessageRendered = require(ExpChat.Flags.getFFlagExpChatUseUpdatedMessageRendered)

local fIntExpChatMessageRenderUserThrottlePermyriad = require(ExpChat.Flags.getFIntExpChatMessageRenderUserThrottlePermyriad)()
local getFFlagExpChatExcludeFOMORenders = require(ExpChat.Flags.getFFlagExpChatExcludeFOMORenders)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled

local EngineFeatureExpChatGlobalChatEngineTelemetryEnabled = require(ExpChat.Flags.EngineFeatureExpChatGlobalChatEngineTelemetryEnabled)

local getPresetIconRichText = ExpChatShared.getPresetIconRichText
local getPresetIconSize = ExpChatShared.getPresetIconSize
local isPresetMessage = ExpChatShared.isPresetMessage

local ChatBubble = Roact.Component:extend("ChatBubble")
ChatBubble.defaultProps = {
	isMostRecent = true,
	text = "",
	timestamp = 0,
}

local fn = memoize(function(p, p2)
	if p2 then
		return Dictionary.join(p, getDictFromBubbleChatMessageProperties(p2))
	end
	return p
end)

function ChatBubble:init()
	self.width, self.updateWidth = Roact.createBinding(0)
	self.widthMotor = Otter.createSingleMotor(0)
	self.widthMotor:onStep(function(x)
		self.updateWidth(math.round(x))
	end)

	self.height, self.updateHeight = Roact.createBinding(0)
	self.heightMotor = Otter.createSingleMotor(0)
	self.heightMotor:onStep(function(x)
		self.updateHeight(math.round(x))
	end)

	self.transparency, self.updateTransparency = Roact.createBinding(1)
	self.transparencyMotor = Otter.createSingleMotor(1)
	self.transparencyMotor:onStep(self.updateTransparency)

	self.backgroundTransparency, self.updateBackgroundTransparency = Roact.createBinding(1)
	self.backgroundTransparencyMotor = Otter.createSingleMotor(1)
	self.backgroundTransparencyMotor:onStep(self.updateBackgroundTransparency)

	self.size = Roact.joinBindings({ self.width, self.height }):map(function(list)
		return UDim2.fromOffset(list[1], list[2])
	end)
end

function ChatBubble:render()
	local chatSettings = self.props.chatSettings
	if getEnablePerBubbleCustomization() then
		chatSettings = fn(self.props.chatSettings, self.props.bubbleChatMessageProperties)
	end

	local guiObject, gradient
	local uiCorner
	local props
	local fontFace
	if self.props.isTextChatServiceOn then
		guiObject = chatSettings.ImageLabel
		gradient = chatSettings.UIGradient
		uiCorner = chatSettings.UICorner
		props = chatSettings.UIPadding
		fontFace = chatSettings.FontFace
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

	local x = self.props.renderInsert and self.props.insertSize.X + chatSettings.Padding or 0

	local isTextChatServiceOn = FFlagExpChatPresetChatEnabled
		and isPresetMessage(self.props)
		and self.props.isTextChatServiceOn
	local showCaret = self.props.isMostRecent and chatSettings.TailVisible and self.props.showCaret

	if
		getFFlagExpChatUseUpdatedMessageRendered()
		and self.props.textChatMessageInstance
		and shouldSendHighFrequencyTelemetry(fIntExpChatMessageRenderUserThrottlePermyriad)
		and (not getFFlagExpChatExcludeFOMORenders() or not self.props.isHiddenMessage)
	then
		if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled then
			TextChatService:SendExpChatMessageClientRendered(self.props.textChatMessageInstance, "bubble_chat", -1)
		else
			TextChatService:SendExpChatMessageClientRendered(self.props.textChatMessageInstance, "bubble_chat")
		end
	end

	local text
	if FFlagExpChatPresetChatEnabled then
		if self.props.useTranslation and self.props.translation and self.props.translation ~= "" then
			text = self.props.translation
		else
			text = self.props.text
		end

		if isTextChatServiceOn then
			text ..= ` {getPresetIconRichText(chatSettings.TextSize)}`
		end
	end

	return Roact.createElement("Frame", {
		LayoutOrder = self.props.timestamp,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = self.size,
		Position = UDim2.fromScale(1, 0.5),
		Transparency = 1,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, -1),
		}),

		ChatBubbleFrame = Roact.createElement(
			"ImageLabel",
			Dictionary.join(guiObject, {
				LayoutOrder = 1,
				BackgroundColor3 = chatSettings.BackgroundColor3,
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.fromScale(1, 1),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 0),
				BackgroundTransparency =
					if guiObject and guiObject.Image ~= "" then 1 else self.backgroundTransparency or self.transparency,
				ClipsDescendants = true,
				ImageTransparency = self.backgroundTransparency or self.transparency,
			}),
			{
				UICorner = uiCorner and Roact.createElement("UICorner", {
					CornerRadius = uiCorner.CornerRadius,
				})
					or Roact.createElement("UICorner", { CornerRadius = cornerRadius }),

				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					Padding = UDim.new(0, chatSettings.Padding),
				}),

				Padding = props and Roact.createElement("UIPadding", props)
					or Roact.createElement("UIPadding", uiPadding),

				Insert = self.props.renderInsert and self.props.renderInsert(),

				Text = Roact.createElement("TextLabel", {
					Text = if not FFlagExpChatPresetChatEnabled
						then (if self.props.useTranslation and self.props.translation and self.props.translation ~= "" then self.props.translation else self.props.text)
						else text,

					Size = UDim2.new(1, -x, 1, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = fontFace or nil,
					Font = if not fontFace then chatSettings.Font else nil,
					TextColor3 = chatSettings.TextColor3,
					TextSize = chatSettings.TextSize,
					TextTransparency = self.transparency,
					TextWrapped = true,
					AutoLocalize = false,
					LayoutOrder = 2,
					RichText = self.props.isTextChatServiceOn,
				}),

				Gradient = gradient ~= nil and Roact.createElement("UIGradient", gradient),
			}
		),

		Caret = if showCaret
			then Roact.createElement("ImageLabel", {
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(9, 6),
				Image = "rbxasset://textures/ui/InGameChat/Caret.png",
				ImageColor3 = chatSettings.BackgroundColor3,
				ImageTransparency = self.backgroundTransparency,
			}, {
				Gradient = gradient ~= nil and Roact.createElement("UIGradient", gradient),
			})
			else nil,
	})
end

function ChatBubble:fadeOut()
	local chatSettings = self.props.chatSettings
	if getEnablePerBubbleCustomization() then
		chatSettings = fn(self.props.chatSettings, self.props.bubbleChatMessageProperties)
	end
	if not self.isFadingOut then
		self.isFadingOut = true

		self.transparencyMotor:onComplete(function()
			if self.props.onFadeOut then
				self.props.onFadeOut(self.props.messageId)
			end
		end)

		local spring = getSpringFromSettings(chatSettings, "transparency")
		self.transparencyMotor:setGoal(spring(1))
		self.backgroundTransparencyMotor:setGoal(spring(1))
	end
end

function ChatBubble:didUpdate(data)
	if self.props.fadingOut then
		self:fadeOut()
	end

	local chatSettings = self.props.chatSettings
	if getEnablePerBubbleCustomization() then
		chatSettings = fn(self.props.chatSettings, self.props.bubbleChatMessageProperties)
	end

	if
		data.text ~= self.props.text
		or data.useTranslation ~= self.props.useTranslation
		or data.translation ~= self.props.translation
		or data.chatSettings ~= self.props.chatSettings
		or data.renderInsert ~= self.props.renderInsert
		or data.insertSize ~= self.props.insertSize
	then
		local textBounds
		if self.props.useTranslation and self.props.translation and self.props.translation ~= "" then
			textBounds = getTextBounds(self.props.translation, chatSettings)
		else
			textBounds = getTextBounds(self.props.text, chatSettings)
		end
		local spring = getSpringFromSettings(chatSettings, "size")
		local padding = chatSettings.Padding

		local x = textBounds.X
		local y = textBounds.Y
		if self.props.renderInsert then
			x += self.props.insertSize.X + padding
			y = math.max(y, self.props.insertSize.Y + padding * 2)
		end

		local isTextChatServiceOn = FFlagExpChatPresetChatEnabled
			and isPresetMessage(self.props)
			and self.props.isTextChatServiceOn
		if FFlagExpChatPresetChatEnabled and isTextChatServiceOn then
			local presetIconSize = getPresetIconSize(chatSettings.TextSize)
			x += presetIconSize + padding
			y = math.max(y, presetIconSize)
		end
		self.heightMotor:setGoal(spring(y))
		self.widthMotor:setGoal(spring(x))
	end
end

function ChatBubble:didMount()
	self.isMounted = true

	local chatSettings = self.props.chatSettings
	if getEnablePerBubbleCustomization() then
		chatSettings = fn(self.props.chatSettings, self.props.bubbleChatMessageProperties)
	end
	local textBounds
	if self.props.useTranslation and self.props.translation and self.props.translation ~= "" then
		textBounds = getTextBounds(self.props.translation, chatSettings)
	else
		textBounds = getTextBounds(self.props.text, chatSettings)
	end
	local spring = getSpringFromSettings(chatSettings, "size")
	local spring2 = getSpringFromSettings(chatSettings, "transparency")

	local x = textBounds.X
	local y = textBounds.Y
	if self.props.renderInsert then
		x += self.props.insertSize.X + chatSettings.Padding
		y = math.max(y, self.props.insertSize.Y + chatSettings.Padding * 2)
	end

	local isTextChatServiceOn = FFlagExpChatPresetChatEnabled
		and isPresetMessage(self.props)
		and self.props.isTextChatServiceOn
	if FFlagExpChatPresetChatEnabled and isTextChatServiceOn then
		local presetIconSize = getPresetIconSize(chatSettings.TextSize)
		x += presetIconSize + chatSettings.Padding
		y = math.max(y, presetIconSize)
	end

	if self.props.isMostRecent then
		self.heightMotor:setGoal(spring(y))
		self.widthMotor:setGoal(Otter.instant(x))
	else
		self.heightMotor:setGoal(spring(y))
		self.widthMotor:setGoal(spring(x))
	end

	local transparency = chatSettings.Transparency
	self.transparencyMotor:setGoal(spring2(transparency))

	local backgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(
		chatSettings,
		self.props.clientSettings
	)

	if getEnablePerBubbleCustomization() then
		local bubbleChatMessageProperties = self.props.bubbleChatMessageProperties
		if bubbleChatMessageProperties and bubbleChatMessageProperties.BackgroundTransparency then
			backgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(
				{ BackgroundTransparency = bubbleChatMessageProperties.BackgroundTransparency },
				self.props.clientSettings
			)
		end
	end

	self.backgroundTransparencyMotor:setGoal(spring2(backgroundTransparency))
end

function ChatBubble:willUnmount()
	self.isMounted = false
	self.transparencyMotor:destroy()
	self.backgroundTransparencyMotor:destroy()
	self.heightMotor:destroy()
	self.widthMotor:destroy()
end

return ChatBubble