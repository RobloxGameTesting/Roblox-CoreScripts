local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ExpChat = script:FindFirstAncestor("ExpChat")
local isTenFootInterface = require(ExpChat.Parent.AppCommonLib).isTenFootInterface
local ExpChatShared = require(ExpChat.Parent.ExpChatShared)

local Analytics = ExpChatShared.Analytics
local Config = require(ExpChat.Config)

local Actions = ExpChat.Actions
local ConfigurationObjectsLoaded = require(Actions.ConfigurationObjectsLoaded)
local ChatInputBarConfigurationEnabled = require(Actions.ChatInputBarConfigurationEnabled)
local ChatWindowConfigurationEnabled = require(Actions.ChatWindowConfigurationEnabled)
local ChannelTabsConfigurationEnabled = require(Actions.ChannelTabsConfigurationEnabled)
local LocalTextChannelParticipantAdded = require(Actions.LocalTextChannelParticipantAdded)
local TargetTextChannelPropertyChanged = ExpChatShared.Actions.TargetTextChannelPropertyChanged
local BubbleChatSettingsChanged = require(Actions.BubbleChatSettingsChanged)
local ChatLayoutVerticalAlignmentChanged = require(Actions.ChatLayoutVerticalAlignmentChanged)
local ChatLayoutHorizontalAlignmentChanged = require(Actions.ChatLayoutHorizontalAlignmentChanged)
local ChatWindowSettingsChanged = require(Actions.ChatWindowSettingsChanged)
local ChatInputBarSettingsChanged = require(Actions.ChatInputBarSettingsChanged)
local ChannelTabsSettingsChanged = require(Actions.ChannelTabsSettingsChanged)
local DevTextBoxEnabledChanged = require(Actions.DevTextBoxEnabledChanged)

local setUpBubbleChatConfigurationChildren = require(script.Parent.setUpBubbleChatConfigurationChildren)
local syncFriendsTabVisibility = require(script.Parent.syncFriendsTabVisibility)

local getEnableChatInputBarConfigurationAutocompleteEnabled = require(ExpChat.Flags.getEnableChatInputBarConfigurationAutocompleteEnabled)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local isGlobalTabFirst = require(ExpChat.isGlobalTabFirst)

local getFFlagExpChatFixChannelTabsMidExperienceToggle = require(ExpChat.Flags.getFFlagExpChatFixChannelTabsMidExperienceToggle)

local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

local parent = ExpChat.Parent
local Flags = require(parent.ExpChatShared).Flags
local GetFFlagTextChatEnableUniverseChatTabs = Flags.GetFFlagTextChatEnableUniverseChatTabs
local SharedFlags = require(parent.SharedFlags)
local isStickyTabRestoreEnabled = require(ExpChat.isStickyTabRestoreEnabled)
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagExpChatTabShortcutNav = SharedFlags.FFlagExpChatTabShortcutNav

local fn

local function isKeyboardKeyCodeSanitized(keyCode): boolean -- 2 equivalent calls inferred from this helper
	local str = UserInputService:GetStringForKeyCode(keyCode)
	if str == nil or str == "" or keyCode == Enum.KeyCode.None then
		warn(
			"ChatInputBarConfiguration.KeyboardKeyCode has an unsupported keycode for rendering UI:"
				.. tostring(keyCode)
		)
		return false
	end

	return true
end

local function shouldReorderTabs(allChannelTabs, targetTextChannel): boolean
	local allChannelTab = if targetTextChannel then allChannelTabs[targetTextChannel.Name] else nil
	if allChannelTab == nil then
		return false
	end

	local count = 0
	for _ in pairs(allChannelTabs) do
		count += 1
	end

	local channelTabsConfiguration = TextChatService:FindFirstChildOfClass("ChannelTabsConfiguration")
	if not channelTabsConfiguration then
		return false
	end

	local x = channelTabsConfiguration.AbsoluteSize.X
	local count2 = not (x < count * Config.ChannelTabsSettings.MinTabWidth) and count
		or math.floor(
			(x - Config.ChannelTabsSettings.DropdownIconContainerWidth) / Config.ChannelTabsSettings.MinTabWidth
		)

	local tabIndex = if FFlagExpChatUseChannelTabsStore then allChannelTab.tabIndex else allChannelTab.TabIndex

	return count2 < tabIndex
