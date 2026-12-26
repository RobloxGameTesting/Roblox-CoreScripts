local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local memoize = require(ExpChat.memoize)
local Signals = require(parent.Signals)
local createEffect = Signals.createEffect

local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local FFlagEnableVerifiedBadgeStore = require(parent.SharedFlags).FFlagEnableVerifiedBadgeStore

local ui = script.Parent.UI
local ChatWindowMessageSource = require(ui.ChatWindow.ChatWindowMessageSource)

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local GetChannelTabsStore = if FFlagExpChatUseChannelTabsStore then require(ExpChat.Stores.GetChannelTabsStore) else nil

local defineFastFlag = game:DefineFastFlag("ExpChatMoveMessagesStoreToInit", false)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatMessagesStoreUseProxy = require(ExpChat.Flags.FFlagExpChatMessagesStoreUseProxy)

local function readByMessageIdAsTable(messagesStore, p)
	local v = if p then messagesStore.getByMessageId(p) else messagesStore.getByMessageId(false)
	if FFlagExpChatMessagesStoreUseProxy then
		local result = {}
		for k, v2 in v do
			result[k] = v2
		end
		return result
	end
	return v
end

local ChatWindowApp = Roact.Component:extend("ChatWindowApp")
ChatWindowApp.defaultProps = {
	LayoutOrder = 1,
	messages = if FFlagExpChatEnableV2ChatWindow then nil else {},
	size = UDim2.fromScale(1, 1),
}

local fn = if GetFFlagTextChatEnableUniverseChatTabs()
	then memoize(function(data, flag, p, kind)
		if not flag then
			return List.map(data.windowMessagesInOrder, function(key)
				return data.byMessageId[key]
			end)
		end
		local key = kind
		if FFlagExpChatGlobalTabDefault then
			if p and data.windowMessagesInOrderByTabId[p.Name] and kind ~= "RBXGlobal" then
				key = p.Name
			end
		elseif p and data.windowMessagesInOrderByTabId[p.Name] then
			key = p.Name
		end
		if key then
			return List.map(data.windowMessagesInOrderByTabId[key] or {}, function(key)
				return data.byMessageId[key]
			end)
		end

		return {}
	end)
	else memoize(function(data, flag, p)
		if not flag then
			return List.map(data.windowMessagesInOrder, function(key)
				return data.byMessageId[key]
			end)
		end
		if p then
			return List.map(
				data.windowMessagesInOrderByTabId[p.Name] or {},
				function(key)
					return data.byMessageId[key]
				end
			)
		end

		return {}
	end)

if not FFlagExpChatEnableV2ChatWindow then
	function ChatWindowApp:init()
		self.MessagesStore = GetMessagesStore(false)
		self.disposeEffects = {}

		if defineFastFlag and self.MessagesStore then
			self.state = {
				messagesState = {
					byMessageId = readByMessageIdAsTable(self.MessagesStore),
					windowMessagesInOrder = self.MessagesStore.getWindowMessagesInOrder(false),
					windowMessagesInOrderByTabId = self.MessagesStore.getWindowMessagesInOrderByTabId(false),
				},
			}
		else
			self.state = { messagesState = nil }
		end
	end

	function ChatWindowApp:didMount()
		if self.MessagesStore then
			if not defineFastFlag then
				local byMessageId = readByMessageIdAsTable(self.MessagesStore)
				local windowMessagesInOrder = self.MessagesStore.getWindowMessagesInOrder(false)
				local windowMessagesInOrder2 = self.MessagesStore.getWindowMessagesInOrderByTabId(false)
				local messagesState = {
					byMessageId = byMessageId,
					windowMessagesInOrder = windowMessagesInOrder,
					windowMessagesInOrderByTabId = windowMessagesInOrder2,
				}

				if messagesState then
					self:setState({ messagesState = messagesState })
				end
			end

			local effect = createEffect(function(p)
				local byMessageId = readByMessageIdAsTable(self.MessagesStore, p)
				local windowMessagesInOrder = self.MessagesStore.getWindowMessagesInOrder(p)
				local windowMessagesInOrder2 = self.MessagesStore.getWindowMessagesInOrderByTabId(p)

				if byMessageId or windowMessagesInOrder or windowMessagesInOrder2 then
					self:setState({
						messagesState = {
							byMessageId = byMessageId,
							windowMessagesInOrder = windowMessagesInOrder,
							windowMessagesInOrderByTabId = windowMessagesInOrder2,
						},
					})
				end
			end)

			table.insert(self.disposeEffects, effect)
		end
	end

	function ChatWindowApp:willUnmount()
		if self.disposeEffects then
			for _, disposeEffect in ipairs(self.disposeEffects) do
				disposeEffect()
			end
			self.disposeEffects = {}
		end
	end
