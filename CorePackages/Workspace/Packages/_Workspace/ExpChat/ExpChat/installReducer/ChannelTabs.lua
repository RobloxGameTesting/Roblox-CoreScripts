local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)
local shouldRenderTextChannelInDefaultWindow = ExpChatShared.shouldRenderTextChannelInDefaultWindow
local getTextChannelDisplayMode = ExpChatShared.getTextChannelDisplayMode
local SharedFlags = require(parent.SharedFlags)

local result = ExpChatShared.Logger:new("ExpChat/Reducers/" .. script.Name)

local Actions = ExpChat.Actions
local LocalTextChannelParticipantAdded = require(Actions.LocalTextChannelParticipantAdded)
local LocalTextChannelParticipantRemoved = ExpChatShared.Actions.LocalTextChannelParticipantRemoved
local TextChannelRemoved = ExpChatShared.Actions.TextChannelRemoved
local TargetTextChannelPropertyChanged = ExpChatShared.Actions.TargetTextChannelPropertyChanged
local TextChatChannelSelected = ExpChatShared.Actions.TextChatChannelSelected
local IncomingMessageReceived = require(Actions.IncomingMessageReceived)
local UniverseChatSystemMessageAdded = require(Actions.UniverseChatSystemMessageAdded)
local UniverseChatChannelAdded = require(Actions.UniverseChatChannelAdded)
local UniverseChatChannelSelected = ExpChatShared.Actions.UniverseChatChannelSelected
local FriendsChatChannelAdded = require(Actions.FriendsChatChannelAdded)
local FriendsChatChannelRemoved = require(Actions.FriendsChatChannelRemoved)
local FriendsChatChannelSelected = ExpChatShared.Actions.FriendsChatChannelSelected
local FriendsChatTabName = require(parent.FriendsChat.FriendsChatTabName)
local MarkChannelUnreadForSystemMessage = require(Actions.MarkChannelUnreadForSystemMessage)
local MarkChannelUnreadForIncomingMessage = require(Actions.MarkChannelUnreadForIncomingMessage)
local SetChannelUnreadStatus = require(Actions.SetChannelUnreadStatus)

local FFlagExpChatUnreadTabIndicatorV2Window = require(ExpChat.Flags.FFlagExpChatUnreadTabIndicatorV2Window)

local getFFlagExpChatFixChannelTabsMidExperienceToggle = require(ExpChat.Flags.getFFlagExpChatFixChannelTabsMidExperienceToggle)
local FFlagExpChatFriendsTabRequireDefaultChannels = SharedFlags.FFlagExpChatFriendsTabRequireDefaultChannels
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local GetFFlagExpChatSuppressWelcomeMessageTabUnread = ExpChatShared.Flags.GetFFlagExpChatSuppressWelcomeMessageTabUnread

local ChannelTabsConfigurationEnabled = require(Actions.ChannelTabsConfigurationEnabled)
local shouldSuppressUnreadForTabMetadata = require(ExpChat.shouldSuppressUnreadForTabMetadata)
local isGlobalTabFirst = require(ExpChat.isGlobalTabFirst)
local getDefaultTabName = require(ExpChat.getDefaultTabName)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local FFlagExpChatStickyTabs = SharedFlags.FFlagExpChatStickyTabs

local isUserSelectedTabTracked = require(ExpChat.isUserSelectedTabTracked)
local canReplaceUserSelectedTab = require(ExpChat.canReplaceUserSelectedTab)

local v = {
	allChannelTabs = {},
	selectedTabName = nil,
	channelTabsConfigurationEnabled = false,
	hasUserSelectedTab = false,
}

local function insertTabAndReorder(items, value)
	local v = { [value.Name] = value }

	for k, item in items do
		local tabIndex = item.TabIndex < value.TabIndex and item.TabIndex or item.TabIndex + 1
		v = Dictionary.join(v, {
			[k] = Dictionary.set(items[k], "TabIndex", tabIndex),
		})
	end

	return v
end

