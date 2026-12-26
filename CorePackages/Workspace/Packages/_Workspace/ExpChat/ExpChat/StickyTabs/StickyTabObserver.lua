local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local TextChatService = game:GetService("TextChatService")

local Signals = require(parent.Signals)
local ExpChatShared = require(parent.ExpChatShared)
local FriendsChatTabName = require(parent.FriendsChat.FriendsChatTabName)
local FFlagExpChatUseChannelTabsStore = require(parent.SharedFlags).FFlagExpChatUseChannelTabsStore

local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)
local perUserAppStorage = require(parent.ExpChatShared.perUserAppStorage)
local isStickyTabRestoreEnabled = require(ExpChat.isStickyTabRestoreEnabled)
local StickyTabsStore = require(script.Parent.StickyTabsStore)
local selectTabByType = require(ExpChat.TabNavigation.selectTabByType)
local hasUserSelectedTab = require(ExpChat.mountClientApp.helpers.hasUserSelectedTab)
local StickyTabCounters = require(script.Parent.StickyTabCounters)
local FFlagGlobalTextChatAddPlaySessionField = require(ExpChat.Flags.FFlagGlobalTextChatAddPlaySessionField)

local clone = table.clone(ExpChatShared.Analytics.DefaultStandardizedFields)
table.insert(clone, Enum.TelemetryStandardizedField.AddPlaceInstanceId)
if FFlagGlobalTextChatAddPlaySessionField then
	table.insert(clone, Enum.TelemetryStandardizedField.AddPlaySessionId)
end

local duration = game:DefineFastInt("ExpChatStickyTabTimeLimitSeconds", 10)

local StickyTabObserver = ({})

local v
local fn
local connection
local stickyTab

local name
local thread

local currentSelectedTabName

local lastTime = 0

local function isCustomChannel(tabName: string): boolean -- 1 equivalent call inferred from this helper
	return tabName ~= "RBXGeneral" and tabName ~= "RBXGlobal" and tabName ~= FriendsChatTabName
end

local function save(tabName: string) -- 3 equivalent calls inferred from this helper
	if not isStickyTabRestoreEnabled() then
		return
	end
	local gameId = game.GameId
	perUserAppStorage.updateEntry("ExpChatStickyTab", function(p)
		if p.tabName == tabName and p.experienceId == gameId then
			return nil
		end
		return { tabName = tabName, experienceId = gameId }
	end)
end

local function getTabType(key: string): string -- 1 equivalent call inferred from this helper
	if key == "RBXGlobal" then
		return "UniverseChat"
	elseif key == FriendsChatTabName then
		return "FriendsChat"
	end
	return "TextChat"
end

local function getAllChannelTabs(object) -- 2 equivalent calls inferred from this helper
	if FFlagExpChatUseChannelTabsStore then
		return GetChannelTabsStore(false).getChannelTabsState(false).allChannelTabs
	end
	return object:getState().ChannelTabs.allChannelTabs
end

local function getSelectedTabName(object) -- 4 equivalent calls inferred from this helper
	if FFlagExpChatUseChannelTabsStore then
		return GetChannelTabsStore(false).getSelectedTabName(false)
	end
	return object:getState().ChannelTabs.selectedTabName
end

local function readStickyTab()
	local entry = perUserAppStorage.getEntry("ExpChatStickyTab")
	if type(entry) ~= "table" then
		return nil
	end
	local tabName = entry.tabName
	if type(tabName) ~= "string" then
		return nil
	end
	return {
		tabName = tabName,
		status = isCustomChannel(tabName) and entry.experienceId ~= game.GameId and "other_experience" or "pending", -- inferred equivalent call
	}
end

local function isStickyTabPending(tabName: string?): boolean -- 5 equivalent calls inferred from this helper
	return stickyTab ~= nil and stickyTab.status == "pending" and (tabName == nil or stickyTab.tabName == tabName)
end

local function isStickyTabRestored(): boolean -- 2 equivalent calls inferred from this helper
	return stickyTab ~= nil and (stickyTab.status == "switched" or stickyTab.status == "already_on_tab")
end

local function handleStickyTabEvent(tabName: string, status)
	StickyTabCounters.reportRestored(tabName, status)

	stickyTab = { tabName = tabName, status = status }

	local v2 = v
	if v2 and isStickyTabRestored() then -- inferred equivalent call
		selectTabByType(function(p)
			return v2:dispatch(p)
		end, {
			channelName = tabName,
			tabType = getTabType(tabName), -- inferred equivalent call
			shouldReorderTabs = false,
			textChannel = v2:getState().TextChannels.allTextChannels[tabName],
		})
	end
end

local function reportStabilizedTab(stabilized_tab: string?)
	local thread2 = thread
	if thread2 == nil then
		return
	end
	thread = nil
	if thread2 ~= coroutine.running() then
		task.cancel(thread2)
	end

	local channelTabsConfiguration = TextChatService:FindFirstChildOfClass("ChannelTabsConfiguration")
	local enabled = channelTabsConfiguration ~= nil and channelTabsConfiguration.Enabled
	local v = name and not enabled and "RBXGeneral" or name
	local intended_tab = v or (if stickyTab and stickyTab.status ~= "other_experience" then stickyTab.tabName else nil)
	ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatTabStabilizedConfig, {
		intended_tab = intended_tab,
		stabilized_tab = stabilized_tab,
	}, clone)
end