end

return function(object, p)
	if p.analytics then
		Analytics.with(p.analytics)
	end

	local function fn2(p: string, key: string, value)
		local v

		if type(value) == "number" or type(value) == "boolean" or typeof(value) == "EnumItem" then
			v = tostring(value)
		elseif typeof(value) == "Color3" then
			v = value:ToHex()
		elseif typeof(value) == "Font" then
			local text = string.gsub(value.Family, "rbxasset://fonts/families/", "")
			v = tostring(text) .. " " .. tostring(value.Weight) .. " " .. tostring(value.Style)
		else
			return
		end

		assert(v, "should exist")
		Analytics.FireClientAnalyticsWithEventName(p, { [key] = v })
	end

	local flag = false

	local function fn3()
		local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
		local props = {}
		if chatInputBarConfiguration then
			local transparencyStore = GetTransparencyStore(false)
			object:dispatch(ChatInputBarConfigurationEnabled(chatInputBarConfiguration.Enabled))
			if chatInputBarConfiguration.Enabled then
				transparencyStore.resetAllTransparency()
			end
			chatInputBarConfiguration:GetPropertyChangedSignal("Enabled"):Connect(function()
				object:dispatch(ChatInputBarConfigurationEnabled(chatInputBarConfiguration.Enabled))
				if chatInputBarConfiguration.Enabled then
					transparencyStore.resetAllTransparency()
				end
			end)

			chatInputBarConfiguration:GetPropertyChangedSignal("TargetTextChannel"):Connect(function()
				local targetTextChannel = chatInputBarConfiguration.TargetTextChannel

				local allChannelTabs
				if FFlagExpChatUseChannelTabsStore then
					allChannelTabs = GetChannelTabsStore(false).getChannelTabsState(false).allChannelTabs
				else
					allChannelTabs = object:getState().ChannelTabs.allChannelTabs
				end
				local result = shouldReorderTabs(allChannelTabs, targetTextChannel)
				if FFlagExpChatTabShortcutNav and result and targetTextChannel ~= nil then
					local selectedTabName
					if FFlagExpChatUseChannelTabsStore then
						selectedTabName = GetChannelTabsStore(false).getChannelTabsState(false).selectedTabName
					else
						selectedTabName = object:getState().ChannelTabs.selectedTabName
					end
					if selectedTabName == targetTextChannel.Name then
						result = false
					end
				end

				local v
				if isStickyTabRestoreEnabled() then
					v = flag
				else
					v = FFlagExpChatGlobalTabDefault and flag and isGlobalTabFirst()
				end
				if v then
					flag = false
					local hasUserSelectedTab, selectedTabName

					if FFlagExpChatUseChannelTabsStore then
						local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(false)
						hasUserSelectedTab = channelTabsState.hasUserSelectedTab
						selectedTabName = channelTabsState.selectedTabName
					else
						local channelTabs = object:getState().ChannelTabs
						hasUserSelectedTab = channelTabs ~= nil and channelTabs.hasUserSelectedTab
						selectedTabName = if channelTabs ~= nil then channelTabs.selectedTabName else nil
					end

					local v2
					if isStickyTabRestoreEnabled() then
						v2 = hasUserSelectedTab
							or FFlagExpChatGlobalTabDefault and isGlobalTabFirst() and selectedTabName == "RBXGlobal"
					else
						v2 = not hasUserSelectedTab and selectedTabName == "RBXGlobal"
					end
					if v2 then
						if isStickyTabRestoreEnabled() then
							local targetTextChannel2
							if selectedTabName then
								targetTextChannel2 = object:getState().TextChannels.allTextChannels[selectedTabName]
							end

							chatInputBarConfiguration.TargetTextChannel = targetTextChannel2
						end
						return
					end
				end

				object:dispatch(TargetTextChannelPropertyChanged(targetTextChannel, result))
				if FFlagExpChatUseChannelTabsStore then
					local channelTabsStore = GetChannelTabsStore(false)
					channelTabsStore.setTargetChannel(targetTextChannel and targetTextChannel.Name, result)
				end
			end)

			if p.defaultTargetTextChannel then
				chatInputBarConfiguration.TargetTextChannel = p.defaultTargetTextChannel
			elseif TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService then
				game:GetService("Chat"):GetPropertyChangedSignal("IsAutoMigrated"):Once(function()
					local rbxGeneral = TextChatService:FindFirstChild("RBXGeneral", true)
					if rbxGeneral and rbxGeneral:IsA("TextChannel") then
						if isStickyTabRestoreEnabled() then
							flag = chatInputBarConfiguration.TargetTextChannel ~= rbxGeneral
						elseif FFlagExpChatGlobalTabDefault then
							flag = true
						end
						chatInputBarConfiguration.TargetTextChannel = rbxGeneral
					end
				end)
			end

			object:dispatch(DevTextBoxEnabledChanged(chatInputBarConfiguration.TextBox ~= nil))
			chatInputBarConfiguration:GetPropertyChangedSignal("TextBox"):Connect(function()
				object:dispatch(DevTextBoxEnabledChanged(chatInputBarConfiguration.TextBox ~= nil))
			end)

			object.changed:connect(function(p, p2)
				if
					p.TextChannels ~= p2.TextChannels
					and p.TextChannels.targetTextChannel ~= p2.TextChannels.targetTextChannel
				then
					chatInputBarConfiguration.TargetTextChannel = p.TextChannels.targetTextChannel
				end
			end)

			local list = {
				"BackgroundTransparency",
				"BackgroundColor3",
				"TextSize",
				"TextColor3",
				"TextStrokeColor3",
				"TextStrokeTransparency",
				"FontFace",
				"PlaceholderColor3",
				"KeyboardKeyCode",
			}

			if
				getEnableChatInputBarConfigurationAutocompleteEnabled()
				and chatInputBarConfiguration.AutocompleteEnabled ~= nil
			then
				table.insert(list, "AutocompleteEnabled")
			end

			for _, item in ipairs(list) do
				if chatInputBarConfiguration[item] then
					local entry = chatInputBarConfiguration[item]

					if item == "KeyboardKeyCode" and not isKeyboardKeyCodeSanitized(entry) then -- inferred equivalent call
						chatInputBarConfiguration.KeyboardKeyCode = Enum.KeyCode.Slash
						props[item] = Enum.KeyCode.Slash
					else
						props[item] = entry
						fn2("ChatInputBarConfigurationLoaded", item, entry)
					end
				end
			end
			if isTenFootInterface() then
				props.TextSize = math.floor(0.5 + props.TextSize * 1.5)
			end

			chatInputBarConfiguration.Changed:Connect(function(key)
				local entry = chatInputBarConfiguration[key]

				if key == "KeyboardKeyCode" and not isKeyboardKeyCodeSanitized(entry) then -- inferred equivalent call
					local keyboardKeyCode = object:getState().ChatLayout.ChatInputBarSettings.KeyboardKeyCode
					chatInputBarConfiguration.KeyboardKeyCode = keyboardKeyCode
					return
				end

				if FFlagExpChatUseChatConfigStore then
					local chatConfigurationStore = GetChatConfigurationStore(false)
					chatConfigurationStore.setChatInputBarProperty(key, entry)
				else
					object:dispatch(ChatInputBarSettingsChanged(key, entry))
				end

				fn2("ChatInputBarConfigurationChanged", key, entry)
			end)

			return props
		end

		return {}
	end

	local function fn4()
		local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		local props = {}

		if chatWindowConfiguration then
			object:dispatch(ChatWindowConfigurationEnabled(chatWindowConfiguration.Enabled))
			chatWindowConfiguration:GetPropertyChangedSignal("Enabled"):Connect(function()
				object:dispatch(ChatWindowConfigurationEnabled(chatWindowConfiguration.Enabled))
			end)

			object:dispatch(ChatLayoutHorizontalAlignmentChanged(chatWindowConfiguration.HorizontalAlignment))
			chatWindowConfiguration:GetPropertyChangedSignal("HorizontalAlignment"):Connect(function()
				object:dispatch(ChatLayoutHorizontalAlignmentChanged(chatWindowConfiguration.HorizontalAlignment))
			end)

			object:dispatch(ChatLayoutVerticalAlignmentChanged(chatWindowConfiguration.VerticalAlignment))
			chatWindowConfiguration:GetPropertyChangedSignal("VerticalAlignment"):Connect(function()
				object:dispatch(ChatLayoutVerticalAlignmentChanged(chatWindowConfiguration.VerticalAlignment))
			end)

			local list = {
				"BackgroundColor3",
				"BackgroundTransparency",
				"FontFace",
				"TextColor3",
				"TextSize",
				"TextStrokeColor3",
				"TextStrokeTransparency",
				"HeightScale",
				"WidthScale",
				"HorizontalAlignment",
				"VerticalAlignment",
			}

			for _, item in ipairs(list) do
				if chatWindowConfiguration[item] then
					local value = chatWindowConfiguration[item]
					props[item] = value

					fn2("ChatWindowConfigurationLoaded", item, value)
				end
			end

			if isTenFootInterface() then
				props.TextSize = math.floor(0.5 + props.TextSize * 1.5)
			end

			chatWindowConfiguration.Changed:Connect(function(key)
				local value = chatWindowConfiguration[key]
				if FFlagExpChatUseChatConfigStore then
					local chatConfigurationStore = GetChatConfigurationStore(false)
					chatConfigurationStore.setChatWindowProperty(key, value)
				else
					object:dispatch(ChatWindowSettingsChanged(key, value))
				end

				fn2("ChatWindowConfigurationChanged", key, value)
			end)

			return props
		end

		return {}
	end

	local function fn5()
		local bubbleChatConfiguration = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
		local props = {}
		if bubbleChatConfiguration then
			local list = {
				"Enabled",
				"AdorneeName",
				"BubbleDuration",
				"BubblesSpacing",
				"VerticalStudsOffset",
				"LocalPlayerStudsOffset",
				"MinimizeDistance",
				"MaxDistance",
				"BackgroundColor3",
				"TextColor3",
				"TextSize",
				"FontFace",
				"MaxBubbles",
				"TailVisible",
				"BackgroundTransparency",
			}

			for _, item in ipairs(list) do
				if bubbleChatConfiguration[item] ~= nil then
					local value = bubbleChatConfiguration[item]
					props[item] = value

					fn2("BubbleChatConfigurationLoaded", item, value)
				end
			end

			if isTenFootInterface() then
				props.TextSize = math.floor(0.5 + props.TextSize * 1.5)
			end

			bubbleChatConfiguration.Changed:Connect(function(key)
				local value = bubbleChatConfiguration[key]
				if FFlagExpChatUseChatConfigStore then
					local chatConfigurationStore = GetChatConfigurationStore(false)
					chatConfigurationStore.setBubbleChatProperty(key, value)
				else
					object:dispatch(BubbleChatSettingsChanged(key, value))
				end

				fn2("BubbleChatConfigurationChanged", key, value)
			end)

			local result = setUpBubbleChatConfigurationChildren(object)
			for k, v in pairs(result) do
				if v then
					props[k] = result[k]
				end
			end

			return props
		end

		return {}
	end

	local function fn6()
		local localPlayer = Players.LocalPlayer
		if not localPlayer then
			return
		end

		for _, textSource in TextChatService:GetDescendants() do
			if not textSource:IsA("TextSource") then
				continue
			end
			if textSource.UserId ~= localPlayer.UserId then
				continue
			end

			local parent = textSource.Parent
			if parent and parent:IsA("TextChannel") then
				if FFlagExpChatUseChannelTabsStore then
					GetChannelTabsStore(false).handleLocalTextChannelParticipantAdded(parent)
				else
					object:dispatch(LocalTextChannelParticipantAdded(parent))
				end
			end
		end
	end

	local function fn7()
		local channelTabsConfiguration = TextChatService:FindFirstChildOfClass("ChannelTabsConfiguration")
		local props = {}
		if fn then
			fn()
		end
		fn = syncFriendsTabVisibility(object)

		if channelTabsConfiguration then
			object:dispatch(ChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled))
			if GetFFlagTextChatEnableUniverseChatTabs() then
				local messagesStore = GetMessagesStore(false)
				if messagesStore then
					messagesStore.setChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled)
				end
			end
			if FFlagExpChatUseChannelTabsStore then
				GetChannelTabsStore(false).setChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled)
			end
			channelTabsConfiguration:GetPropertyChangedSignal("Enabled"):Connect(function()
				object:dispatch(ChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled))
				if GetFFlagTextChatEnableUniverseChatTabs() then
					local messagesStore = GetMessagesStore(false)
					if messagesStore then
						messagesStore.setChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled)
					end
				end
				if FFlagExpChatUseChannelTabsStore then
					GetChannelTabsStore(false).setChannelTabsConfigurationEnabled(channelTabsConfiguration.Enabled)
				end

				if
					getFFlagExpChatFixChannelTabsMidExperienceToggle()
					and GetFFlagTextChatEnableUniverseChatTabs()
					and channelTabsConfiguration.Enabled
				then
					fn6()
				end
			end)

			local list = {
				"BackgroundTransparency",
				"BackgroundColor3",
				"HoverBackgroundColor3",
				"FontFace",
				"TextSize",
				"TextColor3",
				"SelectedTabTextColor3",
				"TextStrokeColor3",
				"TextStrokeTransparency",
			}

			for _, item in ipairs(list) do
				if channelTabsConfiguration[item] then
					local value = channelTabsConfiguration[item]
					props[item] = value

					fn2("ChannelTabsConfigurationLoaded", item, value)
				end
			end

			if isTenFootInterface() then
				props.TextSize = math.floor(0.5 + props.TextSize * 1.5)
			end

			channelTabsConfiguration.Changed:Connect(function(key)
				local value = channelTabsConfiguration[key]
				if FFlagExpChatUseChatConfigStore then
					local chatConfigurationStore = GetChatConfigurationStore(false)
					chatConfigurationStore.setChannelTabsProperty(key, value)
				else
					object:dispatch(ChannelTabsSettingsChanged(key, value))
				end

				fn2("ChannelTabsConfigurationChanged", key, value)
			end)

			return props
		end

		return {}
	end

	local chatWindowSettings = fn4()
	local bubbleChatSettings = fn5()
	local chatInputBarSettings = fn3()
	local channelTabsSettings = fn7()

	if FFlagExpChatUseChatConfigStore then
		local chatConfigurationStore = GetChatConfigurationStore(false)

		chatConfigurationStore.mergeBubbleChatSettings(bubbleChatSettings)
		chatConfigurationStore.mergeChatWindowSettings(chatWindowSettings)
		chatConfigurationStore.mergeChatInputBarSettings(chatInputBarSettings)
		chatConfigurationStore.mergeChannelTabsSettings(channelTabsSettings)
	else
		object:dispatch(ConfigurationObjectsLoaded({
			bubbleChatSettings = bubbleChatSettings,
			chatWindowSettings = chatWindowSettings,
			chatInputBarSettings = chatInputBarSettings,
			channelTabsSettings = channelTabsSettings,
		}))
	end
end