local function hasFriendsTab(p): boolean -- 2 equivalent calls inferred from this helper
	return p[FriendsChatTabName] ~= nil
end

local function priorityTabCount(allChannelTabs) -- 1 equivalent call inferred from this helper
	return (allChannelTabs.RBXGeneral ~= nil and 1 or 0)
		+ (GetFFlagTextChatEnableUniverseChatTabs() and allChannelTabs.RBXGlobal ~= nil and 1 or 0)
		+ (hasFriendsTab(allChannelTabs) and 1 or 0) -- inferred equivalent call
end

local function nextDeveloperTabIndex(allChannelTabs) -- 2 equivalent calls inferred from this helper
	return priorityTabCount(allChannelTabs) + 1 -- inferred equivalent call
end

local function getPlatformTabIndex(kind: string, allChannelTabs): number -- 7 equivalent calls inferred from this helper
	if FFlagExpChatGlobalTabDefault and isGlobalTabFirst() then
		if kind == "RBXGlobal" then
			return 1
		end
		return if allChannelTabs.RBXGlobal then 2 else 1
	end

	if kind == "RBXGeneral" then
		return 1
	end
	return if allChannelTabs.RBXGeneral then 2 else 1
end

local function getFriendsTabIndex(allChannelTabs) -- 1 equivalent call inferred from this helper
	return (allChannelTabs.RBXGeneral ~= nil and 1 or 0)
		+ 1
		+ (GetFFlagTextChatEnableUniverseChatTabs() and allChannelTabs.RBXGlobal ~= nil and 1 or 0)
end

local function removeTabAndReorder(allChannelTabs, allChannelTab)
	if allChannelTab == nil then
		return allChannelTabs
	end

	local v = {}

	for name, allChannelTab2 in allChannelTabs do
		if name == allChannelTab.Name then
			continue
		end

		local tabIndex = allChannelTab2.TabIndex < allChannelTab.TabIndex and allChannelTab2.TabIndex
			or allChannelTab2.TabIndex - 1
		v = Dictionary.join(v, {
			[name] = Dictionary.set(allChannelTabs[name], "TabIndex", tabIndex),
		})
	end

	return v
end

local function removeChannelTab(data, name: string)
	local allChannelTab = data.allChannelTabs[name]
	if allChannelTab == nil then
		return data
	end

	local result = removeTabAndReorder(data.allChannelTabs, allChannelTab)
	local selectedTabName
	if allChannelTab.Name == data.selectedTabName then
		selectedTabName = if FFlagExpChatGlobalTabDefault
			then getDefaultTabName(result)
			else result.RBXGeneral and "RBXGeneral" or nil
	else
		selectedTabName = data.selectedTabName
	end

	return {
		allChannelTabs = if selectedTabName and result[selectedTabName]
			then Dictionary.join(result, {
				[selectedTabName] = Dictionary.join(result[selectedTabName], { HasUnreadMessages = false }),
			})
			else result,

		selectedTabName = selectedTabName,
		channelTabsConfigurationEnabled = data.channelTabsConfigurationEnabled,
		hasUserSelectedTab = if isUserSelectedTabTracked() then data.hasUserSelectedTab else nil,
	}
end

local function onChannelRemoved(data, textChannel) -- 2 equivalent calls inferred from this helper
	return removeChannelTab(data, textChannel.Name)
end

local function handleIncomingMessageReceived(p, data)
	result:trace("IncomingMessageReceived dispatched")

	local key
	if GetFFlagTextChatEnableUniverseChatTabs() and data.channelNameOverride then
		key = data.channelNameOverride
	elseif data.textChatMessage.TextChannel then
		key = data.textChatMessage.TextChannel.Name
		if data.textChatMessage.TextChannel.Name == "RBXSystem" then
			key = "RBXGeneral"
		end
	end

	local allChannelTab = p.allChannelTabs[key]
	if allChannelTab == nil then
		return p
	end

	if data.isSenderLocalPlayer or allChannelTab.Name == p.selectedTabName then
		return p
	end

	if
		GetFFlagExpChatSuppressWelcomeMessageTabUnread()
		and shouldSuppressUnreadForTabMetadata(data.textChatMessage.Metadata)
	then
		return p
	end

	return Dictionary.join(p, {
		allChannelTabs = Dictionary.join(p.allChannelTabs, {
			[allChannelTab.Name] = Dictionary.join(allChannelTab, { HasUnreadMessages = true }),
		}),
	})