end

function ChatWindowApp:render()
	local v
	if not FFlagExpChatEnableV2ChatWindow then
		local messagesState = self.state.messagesState

		if messagesState then
			if GetFFlagTextChatEnableUniverseChatTabs() then
				v = fn(
					messagesState,
					self.props.isChannelBarVisible,
					self.props.targetTextChannel,
					self.props.selectedChannelName
				)
			else
				v = fn(messagesState, self.props.isChannelBarVisible, self.props.targetTextChannel)
			end
		else
			v = {}
		end
	end

	local props = {
		LayoutOrder = self.props.LayoutOrder,
		messages = if FFlagExpChatEnableV2ChatWindow then nil else v,
		size = self.props.size,
		transparencyValue = self.props.transparencyValue,
		textTransparency = self.props.textTransparency,
		onHovered = self.props.onHovered,
		onUnhovered = self.props.onUnhovered,
		verifiedUserIds = self.props.verifiedUserIds,
		activateWhisperMode = self.props.activateWhisperMode,
		resetTargetChannel = self.props.resetTargetChannel,
		visible = self.props.visible,
		onAbsoluteSizeChanged = self.props.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = self.props.onAbsolutePositionChanged,
		chatWindowSettings = self.props.chatWindowSettings,
		showTranslationButton = self.props.showTranslationButton,
		targetTextChannel = self.props.targetTextChannel,

		selectedChannelName = self.props.selectedChannelName,

		scrollResetKey = self.props.selectedChannelName,
		isChannelBarVisible = self.props.isChannelBarVisible,
		onFocus = self.props.onFocus,
		onUnfocus = self.props.onUnfocus,
	}
	return Roact.createElement(ChatWindowMessageSource, props)
end

local function haveSameTabNames(allChannelTabs, allChannelTabs2): boolean -- 1 equivalent call inferred from this helper
	if allChannelTabs == allChannelTabs2 then
		return true
	end
	for k in allChannelTabs do
		if allChannelTabs2[k] == nil then
			return false
		end
	end
	for k in allChannelTabs2 do
		if allChannelTabs[k] == nil then
			return false
		end
	end
	return true
end

local memo = React.memo(ChatWindowApp)

local function ChatWindowAppWithSignals(props)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(p)
			return {
				allChannelTabs = channelTabsState.allChannelTabs,
				selectedTabName = channelTabsState.selectedTabName,
			}
		end, function(a, b)
			return a.selectedTabName == b.selectedTabName and haveSameTabNames(a.allChannelTabs, b.allChannelTabs) -- inferred equivalent call
		end)
	end, {})
	local signalState = SignalsReact.useSignalState(computed)

	local roduxSelectedChannelName = props.roduxSelectedChannelName

	local selectedChannelName
	if roduxSelectedChannelName and signalState.allChannelTabs[roduxSelectedChannelName] then
		selectedChannelName = roduxSelectedChannelName
	else
		selectedChannelName = signalState.selectedTabName or "RBXGeneral"
	end

	return React.createElement(
		memo,
		Cryo.Dictionary.union(props, { selectedChannelName = selectedChannelName })
	)
end

return RoactRodux.connect(function(data)
	local selectedChannelName
	if not FFlagExpChatUseChannelTabsStore then
		local channelTabs = data.ChannelTabs
		local selectedChannelName2 = data.TextChannels.selectedChannelName
		if selectedChannelName2 and channelTabs and channelTabs.allChannelTabs[selectedChannelName2] then
			selectedChannelName = selectedChannelName2
		else
			selectedChannelName = channelTabs and channelTabs.selectedTabName or "RBXGeneral"
		end
	end

	return {
		chatIntervention = data.ChatIntervention,
		verifiedUserIds = if FFlagEnableVerifiedBadgeStore then nil else data.VerifiedUsers,
		targetTextChannel = data.TextChannels.targetTextChannel,
		selectedChannelName = selectedChannelName,
		roduxSelectedChannelName =
			if FFlagExpChatUseChannelTabsStore then data.TextChannels.selectedChannelName else nil,
	}
end, function(_)
	return {
		onFocus = function()
			return GetTransparencyStore(false).setContextMenuOpen()
		end,

		onUnfocus = function()
			return GetTransparencyStore(false).clearContextMenuOpen()
		end,
	}
end)(if FFlagExpChatUseChannelTabsStore then ChatWindowAppWithSignals else ChatWindowApp)