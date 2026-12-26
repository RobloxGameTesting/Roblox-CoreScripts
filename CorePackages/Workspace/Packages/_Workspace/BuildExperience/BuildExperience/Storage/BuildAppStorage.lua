local BuildExperience = script:FindFirstAncestor("BuildExperience")

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local createAdCampaignCardStorage = require(script.Parent.createAdCampaignCardStorage)

local function sanitizeCount(value): number -- 1 equivalent call inferred from this helper
	return if type(value) == "number" and value >= 0 then math.floor(value) else 0
end

local function sanitizeDisplayCount(value) -- 5 equivalent calls inferred from this helper
	return sanitizeCount(value) -- inferred equivalent call
end

local function getUtcDate(text: string) -- 2 equivalent calls inferred from this helper
	return string.match(text, "^(%d%d%d%d%-%d%d%-%d%d)")
end

local function isSameUtcDate(shownAt: string?, isoDate: string): boolean -- 2 equivalent calls inferred from this helper
	return shownAt ~= nil and getUtcDate(shownAt) == getUtcDate(isoDate) -- inferred equivalent call
end
local function makeEmptyAdUpsellScheduler()
	return {
		version = if FFlagBuildAdUpsellPinned then 4 else 3,
		nextOrder = 1,
		universes = {},
		anchors = {},
		pendingMilestones = {},
		recentEventIds = {},
	}
end

local function pruneUniverseCap(scheduler)
	local count = 0
	local minIndex
	local lastTouchedOrder = math.huge
	for i, universe in scheduler.universes do
		count += 1

		if
			not (
				lastTouchedOrder > universe.lastTouchedOrder
				or universe.lastTouchedOrder == lastTouchedOrder and (minIndex == nil or i < minIndex)
			)
		then
			continue
		end

		minIndex = i
		lastTouchedOrder = universe.lastTouchedOrder
	end

	if count > 50 and minIndex ~= nil then
		scheduler.universes[minIndex] = nil
		local universeId = tonumber(minIndex)
		if universeId ~= nil then
			for i = #scheduler.anchors, 1, -1 do
				if scheduler.anchors[i].universeId == universeId then
					table.remove(scheduler.anchors, i)
				end
			end
			for i = #scheduler.pendingMilestones, 1, -1 do
				if scheduler.pendingMilestones[i].universeId == universeId then
					table.remove(scheduler.pendingMilestones, i)
				end
			end
		end
	end
end