end

local function handleUniverseChatSystemMessageAdded(p, p2)
	if not GetFFlagTextChatEnableUniverseChatTabs() then
		return p
	end

	local channelNameOverride = p2.channelNameOverride
	local allChannelTab = p.allChannelTabs[channelNameOverride]
	if allChannelTab == nil then
		return p
	end

	if allChannelTab.Name == p.selectedTabName then
		return p
	end

	if GetFFlagExpChatSuppressWelcomeMessageTabUnread() and shouldSuppressUnreadForTabMetadata(p2.metadata or "") then
		return p
	end

	return Dictionary.join(p, {
		allChannelTabs = Dictionary.join(p.allChannelTabs, {
			[allChannelTab.Name] = Dictionary.join(allChannelTab, { HasUnreadMessages = true }),
		}),
	})
end

local function pruneNonSpecialTabs(allChannelTabs)
	local friendsChatTabNamesByFriendsChatTabName = ({})

	local hasRbxGeneral = allChannelTabs.RBXGeneral ~= nil
	if hasRbxGeneral then
		if FFlagExpChatGlobalTabDefault then
			friendsChatTabNamesByFriendsChatTabName.RBXGeneral = Dictionary.set(
				allChannelTabs.RBXGeneral,
				"TabIndex",
				getPlatformTabIndex("RBXGeneral", allChannelTabs) -- inferred equivalent call
			)
		else
			friendsChatTabNamesByFriendsChatTabName.RBXGeneral = Dictionary.set(allChannelTabs.RBXGeneral, "TabIndex", 1)
		end
	end

	if allChannelTabs.RBXGlobal ~= nil then
		if FFlagExpChatGlobalTabDefault then
			friendsChatTabNamesByFriendsChatTabName.RBXGlobal = Dictionary.set(
				allChannelTabs.RBXGlobal,
				"TabIndex",
				getPlatformTabIndex("RBXGlobal", allChannelTabs) -- inferred equivalent call
			)
		else
			friendsChatTabNamesByFriendsChatTabName.RBXGlobal = Dictionary.set(
				allChannelTabs.RBXGlobal,
				"TabIndex",
				if hasRbxGeneral then 2 else 1
			)
		end
	end

	if hasFriendsTab(allChannelTabs) then -- inferred equivalent call
		friendsChatTabNamesByFriendsChatTabName[FriendsChatTabName] = allChannelTabs[FriendsChatTabName]
	end

	return friendsChatTabNamesByFriendsChatTabName
end

local function isDefaultTabOnlyMode(mode) -- 2 equivalent calls inferred from this helper
	return (GetFFlagTextChatEnableUniverseChatTabs() or FFlagExpChatFriendsTabRequireDefaultChannels)
		and not mode.channelTabsConfigurationEnabled
end

