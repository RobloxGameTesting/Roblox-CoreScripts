local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local ExpChatShared = require(parent.ExpChatShared)

local Analytics = ExpChatShared.Analytics
local Config = require(ExpChat.Config)
local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagExpChatLogGlobalChatTabClicked = require(ExpChat.Flags.FFlagExpChatLogGlobalChatTabClicked)
local FFlagGlobalTextChatAddPlaySessionField = require(ExpChat.Flags.FFlagGlobalTextChatAddPlaySessionField)
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local FFlagExpChatMemoizeChannelBar = require(ExpChat.Flags.FFlagExpChatMemoizeChannelBar)

local selectTabByType = require(ExpChat.TabNavigation.selectTabByType)

local FFlagDebugFriendsChat = require(parent.FriendsChat.FFlagDebugFriendsChat)
local LocalTextChannelParticipantAdded = require(ExpChat.Actions.LocalTextChannelParticipantAdded)
local ChannelTabsConfigurationEnabled = require(ExpChat.Actions.ChannelTabsConfigurationEnabled)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)

local Signals = require(parent.Signals)
local createEffect = Signals.createEffect

local ChannelBar = require(script.Parent.UI.ChannelBar)

local ChannelBarApp = Roact.Component:extend("ChannelBarApp")

if FFlagExpChatUseChatConfigStore or FFlagExpChatMemoizeChannelBar then
	function ChannelBarApp:init()
		if FFlagExpChatUseChatConfigStore then
			self.chatConfigStore = GetChatConfigurationStore(false)
			self.state = {
				channelTabsSettings = self.chatConfigStore.getChannelTabsSettings(false),
			}
		end
		if FFlagExpChatMemoizeChannelBar then
			function self.onTabSelected(p, p2, channelName, p3)
				self:handleTabSelected(p, p2, channelName, p3)
			end
		end
	end
end

function ChannelBarApp:handleTabSelected(p, p2, channelName, kind: string)
	local isUniverseChat = kind == "UniverseChat"
	if isUniverseChat and FFlagExpChatLogGlobalChatTabClicked and channelName ~= self.props.selectedTabName then
		local clone = table.clone(Analytics.DefaultStandardizedFields)
		table.insert(clone, Enum.TelemetryStandardizedField.AddPlaceInstanceId)
		if FFlagGlobalTextChatAddPlaySessionField then
			table.insert(clone, Enum.TelemetryStandardizedField.AddPlaySessionId)
		end
		Analytics:TelemetryLogEvent(
			Analytics.ExpChatGlobalChatTabClickedConfig,
			{ channelName = channelName },
			clone
		)
	end
	self.props.onTabSelected(p, p2, channelName, kind)
end

function ChannelBarApp:didMount()
	if FFlagExpChatUseChatConfigStore then
		self.updateChannelTabsSettingsEffect = createEffect(function(p)
			local channelTabsSettings = self.chatConfigStore.getChannelTabsSettings(p)
			self:setState({ channelTabsSettings = channelTabsSettings })
		end)
	end
	if FFlagDebugFriendsChat then
		self.debugAddTabsConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if
				input.KeyCode == Enum.KeyCode.J
				and input:IsModifierKeyDown(Enum.ModifierKey.Ctrl)
				and self.props.debugAddFakeTabs
			then
				self.props.debugAddFakeTabs(3)
			end
		end)
	end
end

function ChannelBarApp:willUnmount()
	if self.updateChannelTabsSettingsEffect then
		self.updateChannelTabsSettingsEffect()
		self.updateChannelTabsSettingsEffect = nil
	end
	if self.debugAddTabsConnection then
		self.debugAddTabsConnection:Disconnect()
		self.debugAddTabsConnection = nil
	end
end