local function handleStabilizedTabEvent(selectedTabName: string?, kind: string) -- 6 equivalent calls inferred from this helper
	local v2 = v
	if thread == nil or v2 == nil then
		return
	end

	if kind == "timeLimit" then
		reportStabilizedTab(selectedTabName)
		return
	end
	if selectedTabName == nil then
		return
	end

	if kind == "start" and hasUserSelectedTab(v2) then
		reportStabilizedTab(selectedTabName)
		return
	end

	if kind == "selected" and not isStickyTabRestored() and hasUserSelectedTab(v2) then -- inferred equivalent call
		reportStabilizedTab(currentSelectedTabName)
		return
	end

	currentSelectedTabName = selectedTabName
	if name and selectedTabName == name then
		reportStabilizedTab(selectedTabName)
	end
end

local function watchForTabChanges(object)
	if FFlagExpChatUseChannelTabsStore then
		local channelTabsStore = GetChannelTabsStore(false)
		local effect = Signals.createEffect(function(p)
			local selectedTabName = channelTabsStore.getSelectedTabName(p)
			if selectedTabName ~= nil then
				save(selectedTabName) -- inferred equivalent call
				handleStabilizedTabEvent(selectedTabName, "selected") -- inferred equivalent call
			end
		end)

		channelTabsStore.setOnChannelTabAdded(function(tabName)
			StickyTabObserver:goToStickyTab(tabName)
		end)
		fn = function()
			effect()
			channelTabsStore.setOnChannelTabAdded(nil)
		end
	else
		local changedConnection = object.changed:connect(function(a, b)
			local selectedTabName = a.ChannelTabs.selectedTabName
			if selectedTabName ~= nil and selectedTabName ~= b.ChannelTabs.selectedTabName then
				save(selectedTabName) -- inferred equivalent call
				handleStabilizedTabEvent(selectedTabName, "selected") -- inferred equivalent call
			end
		end)
		fn = function()
			changedConnection:disconnect()
		end

		local selectedTabName = object:getState().ChannelTabs.selectedTabName
		if selectedTabName ~= nil then
			save(selectedTabName) -- inferred equivalent call
			handleStabilizedTabEvent(selectedTabName, "selected") -- inferred equivalent call
		end
	end
end

local function watchForDeveloperDefault()
	local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	if chatInputBarConfiguration == nil then
		return
	end
	local function onTargetChanged()
		local targetTextChannel = chatInputBarConfiguration.TargetTextChannel

		if
			stickyTab
			and isStickyTabPending(nil) -- inferred equivalent call
			and targetTextChannel
			and targetTextChannel.Name ~= "RBXGeneral"
			and targetTextChannel.Name ~= stickyTab.tabName
		then
			local status = v ~= nil and hasUserSelectedTab(v) and "other_tab_pinned" or "developer_default"

			handleStickyTabEvent(stickyTab.tabName, status)
		end

		if targetTextChannel and targetTextChannel.Name ~= "RBXGeneral" and (v == nil or not hasUserSelectedTab(v)) then
			name = targetTextChannel.Name
			local object = v

			handleStabilizedTabEvent(if object then getSelectedTabName(object) else nil) -- inferred equivalent call
		end
	end

	onTargetChanged()
	local targetTextChannel = chatInputBarConfiguration:GetPropertyChangedSignal("TargetTextChannel")
	connection = targetTextChannel:Connect(onTargetChanged)
end

function StickyTabObserver:start(object)
	self:stop()
	v = object
	lastTime = os.clock()

	stickyTab = if isStickyTabRestoreEnabled() then readStickyTab() else nil
	if isStickyTabRestoreEnabled() then
		StickyTabCounters.reportStarted(if stickyTab then stickyTab.tabName else nil, isStickyTabPending(nil)) -- inferred equivalent call
	end

	thread = task.delay(duration, function()
		handleStabilizedTabEvent(getSelectedTabName(object), "timeLimit") -- inferred equivalent call
	end)

	handleStabilizedTabEvent(getSelectedTabName(object), "start") -- inferred equivalent call

	watchForDeveloperDefault()
	watchForTabChanges(object)

	if stickyTab and isStickyTabPending(nil) then -- inferred equivalent call
		self:goToStickyTab(stickyTab.tabName)
	end
end

function StickyTabObserver:goToStickyTab(tabName: string)
	local thisValue = v
	if not isStickyTabPending(tabName) or thisValue == nil or not getAllChannelTabs(thisValue)[tabName] then -- inferred equivalent call
		return
	end

	local flag = os.clock() - lastTime > duration

	task.defer(function()
		if v ~= thisValue or not isStickyTabPending(tabName) then -- inferred equivalent call
			return
		end
		if not getAllChannelTabs(thisValue)[tabName] then -- inferred equivalent call
			handleStickyTabEvent(tabName, "tab_removed")
			return
		end
		if flag then
			handleStickyTabEvent(tabName, "too_late")
			return
		end
		local flag2 = getSelectedTabName(thisValue) == tabName -- inferred equivalent call
		if not flag2 and hasUserSelectedTab(thisValue) then
			handleStickyTabEvent(tabName, "other_tab_pinned")
			return
		end
		handleStickyTabEvent(tabName, flag2 and "already_on_tab" or "switched")
	end)
end

function StickyTabObserver:stop()
	stickyTab = nil
	name = nil
	currentSelectedTabName = nil
	if thread then
		task.cancel(thread)
		thread = nil
	end
	v = nil
	if connection then
		connection:Disconnect()
		connection = nil
	end
	local fn2 = fn
	if fn2 then
		fn = nil
		fn2()
	end
end

return StickyTabObserver