local function selectTextChannelTabByName(p, selectedTabName: string?, shouldReorderTabs: boolean)
	if selectedTabName and p.allChannelTabs[selectedTabName] then
		local allChannelTab = p.allChannelTabs[selectedTabName]

		local tabIndex = allChannelTab.TabIndex
		if shouldReorderTabs then
			if allChannelTab.Name == "RBXGeneral" then
				if FFlagExpChatGlobalTabDefault then
					tabIndex = getPlatformTabIndex("RBXGeneral", p.allChannelTabs) -- inferred equivalent call
				else
					tabIndex = 1
				end
			elseif GetFFlagTextChatEnableUniverseChatTabs() and allChannelTab.Name == "RBXGlobal" then
				if FFlagExpChatGlobalTabDefault then
					tabIndex = getPlatformTabIndex("RBXGlobal", p.allChannelTabs) -- inferred equivalent call
				else
					tabIndex = if p.allChannelTabs.RBXGeneral then 2 else 1
				end
			else
				tabIndex = nextDeveloperTabIndex(p.allChannelTabs) -- inferred equivalent call
			end
		end

		local joined = Dictionary.join(allChannelTab, {
			HasUnreadMessages = false,
			TabIndex = tabIndex,
		})

		return Dictionary.join(p, {
			allChannelTabs = insertTabAndReorder(
				removeTabAndReorder(p.allChannelTabs, allChannelTab),
				joined
			),
			selectedTabName = allChannelTab.Name,
		})
	elseif isDefaultTabOnlyMode(p) then -- inferred equivalent call
		return p
	end
	return Dictionary.join(p, { selectedTabName = selectedTabName })
end