local function sanitizeAdUpsellScheduler(scheduler)
	if type(scheduler) ~= "table" then
		return makeEmptyAdUpsellScheduler()
	end

	if scheduler.version ~= 4 and scheduler.version ~= 3 then
		return makeEmptyAdUpsellScheduler()
	end

	local emptyAdUpsellScheduler = makeEmptyAdUpsellScheduler()
	local maxValue = 0
	local count = 0
	if type(scheduler.universes) == "table" then
		for k, universe in scheduler.universes do
			if type(k) == "string" and type(universe) == "table" then
				local lastTouchedOrder = sanitizeDisplayCount(universe.lastTouchedOrder) -- inferred equivalent call
				maxValue = math.max(maxValue, lastTouchedOrder)
				emptyAdUpsellScheduler.universes[k] = {
					hasShownUpsell = universe.hasShownUpsell == true,
					dismissedPermanently = universe.dismissedPermanently == true,
					lastTouchedOrder = lastTouchedOrder,
				}
				count += 1
			end
		end
	end

	if type(scheduler.anchors) == "table" then
		for _, anchor in scheduler.anchors do
			if
				type(anchor) == "table"
				and type(anchor.id) == "string"
				and type(anchor.universeId) == "number"
				and type(anchor.sessionId) == "string"
				and type(anchor.order) == "number"
			then
				local order = math.max(1, math.floor(anchor.order))
				maxValue = math.max(maxValue, order)
				table.insert(emptyAdUpsellScheduler.anchors, {
					id = anchor.id,
					universeId = anchor.universeId,
					sessionId = anchor.sessionId,
					afterMessageKey = if type(anchor.afterMessageKey) == "string" then anchor.afterMessageKey else nil,

					order = order,
					impressed = anchor.impressed == true,
				})
			end
		end
	end
	if type(scheduler.pendingMilestones) == "table" then
		for _, pendingMilestone in scheduler.pendingMilestones do
			if
				type(pendingMilestone) == "table"
				and type(pendingMilestone.id) == "string"
				and type(pendingMilestone.universeId) == "number"
				and (pendingMilestone.sessionId == nil or type(pendingMilestone.sessionId) == "string")
				and type(pendingMilestone.order) == "number"
			then
				local order = math.max(1, math.floor(pendingMilestone.order))
				maxValue = math.max(maxValue, order)
				table.insert(emptyAdUpsellScheduler.pendingMilestones, {
					id = pendingMilestone.id,
					universeId = pendingMilestone.universeId,
					sessionId = pendingMilestone.sessionId,
					order = order,
				})
			end
		end
	end
	if type(scheduler.recentEventIds) == "table" then
		for _, recentEventId in scheduler.recentEventIds do
			if type(recentEventId) == "string" then
				table.insert(emptyAdUpsellScheduler.recentEventIds, recentEventId)
			end
		end
	end
	for _ = 51, count do
		pruneUniverseCap(emptyAdUpsellScheduler)
	end

	table.sort(emptyAdUpsellScheduler.anchors, function(a, b)
		return a.order < b.order
	end)
	local dict = {}
	for i = #emptyAdUpsellScheduler.anchors, 1, -1 do
		local anchor = emptyAdUpsellScheduler.anchors[i]
		local text = `{anchor.universeId}:{anchor.sessionId}`
		local v = dict[text] or 0
		if v >= 10 then
			table.remove(emptyAdUpsellScheduler.anchors, i)
		else
			dict[text] = v + 1
		end
	end
	table.sort(emptyAdUpsellScheduler.pendingMilestones, function(a, b)
		return a.order < b.order
	end)
	while #emptyAdUpsellScheduler.anchors > 50 do
		table.remove(emptyAdUpsellScheduler.anchors, 1)
	end
	while #emptyAdUpsellScheduler.pendingMilestones > 50 do
		table.remove(emptyAdUpsellScheduler.pendingMilestones, 1)
	end
	while #emptyAdUpsellScheduler.recentEventIds > 50 do
		table.remove(emptyAdUpsellScheduler.recentEventIds, 1)
	end
	emptyAdUpsellScheduler.nextOrder = math.max(sanitizeDisplayCount(scheduler.nextOrder), maxValue + 1, 1) -- inferred equivalent call
	return emptyAdUpsellScheduler
end