function ChannelBarApp:render()
	local channelTabsSettings
	if FFlagExpChatUseChatConfigStore then
		channelTabsSettings = self.state.channelTabsSettings
	else
		channelTabsSettings = self.props.channelTabsSettings
	end

	return React.createElement(ChannelBar, {
		channelTabsSettings = channelTabsSettings,
		chatWindowSettings = self.props.chatWindowSettings,
		allChannelTabs = self.props.allChannelTabs,
		allTextChannels = self.props.allTextChannels,
		selectedTabName = self.props.selectedTabName,
		onTabSelected = if FFlagExpChatMemoizeChannelBar
			then self.onTabSelected
			else function(p, p2, channelName, p3)
				self:handleTabSelected(p, p2, channelName, p3)
			end,
		onHovered = self.props.onHovered,
		onUnhovered = self.props.onUnhovered,
		visible = self.props.visible,
		transparencyValue = self.props.transparencyValue,
		topBorderRef = self.props.topBorderRef,
	})
end

ChannelBarApp = RoactRodux.connect(function(data)
	return {
		channelTabsSettings = if FFlagExpChatUseChatConfigStore
			then nil
			else data.ChatLayout.ChannelTabsSettings or {
				BackgroundTransparency = Config.ChannelTabsSettings.BackgroundTransparency,
				BackgroundColor3 = Config.ChannelTabsSettings.BackgroundColor3,
				HoverBackgroundColor3 = Config.ChannelTabsSettings.HoverBackgroundColor3,
				FontFace = Config.ChannelTabsSettings.FontFace,
				TextSize = Config.ChannelTabsSettings.TextSize,
				TextColor3 = Config.ChannelTabsSettings.TextColor3,
				SelectedTabTextColor3 = Config.ChannelTabsSettings.SelectedTabTextColor3,
				TextStrokeColor3 = Config.ChannelTabsSettings.TextStrokeColor3,
				TextStrokeTransparency = Config.ChannelTabsSettings.TextStrokeTransparency,
			},
		allChannelTabs = if FFlagExpChatUseChannelTabsStore then nil else data.ChannelTabs.allChannelTabs or {},
		selectedTabName = if FFlagExpChatUseChannelTabsStore then nil else data.ChannelTabs.selectedTabName or "",
		allTextChannels = data.TextChannels.allTextChannels,
	}
end, function(callback)
	return {
		onTabSelected = function(textChannel, shouldReorderTabs, channelName, tabType)
			selectTabByType(callback, {
				channelName = channelName,
				tabType = tabType,
				shouldReorderTabs = shouldReorderTabs,
				textChannel = textChannel,
			})
		end,

		debugAddFakeTabs = if FFlagDebugFriendsChat
			then function(count: number)
				callback(ChannelTabsConfigurationEnabled(true))
				local channelTabsStore = GetChannelTabsStore(false)
				channelTabsStore.setChannelTabsConfigurationEnabled(true)
				for i = 1, count do
					local name = "D" .. tostring(i)
					local textChannel = Instance.new("TextChannel")
					textChannel.Name = name

					textChannel.Parent = TextChatService:FindFirstChild("TextChannels") or TextChatService
					callback(LocalTextChannelParticipantAdded(textChannel))
					channelTabsStore.addChannelTab({ type = "TextChat", name = name }, nil)
				end
			end
			else nil,
	}
end)(ChannelBarApp)

local function areChannelTabsEqual(allChannelTabs, allChannelTabs2): boolean
	if allChannelTabs == allChannelTabs2 then
		return true
	end
	for k, allChannelTab in allChannelTabs do
		local allChannelTab2 = allChannelTabs2[k]
		if
			allChannelTab2 == nil
			or allChannelTab2.tabIndex ~= allChannelTab.tabIndex
			or allChannelTab2.type ~= allChannelTab.type
			or allChannelTab2.HasUnreadMessages ~= allChannelTab.HasUnreadMessages
		then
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

local function ChannelBarAppWithSignals(p)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(p)

			return {
				allChannelTabs = channelTabsState.allChannelTabs,
				selectedTabName = channelTabsState.selectedTabName or "",
			}
		end, function(a, b)
			return a.selectedTabName == b.selectedTabName and areChannelTabsEqual(a.allChannelTabs, b.allChannelTabs)
		end)
	end, {})
	local signalState = SignalsReact.useSignalState(computed)

	return React.createElement(ChannelBarApp, Cryo.Dictionary.union(p, signalState))
end

if FFlagExpChatUseChannelTabsStore then
	return React.memo(ChannelBarAppWithSignals)
end

return ChannelBarApp