return Rodux.createReducer(v, {
	[ChannelTabsConfigurationEnabled.name] = function(data, p)
		if not GetFFlagTextChatEnableUniverseChatTabs() then
			return data
		end

		if not getFFlagExpChatFixChannelTabsMidExperienceToggle() or p.enabled then
			return Dictionary.join(data, { channelTabsConfigurationEnabled = p.enabled })
		end

		local allChannelTabs = pruneNonSpecialTabs(data.allChannelTabs)
		local tabName = data.selectedTabName
		if tabName == nil or allChannelTabs[tabName] == nil then
			if FFlagExpChatGlobalTabDefault then
				tabName = getDefaultTabName(allChannelTabs) or allChannelTabs.RBXGlobal and "RBXGlobal" or nil
			elseif allChannelTabs.RBXGeneral then
				tabName = "RBXGeneral"
			elseif allChannelTabs.RBXGlobal then
				tabName = "RBXGlobal"
			else
				tabName = nil
			end
		end

		if tabName and allChannelTabs[tabName] then
			allChannelTabs = Dictionary.join(allChannelTabs, {
				[tabName] = Dictionary.join(allChannelTabs[tabName], { HasUnreadMessages = false }),
			})
		end

		return {
			allChannelTabs = allChannelTabs,
			selectedTabName = tabName,
			channelTabsConfigurationEnabled = false,
			hasUserSelectedTab = if isUserSelectedTabTracked() then data.hasUserSelectedTab else nil,
		}
	end,

	[LocalTextChannelParticipantAdded.name] = function(data, p)
		local name = p.textChannel.Name

		result:trace("LocalTextChannelParticipantAdded dispatched: {}", name)

		if data.allChannelTabs[name] ~= nil or name == "RBXSystem" then
			return data
		end

		if not shouldRenderTextChannelInDefaultWindow(p.textChannel, getTextChannelDisplayMode()) then
			return data
		elseif isDefaultTabOnlyMode(data) and name ~= "RBXGeneral" then -- inferred equivalent call
			return data
		end

		local tabIndex
		if name == "RBXGeneral" then
			tabIndex =
				if FFlagExpChatGlobalTabDefault then getPlatformTabIndex("RBXGeneral", data.allChannelTabs) else 1 -- inferred equivalent call
		elseif GetFFlagTextChatEnableUniverseChatTabs() and name == "RBXGlobal" then
			tabIndex = if FFlagExpChatGlobalTabDefault then getPlatformTabIndex("RBXGlobal", data.allChannelTabs) -- inferred equivalent call
				elseif data.allChannelTabs.RBXGeneral then 2
				else 1
		else
			tabIndex = nextDeveloperTabIndex(data.allChannelTabs) -- inferred equivalent call
		end

		local state = {
			Name = name,
			HasUnreadMessages = false,
			TabIndex = tabIndex,
		}
		state.Type = "TextChat"

		local allChannelTabs = insertTabAndReorder(data.allChannelTabs, state)
		if GetFFlagTextChatEnableUniverseChatTabs() then
			local selectedTabName = data.selectedTabName

			local result2 = canReplaceUserSelectedTab(data.hasUserSelectedTab)
			if
				result2
				and selectedTabName == "RBXGlobal"
				and name == "RBXGeneral"
				and (not FFlagExpChatGlobalTabDefault or not isGlobalTabFirst())
			then
				selectedTabName = "RBXGeneral"
			elseif
				result2
				and selectedTabName == FriendsChatTabName
				and (name == "RBXGeneral" or name == "RBXGlobal")
			then
				selectedTabName = name
			end
			return Dictionary.join(data, {
				allChannelTabs = allChannelTabs,
				selectedTabName = selectedTabName,
			})
		end

		if
			name == "RBXGeneral"
			and data.selectedTabName == FriendsChatTabName
			and canReplaceUserSelectedTab(data.hasUserSelectedTab)
		then
			return Dictionary.join(data, {
				allChannelTabs = allChannelTabs,
				selectedTabName = "RBXGeneral",
			})
		end

		return Dictionary.join(data, { allChannelTabs = allChannelTabs })
	end,

	[LocalTextChannelParticipantRemoved.name] = function(data, p)
		result:trace("LocalTextChannelParticipantRemoved dispatched: {}", p.textChannel.Name)
		return onChannelRemoved(data, p.textChannel) -- inferred equivalent call
	end,

	[TextChannelRemoved.name] = function(data, p)
		result:trace("TextChannelRemoved dispatched: {}", p.textChannel.Name)
		return onChannelRemoved(data, p.textChannel) -- inferred equivalent call
	end,

	[TargetTextChannelPropertyChanged.name] = function(p, data)
		result:trace("TargetTextChannelPropertyChanged dispatched")

		local name = if data.textChannel then data.textChannel.Name else nil
		if FFlagExpChatStickyTabs then
			local v
			if data.isUserInitiated then
				v = Dictionary.join(p, { hasUserSelectedTab = true })
			else
				v = p
			end

			return selectTextChannelTabByName(v, name, data.shouldReorderTabs)
		end
		return selectTextChannelTabByName(p, name, data.shouldReorderTabs)
	end,

	[TextChatChannelSelected.name] = function(p, p2)
		result:trace("TextChatChannelSelected dispatched: {}", p2.channelName)

		if isUserSelectedTabTracked() then
			return selectTextChannelTabByName(
				Dictionary.join(p, { hasUserSelectedTab = true }),
				p2.channelName,
				p2.shouldReorderTabs
			)
		end
		return selectTextChannelTabByName(p, p2.channelName, p2.shouldReorderTabs)
	end,

	[IncomingMessageReceived.name] = handleIncomingMessageReceived,
	[MarkChannelUnreadForIncomingMessage.name] =
		if FFlagExpChatUnreadTabIndicatorV2Window then handleIncomingMessageReceived else nil,

	[UniverseChatSystemMessageAdded.name] = handleUniverseChatSystemMessageAdded,
	[MarkChannelUnreadForSystemMessage.name] =
		if FFlagExpChatUnreadTabIndicatorV2Window then handleUniverseChatSystemMessageAdded else nil,

	[UniverseChatChannelAdded.name] = function(data, p)
		result:trace("UniverseChatChannelAdded dispatched: {}", p.channelName)

		if data.allChannelTabs[p.channelName] ~= nil then
			return data
		end

		local tabIndex = p.tabIndex
		if GetFFlagTextChatEnableUniverseChatTabs() and p.channelName == "RBXGlobal" then
			if FFlagExpChatGlobalTabDefault then
				tabIndex = getPlatformTabIndex("RBXGlobal", data.allChannelTabs) -- inferred equivalent call
			else
				tabIndex = if data.allChannelTabs.RBXGeneral then 2 else 1
			end
		end
		local state = {
			Name = p.channelName,
			HasUnreadMessages = false,
			TabIndex = tabIndex,
		}
		state.Type = "UniverseChat"

		local allChannelTabs = insertTabAndReorder(data.allChannelTabs, state)
		local selectedTabName

		if GetFFlagTextChatEnableUniverseChatTabs() then
			selectedTabName = data.selectedTabName
			if selectedTabName == nil then
				if FFlagExpChatGlobalTabDefault then
					selectedTabName = getDefaultTabName(allChannelTabs) or p.channelName
				else
					selectedTabName = allChannelTabs.RBXGeneral and "RBXGeneral" or p.channelName
				end
			elseif
				FFlagExpChatGlobalTabDefault
				and isGlobalTabFirst()
				and p.channelName == "RBXGlobal"
				and not data.hasUserSelectedTab
				or selectedTabName == FriendsChatTabName and canReplaceUserSelectedTab(data.hasUserSelectedTab)
			then
				selectedTabName = p.channelName
			end
		else
			selectedTabName = data.selectedTabName or p.channelName
		end

		return Dictionary.join(data, {
			allChannelTabs = allChannelTabs,
			selectedTabName = selectedTabName,
		})
	end,

	[FriendsChatChannelAdded.name] = function(p, p2)
		result:trace("FriendsChatChannelAdded dispatched: {}", p2.channelName)

		if p.allChannelTabs[p2.channelName] ~= nil then
			return p
		end

		local v = {
			Name = p2.channelName,
			HasUnreadMessages = false,
			TabIndex = getFriendsTabIndex(p.allChannelTabs), -- inferred equivalent call
			Type = "FriendsChat",
		}

		local allChannelTabs = insertTabAndReorder(p.allChannelTabs, v)
		local selectedTabName = p.selectedTabName
		if selectedTabName == nil then
			if FFlagExpChatGlobalTabDefault then
				selectedTabName = getDefaultTabName(allChannelTabs) or p2.channelName
			else
				selectedTabName = allChannelTabs.RBXGeneral and "RBXGeneral" or p2.channelName
			end
		end
		return Dictionary.join(p, {
			allChannelTabs = allChannelTabs,
			selectedTabName = selectedTabName,
		})
	end,

	[FriendsChatChannelRemoved.name] = function(data, p)
		result:trace("FriendsChatChannelRemoved dispatched: {}", p.channelName)
		return removeChannelTab(data, p.channelName)
	end,

	[FriendsChatChannelSelected.name] = function(p, p2)
		result:trace("FriendsChatChannelSelected dispatched: {}", p2.channelName)

		if FFlagExpChatStickyTabs then
			return Dictionary.join(p, { selectedTabName = p2.channelName, hasUserSelectedTab = true })
		end
		return Dictionary.join(p, { selectedTabName = p2.channelName })
	end,

	[SetChannelUnreadStatus.name] = function(p, p2)
		local allChannelTab = p.allChannelTabs[p2.channelName]
		if allChannelTab == nil then
			return p
		end

		return Dictionary.join(p, {
			allChannelTabs = Dictionary.join(p.allChannelTabs, {
				[p2.channelName] = Dictionary.join(allChannelTab, {
					HasUnreadMessages = p2.hasUnreadMessages,
				}),
			}),
		})
	end,

	[UniverseChatChannelSelected.name] = function(p, p2)
		result:trace("UniverseChatChannelSelected dispatched: {}", p2.channelName)

		local allChannelTab = p.allChannelTabs[p2.channelName]
		if allChannelTab == nil then
			if isUserSelectedTabTracked() then
				return Dictionary.join(p, {
					selectedTabName = p2.channelName,
					hasUserSelectedTab = if p2.isUserInitiated then true else nil,
				})
			end
			return Dictionary.join(p, { selectedTabName = p2.channelName })
		end

		return Dictionary.join(p, {
			allChannelTabs = Dictionary.join(p.allChannelTabs, {
				[p2.channelName] = Dictionary.join(allChannelTab, { HasUnreadMessages = false }),
			}),
			selectedTabName = p2.channelName,
			hasUserSelectedTab = if isUserSelectedTabTracked() and p2.isUserInitiated then true else nil,
		})
	end,
})