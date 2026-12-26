local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Cryo = require(CorePackages.Packages.Cryo)

local Constants = require(script.Parent.Parent.Constants)
local logger = require(script.Parent.Parent.Logger)(script.Name)

local BubbleChatBillboard = require(script.Parent.BubbleChatBillboard)

local GetFFlagBubbleVoiceIndicatorSetting = require(RobloxGui.Modules.Flags.GetFFlagBubbleVoiceIndicatorSetting)

local ChatBillboards = Roact.Component:extend("ChatBillboards")

ChatBillboards.validateProps = t.strictInterface({
	userMessages = t.map(t.string, t.array(t.string)),
	bubbleChatEnabled = t.boolean,
	voiceEnabled = t.boolean,
	participants = t.map(t.string, t.string),
})

function ChatBillboards.getDerivedStateFromProps(props, p)
	return {
		userMessages = Cryo.Dictionary.join(p.userMessages or {}, props.userMessages),
	}
end

function ChatBillboards:init()
	logger:debug("Initializing")
	self:setState({ userMessages = {} })

	function self.onBillboardFadeOut(key)
		self:setState({
			userMessages = Cryo.Dictionary.join(self.state.userMessages, { [key] = Cryo.None }),
		})
	end
end

function ChatBillboards:render()
	if not self.props.voiceEnabled and not self.props.bubbleChatEnabled then
		return
	end

	local dict = {}
	for k, _ in pairs(self.state.userMessages) do
		dict[k] = false
	end
	for k, participant in pairs(self.props.participants) do
		if participant ~= Constants.VOICE_STATE.HIDDEN then
			dict[k] = true
		end
	end

	local children = {}
	for userId, v in pairs(dict) do
		logger:trace("Rendering billboard for ...{}", string.sub(tostring(userId), -4))
		children["BubbleChat_" .. userId] = Roact.createElement(BubbleChatBillboard, {
			userId = userId,
			onFadeOut = self.onBillboardFadeOut,
			voiceEnabled = self.props.voiceEnabled and v,
			bubbleChatEnabled = self.props.bubbleChatEnabled,
		})
	end

	return Roact.createElement("ScreenGui", { ResetOnSpawn = false }, children)
end

local function mapStateToProps(data)
	local voiceEnabled = data.components.voiceEnabled
	if GetFFlagBubbleVoiceIndicatorSetting() then
		voiceEnabled = data.components.voiceEnabled and data.chatSettings.Voice.ShowIndicator
	end

	return {
		userMessages = data.userMessages,
		voiceEnabled = voiceEnabled,
		bubbleChatEnabled = data.components.bubbleChatEnabled,
		participants = data.voiceState,
	}
end

return RoactRodux.connect(mapStateToProps)(ChatBillboards)