local function createBuildAppStorage(AppStorageService, HttpService)
	local currentShownAt
	local flag = false
	local v = 0
	local v2
	local debounce = false
	local flag2 = false
	local count = 0
	local thread
	local v3 = false
	local adCampaignCardStorage

	local function tryReadData()
		local success, item = pcall(AppStorageService.GetItem, AppStorageService, "BuildAppStorageKey")
		if not success then
			return false, {}
		end
		if type(item) ~= "string" or item == "" then
			return true, {}
		end

		local success2, result = pcall(HttpService.JSONDecode, HttpService, item)
		if not success2 or type(result) ~= "table" then
			return true, {}
		end

		return true, result
	end

	local function tryReadDataStrict()
		local success, item = pcall(AppStorageService.GetItem, AppStorageService, "BuildAppStorageKey")
		if not success then
			return false, {}
		end
		if type(item) ~= "string" or item == "" then
			return true, {}
		end

		local success2, result = pcall(HttpService.JSONDecode, HttpService, item)
		if not success2 or type(result) ~= "table" then
			return false, {}
		end
		return true, result
	end

	local function readData() -- 9 equivalent calls inferred from this helper
		local _, data = tryReadData()
		return data
	end

	local function tryReadDataWithRetry(callback) -- 4 equivalent calls inferred from this helper
		local success, result = callback()
		if success then
			return true, result
		end
		return callback()
	end

	local function writeData(p) -- 5 equivalent calls inferred from this helper
		local success, result = pcall(HttpService.JSONEncode, HttpService, p)
		if not success or type(result) ~= "string" then
			return false
		end

		local success2 = pcall(function()
			AppStorageService:SetItem("BuildAppStorageKey", result)
			AppStorageService:Flush()
		end)
		return success2
	end

	local function updateData(callback) -- 6 equivalent calls inferred from this helper
		local dataWithRetry, v = tryReadDataWithRetry(tryReadData) -- inferred equivalent call
		if dataWithRetry then
			callback(v)
			return writeData(v) -- inferred equivalent call
		end

		return false
	end

	local function getAdCampaignCardStorage()
		if adCampaignCardStorage == nil then
			adCampaignCardStorage = createAdCampaignCardStorage({
				readData = function()
					return tryReadDataWithRetry(tryReadDataStrict)
				end,
				writeData = writeData,
			})
		end
		return adCampaignCardStorage
	end
	local function getChatDraft(key: string)
		local chatDrafts = readData().chatDrafts -- inferred equivalent call
		if type(chatDrafts) ~= "table" then
			return nil
		end
		local chatDraft = chatDrafts[key]
		return if type(chatDraft) == "string" and chatDraft ~= "" then chatDraft else nil
	end

	local function setChatDraft(key: string, chatDraft: string)
		return updateData(function(p) -- inferred equivalent call
			local clone = if type(p.chatDrafts) == "table" then table.clone(p.chatDrafts) else {}
			clone[key] = if chatDraft ~= "" then chatDraft else nil
			p.chatDrafts = clone
		end)
	end

	local function getHadNoBuildAccess(key: string): boolean
		local hadNoBuildAccessByUserId = readData().hadNoBuildAccessByUserId -- inferred equivalent call
		return type(hadNoBuildAccessByUserId) == "table" and hadNoBuildAccessByUserId[key] == true
	end

	local function setHadNoBuildAccess(key: string, hadNoBuildAccess: boolean)
		return updateData(function(p) -- inferred equivalent call
			local clone
			if type(p.hadNoBuildAccessByUserId) == "table" then
				clone = table.clone(p.hadNoBuildAccessByUserId)
			else
				clone = {}
			end
			clone[key] = if hadNoBuildAccess then true else nil
			p.hadNoBuildAccessByUserId = if next(clone) ~= nil then clone else nil
		end)
	end

	local function getDictationU13PolicyShown(key: string): boolean
		local dictationU13PolicyShownByUserId = readData().dictationU13PolicyShownByUserId -- inferred equivalent call
		return type(dictationU13PolicyShownByUserId) == "table" and dictationU13PolicyShownByUserId[key] == true
	end

	local function setDictationU13PolicyShown(dictationU13PolicyShown: string)
		return updateData(function(p) -- inferred equivalent call
			local clone
			if type(p.dictationU13PolicyShownByUserId) == "table" then
				clone = table.clone(p.dictationU13PolicyShownByUserId)
			else
				clone = {}
			end
			clone[dictationU13PolicyShown] = true
			p.dictationU13PolicyShownByUserId = clone
		end)
	end

	local function getUnpublishedPlaytestModeTooltipDisplayCount(): number
		local result = sanitizeDisplayCount(readData().unpublishedPlaytestModeTooltipDisplayCount) -- inferred equivalent call
		return math.max(result, v)
	end

	local function incrementUnpublishedPlaytestModeTooltipDisplayCount()
		if FFlagBuildAdUpsell then
			local v4 = v + 1
			v = v4
			return updateData(function(p) -- inferred equivalent call
				local result = sanitizeDisplayCount(p.unpublishedPlaytestModeTooltipDisplayCount) -- inferred equivalent call
				local unpublishedPlaytestModeTooltipDisplayCount = math.max(result + 1, v4)
				v = unpublishedPlaytestModeTooltipDisplayCount
				p.unpublishedPlaytestModeTooltipDisplayCount = unpublishedPlaytestModeTooltipDisplayCount
			end)
		end
		local data = readData() -- inferred equivalent call
		local result = sanitizeDisplayCount(data.unpublishedPlaytestModeTooltipDisplayCount) -- inferred equivalent call
		local unpublishedPlaytestModeTooltipDisplayCount = math.max(result, v) + 1
		v = unpublishedPlaytestModeTooltipDisplayCount
		data.unpublishedPlaytestModeTooltipDisplayCount = unpublishedPlaytestModeTooltipDisplayCount
		return writeData(data) -- inferred equivalent call
	end

	local function wasPushNotificationsUpsellShownToday(p)
		local isoDate = (p or DateTime.now()):ToIsoDate()
		if isSameUtcDate(currentShownAt, isoDate) then -- inferred equivalent call
			return true
		end

		local pushNotificationsUpsell = readData().pushNotificationsUpsell -- inferred equivalent call
		return type(pushNotificationsUpsell) == "table" and isSameUtcDate(pushNotificationsUpsell.lastShownAt, isoDate) -- inferred equivalent call
	end

	local function markPushNotificationsUpsellShown(p)
		local lastShownAt = (p or DateTime.now()):ToIsoDate()
		currentShownAt = lastShownAt

		if FFlagBuildAdUpsell then
			return updateData(function(p) -- inferred equivalent call
				local pushNotificationsUpsell = p.pushNotificationsUpsell

				local clone
				if type(pushNotificationsUpsell) == "table" then
					clone = table.clone(pushNotificationsUpsell)
				else
					clone = {}
				end

				clone.lastShownAt = lastShownAt
				p.pushNotificationsUpsell = clone
			end)
		end
		local data = readData() -- inferred equivalent call
		local pushNotificationsUpsell = data.pushNotificationsUpsell

		local clone
		if type(pushNotificationsUpsell) == "table" then
			clone = table.clone(pushNotificationsUpsell)
		else
			clone = {}
		end

		clone.lastShownAt = lastShownAt
		data.pushNotificationsUpsell = clone
		return writeData(data) -- inferred equivalent call
	end

	local function loadAdUpsell()
		if v2 ~= nil then
			return true, v2
		end
		if debounce then
			return false, nil
		end

		local dataWithRetry, v = tryReadDataWithRetry(tryReadDataStrict) -- inferred equivalent call
		if not dataWithRetry then
			debounce = true
			return false, nil
		end
		local adUpsell = v.adUpsell

		local clone = if type(adUpsell) == "table" then table.clone(adUpsell) else {}

		clone.dismissedPermanently = clone.dismissedPermanently == true
		if clone.dismissedPermanently then
			clone.scheduler = makeEmptyAdUpsellScheduler()
		else
			clone.scheduler = sanitizeAdUpsellScheduler(clone.scheduler)
		end
		v2 = clone
		return true, clone
	end

	local function retryAdUpsellRead()
		debounce = false
		local adUpsell = loadAdUpsell()
		return adUpsell
	end

	local function persistCachedAdUpsell(flag: boolean?)
		if v2 == nil then
			return false
		end

		local dataWithRetry, v = tryReadDataWithRetry(if flag then tryReadData else tryReadDataStrict) -- inferred equivalent call
		if not dataWithRetry then
			return false
		end
		local adUpsell = v.adUpsell
		local clone = if type(adUpsell) == "table" then table.clone(adUpsell) else {}
		local v4 = v2
		clone.dismissedPermanently = v4.dismissedPermanently
		clone.scheduler = v4.scheduler
		v.adUpsell = clone
		return writeData(v) -- inferred equivalent call
	end

	local function scheduleAdUpsellWriteRetry(flag: boolean?)
		if thread ~= nil or count >= 3 then
			return
		end
		local function retryWrite()
			thread = nil
			if not flag2 or count >= 3 then
				return
			end
			count += 1
			if persistCachedAdUpsell(v3) then
				flag2 = false
				count = 0
				v3 = false
			else
				scheduleAdUpsellWriteRetry(true)
			end
		end
		thread = if flag then task.delay(1, retryWrite) else task.defer(retryWrite)
	end

	local function persistAdUpsellMutation(flag: boolean?, flag3: boolean?) -- 1 equivalent call inferred from this helper
		count = 0
		local result

		if flag3 then
			flag2 = true
			v3 = v3 or flag == true
			scheduleAdUpsellWriteRetry()
			result = true
		else
			count += 1
			result = persistCachedAdUpsell(flag)
			flag2 = not result
			if flag2 then
				v3 = v3 or flag == true
				scheduleAdUpsellWriteRetry()
			else
				count = 0
				v3 = false
				if thread ~= nil then
					task.cancel(thread)
					thread = nil
				end
			end
		end
		return result
	end

	local function getAdUpsellScheduler() -- 5 equivalent calls inferred from this helper
		local adUpsell, v = loadAdUpsell()
		if not adUpsell or v == nil then
			return false, nil, nil
		end
		return true, v, v.scheduler
	end

	local function getOrCreateUniverseState(scheduler, universeId: number) -- 2 equivalent calls inferred from this helper
		local text = tostring(universeId)
		local universe = scheduler.universes[text]
		if universe == nil then
			universe = {
				hasShownUpsell = false,
				dismissedPermanently = false,
				lastTouchedOrder = 0,
			}
			scheduler.universes[text] = universe
		end
		return universe
	end

	local function hasRecentEvent(scheduler, eventId: string): boolean -- 1 equivalent call inferred from this helper
		return table.find(scheduler.recentEventIds, eventId) ~= nil
	end

	local function rememberEvent(scheduler, eventId: string)
		table.insert(scheduler.recentEventIds, eventId)
		while #scheduler.recentEventIds > 50 do
			table.remove(scheduler.recentEventIds, 1)
		end
	end

	local function pruneAnchorCaps(p, universeId: number, sessionId: string)
		local count = 0
		for _, anchor in p.anchors do
			if anchor.universeId == universeId and anchor.sessionId == sessionId then
				count += 1
			end
		end
		while count > 10 do
			for index, anchor in p.anchors do
				if anchor.universeId == universeId and anchor.sessionId == sessionId then
					table.remove(p.anchors, index)
					count -= 1
					break
				end
			end
		end
		while #p.anchors > 50 do
			table.remove(p.anchors, 1)
		end
	end

	local function addMilestone(
		scheduler,
		id: string,
		universeId: number,
		sessionId: string?,
		afterMessageKey: string?,
		order: number
	)
		if sessionId ~= nil and (FFlagBuildAdUpsellPinned or afterMessageKey ~= nil) then
			table.insert(scheduler.anchors, {
				id = id,
				universeId = universeId,
				sessionId = sessionId,
				afterMessageKey = if FFlagBuildAdUpsellPinned then nil else afterMessageKey,
				order = order,
				impressed = false,
			})
			pruneAnchorCaps(scheduler, universeId, sessionId)
		else
			table.insert(scheduler.pendingMilestones, {
				id = id,
				universeId = universeId,
				sessionId = sessionId,
				order = order,
			})
			while #scheduler.pendingMilestones > 50 do
				table.remove(scheduler.pendingMilestones, 1)
			end
		end
	end

	local function recordAdUpsellEvent(data)
		local adUpsellScheduler, v, scheduler = getAdUpsellScheduler() -- inferred equivalent call
		if not adUpsellScheduler or v == nil or scheduler == nil then
			return false, false
		end
		local universe = scheduler.universes[tostring(data.universeId)]

		if v.dismissedPermanently == true or universe ~= nil and universe.dismissedPermanently then
			return true, false
		end

		if not data.isEligiblePublish then
			return true, false
		end

		if universe ~= nil and universe.hasShownUpsell or hasRecentEvent(scheduler, data.eventId) then -- inferred equivalent call
			local v4 = not flag2 or persistAdUpsellMutation()
			return v4, false
		end

		rememberEvent(scheduler, data.eventId)
		local universeState = getOrCreateUniverseState(scheduler, data.universeId) -- inferred equivalent call
		local nextOrder = scheduler.nextOrder
		scheduler.nextOrder += 1
		universeState.lastTouchedOrder = nextOrder
		universeState.hasShownUpsell = true
		pruneUniverseCap(scheduler)
		addMilestone(scheduler, data.eventId, data.universeId, data.sessionId, data.afterMessageKey, nextOrder)
		return persistAdUpsellMutation(), true
	end

	local function recordAdUpsellCompletedTurn(data)
		return recordAdUpsellEvent(data)
	end

	local function recordAdUpsellPublish(data)
		return recordAdUpsellEvent(data)
	end

	local function attachPendingAdUpsellMilestones(universeId: number, sessionId: string, p: string?)
		local adUpsellScheduler, v, scheduler = getAdUpsellScheduler() -- inferred equivalent call
		if not adUpsellScheduler or v == nil or scheduler == nil then
			return false
		end
		if v.dismissedPermanently == true then
			return true
		end

		local pendingMilestones = {}
		local flag = false
		for _, pendingMilestone in scheduler.pendingMilestones do
			if
				pendingMilestone.universeId == universeId
				and (pendingMilestone.sessionId == nil or pendingMilestone.sessionId == sessionId)
				and (FFlagBuildAdUpsellPinned or p ~= nil)
			then
				table.insert(scheduler.anchors, {
					id = pendingMilestone.id,
					universeId = universeId,
					sessionId = sessionId,
					afterMessageKey = if FFlagBuildAdUpsellPinned then nil else p,
					order = pendingMilestone.order,
					impressed = false,
				})
				flag = true
			else
				table.insert(pendingMilestones, pendingMilestone)
			end
		end
		if not flag then
			return true
		end
		scheduler.pendingMilestones = pendingMilestones
		table.sort(scheduler.anchors, function(a, b)
			return a.order < b.order
		end)
		pruneAnchorCaps(scheduler, universeId, sessionId)
		return persistAdUpsellMutation()
	end

	local function pruneAdUpsellAnchors(universeId: number, sessionId: string, dict)
		if FFlagBuildAdUpsellPinned then
			return true, false
		end
		local adUpsellScheduler, _, scheduler = getAdUpsellScheduler() -- inferred equivalent call
		if not adUpsellScheduler or scheduler == nil then
			return false, false
		end
		local anchors = {}
		local flag = false
		for _, anchor in scheduler.anchors do
			if
				anchor.universeId == universeId
				and anchor.sessionId == sessionId
				and (anchor.afterMessageKey == nil or not dict[anchor.afterMessageKey])
			then
				flag = true
			else
				table.insert(anchors, anchor)
			end
		end
		if not flag then
			return true, false
		end
		scheduler.anchors = anchors
		return persistAdUpsellMutation(), true
	end

	local function getAdUpsellState(universeId: number, sessionId: string?)
		local adUpsellScheduler, v, scheduler = getAdUpsellScheduler() -- inferred equivalent call
		if not adUpsellScheduler or v == nil or scheduler == nil then
			return {
				isAvailable = false,
				dismissedPermanently = true,
				hasShownUpsell = false,
				anchors = {},
				pendingMilestoneCount = 0,
			}
		end
		local universe = scheduler.universes[tostring(universeId)]
		local anchors = {}
		if sessionId ~= nil then
			for _, anchor in scheduler.anchors do
				if anchor.universeId == universeId and anchor.sessionId == sessionId then
					table.insert(anchors, table.clone(anchor))
				end
			end
		end
		local pendingMilestoneCount = 0
		for _, pendingMilestone in scheduler.pendingMilestones do
			if
				pendingMilestone.universeId == universeId
				and (sessionId == nil or pendingMilestone.sessionId == nil or pendingMilestone.sessionId == sessionId)
			then
				pendingMilestoneCount += 1
			end
		end
		return {
			isAvailable = true,
			dismissedPermanently = v.dismissedPermanently == true or universe ~= nil and universe.dismissedPermanently,
			hasShownUpsell = universe ~= nil and universe.hasShownUpsell,
			anchors = anchors,
			pendingMilestoneCount = pendingMilestoneCount,
		}
	end

	local function markAdUpsellAnchorImpressed(universeId: number, sessionId: string, id: string): boolean
		local adUpsellScheduler, v, scheduler = getAdUpsellScheduler() -- inferred equivalent call
		if not adUpsellScheduler or v == nil or scheduler == nil or v.dismissedPermanently == true then
			return false
		end
		for _, anchor in scheduler.anchors do
			if anchor.universeId == universeId and anchor.sessionId == sessionId and anchor.id == id then
				if anchor.impressed then
					return false
				end
				anchor.impressed = true
				count = 0

				flag2 = true
				v3 = v3 or false
				scheduleAdUpsellWriteRetry()

				return true
			end
		end
		return false
	end

	local function markAdUpsellDismissedPermanently(universeId: number): boolean
		local adUpsell, v = loadAdUpsell()
		if adUpsell and v ~= nil and v.dismissedPermanently == true then
			return true
		end
		local flag = false
		if not adUpsell or v == nil then
			local _, v4 = tryReadDataWithRetry(tryReadData) -- inferred equivalent call
			local clone = if type(v4.adUpsell) == "table" then table.clone(v4.adUpsell) else {}
			clone.dismissedPermanently = clone.dismissedPermanently == true
			clone.scheduler = sanitizeAdUpsellScheduler(clone.scheduler)
			v2 = clone
			debounce = false
			flag = true
		end
		local scheduler = v2.scheduler
		local universeState = getOrCreateUniverseState(scheduler, universeId) -- inferred equivalent call
		universeState.hasShownUpsell = false
		universeState.dismissedPermanently = true

		local anchors = {}
		for _, anchor in scheduler.anchors do
			if anchor.universeId ~= universeId then
				table.insert(anchors, anchor)
			end
		end
		scheduler.anchors = anchors
		local pendingMilestones = {}
		for _, pendingMilestone in scheduler.pendingMilestones do
			if pendingMilestone.universeId ~= universeId then
				table.insert(pendingMilestones, pendingMilestone)
			end
		end
		scheduler.pendingMilestones = pendingMilestones
		persistAdUpsellMutation(flag) -- inferred equivalent call
		return not flag2
	end

	local function isPushNotificationsUpsellDismissedPermanently(): boolean
		if flag then
			return true
		end

		local pushNotificationsUpsell = readData().pushNotificationsUpsell -- inferred equivalent call
		return type(pushNotificationsUpsell) == "table" and pushNotificationsUpsell.dismissedPermanently == true
	end

	local function markPushNotificationsUpsellDismissedPermanently()
		flag = true

		if FFlagBuildAdUpsell then
			return updateData(function(p) -- inferred equivalent call
				local pushNotificationsUpsell = p.pushNotificationsUpsell

				local clone
				if type(pushNotificationsUpsell) == "table" then
					clone = table.clone(pushNotificationsUpsell)
				else
					clone = {}
				end

				clone.dismissedPermanently = true
				p.pushNotificationsUpsell = clone
			end)
		end
		local data = readData() -- inferred equivalent call
		local pushNotificationsUpsell = data.pushNotificationsUpsell

		local clone
		if type(pushNotificationsUpsell) == "table" then
			clone = table.clone(pushNotificationsUpsell)
		else
			clone = {}
		end

		clone.dismissedPermanently = true
		data.pushNotificationsUpsell = clone
		return writeData(data) -- inferred equivalent call
	end

	local function clearSessionCacheForTests()
		if FFlagBuildAgentAdCampaignCard and adCampaignCardStorage ~= nil then
			adCampaignCardStorage.reset()
		end

		currentShownAt = nil
		flag = false
		v = 0
		v2 = nil
		debounce = false
		flag2 = false
		count = 0
		if thread ~= nil then
			task.cancel(thread)
		end
		thread = nil
		v3 = false
	end

	return {
		getAdCampaignCardStorage = if FFlagBuildAgentAdCampaignCard then getAdCampaignCardStorage else nil,
		STORAGE_KEY = "BuildAppStorageKey",
		AD_UPSELL_SCHEDULER_VERSION = 4,
		getChatDraft = getChatDraft,
		setChatDraft = setChatDraft,
		getHadNoBuildAccess = getHadNoBuildAccess,
		setHadNoBuildAccess = setHadNoBuildAccess,
		getDictationU13PolicyShown = getDictationU13PolicyShown,
		setDictationU13PolicyShown = setDictationU13PolicyShown,
		getUnpublishedPlaytestModeTooltipDisplayCount = getUnpublishedPlaytestModeTooltipDisplayCount,
		incrementUnpublishedPlaytestModeTooltipDisplayCount = incrementUnpublishedPlaytestModeTooltipDisplayCount,
		wasPushNotificationsUpsellShownToday = wasPushNotificationsUpsellShownToday,
		markPushNotificationsUpsellShown = markPushNotificationsUpsellShown,
		retryAdUpsellRead = retryAdUpsellRead,
		getAdUpsellState = getAdUpsellState,
		recordAdUpsellCompletedTurn = recordAdUpsellCompletedTurn,
		recordAdUpsellPublish = recordAdUpsellPublish,
		attachPendingAdUpsellMilestones = attachPendingAdUpsellMilestones,
		pruneAdUpsellAnchors = pruneAdUpsellAnchors,
		markAdUpsellAnchorImpressed = markAdUpsellAnchorImpressed,
		markAdUpsellDismissedPermanently = markAdUpsellDismissedPermanently,
		isPushNotificationsUpsellDismissedPermanently = isPushNotificationsUpsellDismissedPermanently,
		markPushNotificationsUpsellDismissedPermanently = markPushNotificationsUpsellDismissedPermanently,
		clearSessionCacheForTests = clearSessionCacheForTests,
	}
