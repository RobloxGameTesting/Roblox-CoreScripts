local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local tutils = require(parent.tutils)
local ExpChatShared = require(parent.ExpChatShared)
local shouldRenderTextChannelInDefaultWindow = ExpChatShared.shouldRenderTextChannelInDefaultWindow
local getTextChannelDisplayMode = ExpChatShared.getTextChannelDisplayMode
local FriendsChatTabName = require(parent.FriendsChat.FriendsChatTabName)

local shouldSuppressUnreadForTabMetadata = require(ExpChat.shouldSuppressUnreadForTabMetadata)

local SharedFlags = require(parent.SharedFlags)

local getFFlagExpChatFixChannelTabsMidExperienceToggle = require(ExpChat.Flags.getFFlagExpChatFixChannelTabsMidExperienceToggle)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local GetFFlagExpChatSuppressWelcomeMessageTabUnread = ExpChatShared.Flags.GetFFlagExpChatSuppressWelcomeMessageTabUnread
local FFlagExpChatFriendsTabRequireDefaultChannels = SharedFlags.FFlagExpChatFriendsTabRequireDefaultChannels

local isGlobalTabFirst = require(ExpChat.isGlobalTabFirst)
local getDefaultTabName = require(ExpChat.getDefaultTabName)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local FFlagExpChatStickyTabs = SharedFlags.FFlagExpChatStickyTabs

local isUserSelectedTabTracked = require(ExpChat.isUserSelectedTabTracked)
local canReplaceUserSelectedTab = require(ExpChat.canReplaceUserSelectedTab)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local getFixedTabPriority

local function reorderTabs(p)
	local clone = table.clone(p)

	local list = {}
	for _, v in pairs(clone) do
		table.insert(list, v)
	end

	table.sort(list, function(a, b): boolean
		local fixedTabPriority = getFixedTabPriority(a.name)
		local fixedTabPriority2 = getFixedTabPriority(b.name)

		if fixedTabPriority and fixedTabPriority2 then
			return fixedTabPriority < fixedTabPriority2
		elseif fixedTabPriority then
			return true
		elseif fixedTabPriority2 then
			return false
		end

		return a.tabIndex < b.tabIndex
	end)

	for tabIndex, item in ipairs(list) do
		clone[item.name] = {
			type = item.type,
			name = item.name,
			tabIndex = tabIndex,
			HasUnreadMessages = item.HasUnreadMessages,
		}
	end

	return clone
end

local function insertTabAndReorder(p, value) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(p)
	clone[value.name] = value

	return reorderTabs(clone)
end

local function removeTabAndReorder(allChannelTabs, allChannelTab) -- 1 equivalent call inferred from this helper
	local clone = table.clone(allChannelTabs)
	clone[allChannelTab.name] = nil

	return reorderTabs(clone)
end

function getFixedTabPriority(kind: string?): number?
	if FFlagExpChatGlobalTabDefault and isGlobalTabFirst() then
		if kind == "RBXGlobal" then
			return 1
		elseif kind == "RBXGeneral" then
			return 2
		elseif kind == FriendsChatTabName then
			return 3
		end
		return nil
	end

	if kind == "RBXGeneral" then
		return 1
	elseif kind == "RBXGlobal" and GetFFlagTextChatEnableUniverseChatTabs() then
		return 2
	elseif kind == FriendsChatTabName then
		return 3
	end
	return nil
end

local function pruneNonSpecialTabs(allChannelTabs)
	local allChannelTabs2 = {}

	for k, allChannelTab in allChannelTabs do
		if getFixedTabPriority(k) ~= nil then
			allChannelTabs2[k] = allChannelTab
		end
	end

	return reorderTabs(allChannelTabs2)
end

local function isDefaultTabOnlyMode(mode) -- 3 equivalent calls inferred from this helper
	return (GetFFlagTextChatEnableUniverseChatTabs() or FFlagExpChatFriendsTabRequireDefaultChannels)
		and not mode.channelTabsConfigurationEnabled
end

local function markTabUnread(p, selectedTabName: string)
	local allChannelTab = p.allChannelTabs[selectedTabName]
	if allChannelTab == nil or allChannelTab.HasUnreadMessages or selectedTabName == p.selectedTabName then
		return p
	end

	local clone = table.clone(p)
	clone.allChannelTabs = table.clone(p.allChannelTabs)
	local clone2 = table.clone(allChannelTab)
	clone2.HasUnreadMessages = true
	clone.allChannelTabs[selectedTabName] = clone2
	return clone
end

local function isTargetChannelNoOp(data, selectedTabName: string?, flag: boolean, flag2: boolean?)
	if isUserSelectedTabTracked() and flag2 and not data.hasUserSelectedTab then
		return false
	end

	local allChannelTab = if selectedTabName then data.allChannelTabs[selectedTabName] else nil
	if allChannelTab then
		return not flag
			and data.selectedTabName == selectedTabName
			and (allChannelTab.type == "FriendsChat" or not allChannelTab.HasUnreadMessages)
	end

	return selectedTabName == nil
		or isDefaultTabOnlyMode(data) and getFixedTabPriority(selectedTabName) == nil -- inferred equivalent call
		or data.selectedTabName == selectedTabName
