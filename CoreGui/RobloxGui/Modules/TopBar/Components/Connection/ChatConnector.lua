local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local FFlagTopBarDeprecateChatRodux = require(parent2.Flags.FFlagTopBarDeprecateChatRodux)

if FFlagTopBarDeprecateChatRodux then
	return nil
end

local UpdateChatVisible = require(parent2.Actions.UpdateChatVisible)
local UpdateChatMessages = require(parent2.Actions.UpdateChatMessages)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ChatSelector = require(RobloxGui.Modules.ChatSelector)

local gameSettings = UserSettings().GameSettings

local ChatConnector = Roact.PureComponent:extend("ChatConnector")

ChatConnector.validateProps = t.strictInterface({
	isSmallTouchScreen = t.boolean,

	updateChatVisible = t.callback,
	updateChatMessages = t.callback,
})

function ChatConnector:didMount()
	local chatVisible = gameSettings.ChatVisible
	if self.props.isSmallTouchScreen then
		chatVisible = false
	end
	ChatSelector:SetVisible(chatVisible)

	self.props.updateChatMessages(ChatSelector:GetMessageCount())
	self.props.updateChatVisible(ChatSelector:GetVisibility())

	self.chatVisibleConnection = ChatSelector.VisibilityStateChanged:connect(function(p)
		self.props.updateChatVisible(p)
	end)

	self.chatMessagesConnection = ChatSelector.MessagesChanged:connect(function(p)
		self.props.updateChatMessages(p)
	end)
end

function ChatConnector:render()
	return nil
end

function ChatConnector:willUnmount()
	self.chatVisibleConnection:disconnect()
	self.chatMessagesConnection:disconnect()
end

local function mapStateToProps(props)
	return { isSmallTouchScreen = props.displayOptions.isSmallTouchDevice }
end

local function mapDispatchToProps(callback)
	return {
		updateChatVisible = function(p)
			return callback(UpdateChatVisible(p))
		end,

		updateChatMessages = function(p)
			return callback(UpdateChatMessages(p))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(ChatConnector)