end

local buildAppStorage = createBuildAppStorage(AppStorageService, HttpService)

return {
	getAdCampaignCardStorage = if FFlagBuildAgentAdCampaignCard then buildAppStorage.getAdCampaignCardStorage else nil,
	STORAGE_KEY = "BuildAppStorageKey",
	AD_UPSELL_SCHEDULER_VERSION = 4,

	getChatDraft = buildAppStorage.getChatDraft,
	setChatDraft = buildAppStorage.setChatDraft,
	getHadNoBuildAccess = buildAppStorage.getHadNoBuildAccess,
	setHadNoBuildAccess = buildAppStorage.setHadNoBuildAccess,
	getDictationU13PolicyShown = buildAppStorage.getDictationU13PolicyShown,
	setDictationU13PolicyShown = buildAppStorage.setDictationU13PolicyShown,
	getUnpublishedPlaytestModeTooltipDisplayCount = buildAppStorage.getUnpublishedPlaytestModeTooltipDisplayCount,
	incrementUnpublishedPlaytestModeTooltipDisplayCount = buildAppStorage.incrementUnpublishedPlaytestModeTooltipDisplayCount,
	wasPushNotificationsUpsellShownToday = buildAppStorage.wasPushNotificationsUpsellShownToday,
	markPushNotificationsUpsellShown = buildAppStorage.markPushNotificationsUpsellShown,
	retryAdUpsellRead = buildAppStorage.retryAdUpsellRead,
	getAdUpsellState = buildAppStorage.getAdUpsellState,
	recordAdUpsellCompletedTurn = buildAppStorage.recordAdUpsellCompletedTurn,
	recordAdUpsellPublish = buildAppStorage.recordAdUpsellPublish,
	attachPendingAdUpsellMilestones = buildAppStorage.attachPendingAdUpsellMilestones,
	pruneAdUpsellAnchors = buildAppStorage.pruneAdUpsellAnchors,
	markAdUpsellAnchorImpressed = buildAppStorage.markAdUpsellAnchorImpressed,
	markAdUpsellDismissedPermanently = buildAppStorage.markAdUpsellDismissedPermanently,
	isPushNotificationsUpsellDismissedPermanently = buildAppStorage.isPushNotificationsUpsellDismissedPermanently,
	markPushNotificationsUpsellDismissedPermanently = buildAppStorage.markPushNotificationsUpsellDismissedPermanently,
	clearSessionCacheForTests = buildAppStorage.clearSessionCacheForTests,
	createForTests = createBuildAppStorage,
}