end

local function createChannelTabsStore()
	local options = {
		allChannelTabs = {},
		selectedTabName = nil,
		channelTabsConfigurationEnabled = false,
		hasUserSelectedTab = false,
	}

	local signal, fn = createSignal(options)
	local fn2

	local computed = createComputed(function(p)
		return signal(p).selectedTabName
	end)

	local computed2 = createComputed(function(p)
		local result = signal(p)
		local result2 = {}

		for k, allChannelTab in pairs(result.allChannelTabs) do
			if allChannelTab.HasUnreadMessages then
				result2[k] = true
			end
		end

		return result2
	end, tutils.deepEqual)

	local function handleIncomingOrOutgoingMessage(p, flag: boolean, p2: string?)
		if not GetFFlagTextChatEnableUniverseChatTabs() and not p.TextChannel or flag then
			return
		end

		if GetFFlagExpChatSuppressWelcomeMessageTabUnread() and shouldSuppressUnreadForTabMetadata(p.Metadata) then
			return
		end

		local v
		if GetFFlagTextChatEnableUniverseChatTabs() then
			if p2 then
				v = p2
			elseif p.TextChannel then
				v = p.TextChannel.Name
			else
				return
			end
		end

		fn(function(p3)
			if not GetFFlagTextChatEnableUniverseChatTabs() then
				local textChannel = p.TextChannel
				if textChannel == nil then
					return p3
				end
				v = textChannel.Name
			end

			if v == "RBXSystem" then
				v = "RBXGeneral"
			end

			return markTabUnread(p3, v)
		end)
	end

	local function markChannelUnread(selectedTabName: string)
		fn(function(p)
			return markTabUnread(p, selectedTabName)
		end)
	end

	local function setChannelUnreadStatus(key: string, hasUnreadMessages: boolean)
		fn(function(p)
			local allChannelTab = p.allChannelTabs[key]
			if allChannelTab == nil or allChannelTab.HasUnreadMessages == hasUnreadMessages then
				return p
			end

			local clone = table.clone(p)
			clone.allChannelTabs = table.clone(clone.allChannelTabs)
			local clone2 = table.clone(clone.allChannelTabs[key])
			clone2.HasUnreadMessages = hasUnreadMessages
			clone.allChannelTabs[key] = clone2
			return clone
		end)
	end

	local function setSelectedTab(selectedTabName: string)
		fn(function(p)
			local allChannelTab = p.allChannelTabs[selectedTabName]
			if
				p.selectedTabName == selectedTabName
				and (allChannelTab == nil or not allChannelTab.HasUnreadMessages)
			then
				return p
			end

			local clone = table.clone(p)
			clone.selectedTabName = selectedTabName

			if clone.allChannelTabs[selectedTabName] then
				clone.allChannelTabs = table.clone(clone.allChannelTabs)
				local clone2 = table.clone(clone.allChannelTabs[selectedTabName])
				clone2.HasUnreadMessages = false
				clone.allChannelTabs[selectedTabName] = clone2
			end

			return clone
		end)
	end

	local function setTargetChannel(selectedTabName: string?, flag: boolean, flag2: boolean?)
		fn(function(data)
			if isTargetChannelNoOp(data, selectedTabName, flag, flag2) then
				return data
			end

			local clone = table.clone(data)

			if isUserSelectedTabTracked() and flag2 then
				clone.hasUserSelectedTab = true
			end

			if selectedTabName and clone.allChannelTabs[selectedTabName] then
				local allChannelTab = clone.allChannelTabs[selectedTabName]

				local v = {
					type = allChannelTab.type,
					name = allChannelTab.name,
					tabIndex = if flag then 0 else allChannelTab.tabIndex,

					HasUnreadMessages = allChannelTab.type == "FriendsChat" and allChannelTab.HasUnreadMessages,
				}

				clone.allChannelTabs = insertTabAndReorder(clone.allChannelTabs, v) -- inferred equivalent call
				clone.selectedTabName = allChannelTab.name
			elseif
				selectedTabName == nil
				or isDefaultTabOnlyMode(clone) and getFixedTabPriority(selectedTabName) == nil -- inferred equivalent call
			then
				return clone
			else
				clone.selectedTabName = selectedTabName
			end

			return clone
		end)
	end

	local function addChannelTab(p, tabIndex: number?) -- 1 equivalent call inferred from this helper
		local name = p.name

		fn(function(p2)
			if p2.allChannelTabs[name] ~= nil then
				return p2
			end

			if p.type == "TextChat" and name ~= "RBXGeneral" and isDefaultTabOnlyMode(p2) then -- inferred equivalent call
				return p2
			end

			local clone = table.clone(p2)

			local allChannelTabs = clone.allChannelTabs
			if tabIndex ~= nil then
				local dict = {}
				for k, allChannelTab in clone.allChannelTabs do
					if allChannelTab.tabIndex >= tabIndex then
						local clone2 = table.clone(allChannelTab)
						clone2.tabIndex = allChannelTab.tabIndex + 1
						dict[k] = clone2
					else
						dict[k] = allChannelTab
					end
				end
				allChannelTabs = dict
			end

			clone.allChannelTabs = insertTabAndReorder(allChannelTabs, { -- inferred equivalent call
				type = p.type,
				name = name,
				tabIndex = tabIndex or 0,
				HasUnreadMessages = false,
			})

			local fixedTabPriority = getFixedTabPriority(name)
			local fixedTabPriority2 = getFixedTabPriority(clone.selectedTabName)

			if clone.selectedTabName == nil then
				if p.type ~= "TextChat" then
					if FFlagExpChatGlobalTabDefault then
						clone.selectedTabName = getDefaultTabName(clone.allChannelTabs) or name
					else
						clone.selectedTabName = clone.allChannelTabs.RBXGeneral and "RBXGeneral" or name
					end
				end
			elseif
				fixedTabPriority ~= nil
				and fixedTabPriority < (fixedTabPriority2 or math.huge)
				and fixedTabPriority2 ~= nil
				and canReplaceUserSelectedTab(clone.hasUserSelectedTab)
				and (
					not FFlagExpChatGlobalTabDefault
					or not isGlobalTabFirst()
					or name ~= "RBXGlobal"
					or not clone.hasUserSelectedTab
				)
			then
				clone.selectedTabName = name
			end

			return clone
		end)

		if FFlagExpChatStickyTabs and fn2 and signal(false).allChannelTabs[name] then
			fn2(name)
		end
	end

	local function setOnChannelTabAdded(onChannelTabAdded)
		fn2 = onChannelTabAdded
	end

	local function handleLocalTextChannelParticipantAdded(player)
		if player.Name == "RBXSystem" then
			return
		end

		if not shouldRenderTextChannelInDefaultWindow(player, getTextChannelDisplayMode()) then
			return
		end

		addChannelTab({ type = "TextChat", name = player.Name }) -- inferred equivalent call
	end

	local function handleChannelRemoved(key: string)
		fn(function(p)
			local allChannelTab = p.allChannelTabs[key]
			if allChannelTab == nil then
				return p
			end

			local clone = table.clone(p)

			clone.allChannelTabs = removeTabAndReorder(clone.allChannelTabs, allChannelTab) -- inferred equivalent call

			if allChannelTab.name == clone.selectedTabName then
				if FFlagExpChatGlobalTabDefault then
					clone.selectedTabName = getDefaultTabName(clone.allChannelTabs)
				else
					clone.selectedTabName = clone.allChannelTabs.RBXGeneral and "RBXGeneral" or nil
				end
			end

			if clone.selectedTabName and clone.allChannelTabs[clone.selectedTabName] then
				clone.allChannelTabs = table.clone(clone.allChannelTabs)
				local clone2 = table.clone(clone.allChannelTabs[clone.selectedTabName])
				clone2.HasUnreadMessages = false
				clone.allChannelTabs[clone.selectedTabName] = clone2
			end

			return clone
		end)
	end

	local function setChannelTabsConfigurationEnabled(channelTabsConfigurationEnabled: boolean)
		fn(function(data)
			if not GetFFlagTextChatEnableUniverseChatTabs() then
				return data
			end

			if not getFFlagExpChatFixChannelTabsMidExperienceToggle() or channelTabsConfigurationEnabled then
				local clone = table.clone(data)
				clone.channelTabsConfigurationEnabled = channelTabsConfigurationEnabled
				return clone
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
				allChannelTabs[tabName].HasUnreadMessages = false
			end

			return {
				allChannelTabs = allChannelTabs,
				selectedTabName = tabName,
				channelTabsConfigurationEnabled = false,
				hasUserSelectedTab = data.hasUserSelectedTab,
			}
		end)
	end

	return {
		getChannelTabsState = signal,
		getSelectedTabName = computed,
		getUnreadChannels = computed2,
		handleIncomingOrOutgoingMessage = handleIncomingOrOutgoingMessage,
		setSelectedTab = setSelectedTab,
		setTargetChannel = setTargetChannel,
		addChannelTab = addChannelTab,
		handleLocalTextChannelParticipantAdded = handleLocalTextChannelParticipantAdded,
		handleChannelRemoved = handleChannelRemoved,
		markChannelUnread = markChannelUnread,
		setChannelUnreadStatus = setChannelUnreadStatus,
		setChannelTabsConfigurationEnabled = setChannelTabsConfigurationEnabled,
		setOnChannelTabAdded = setOnChannelTabAdded,
	}
end

return createChannelTabsStore