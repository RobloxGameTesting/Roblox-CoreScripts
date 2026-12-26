local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields
local DwellTracker = require(script.Parent.DwellTracker)
local GameDwellItem = require(script.Parent.GameDwellItem)
local buildGameDwellEvent = require(script.Parent.buildGameDwellEvent)
local createDeferredDwellSender = require(script.Parent.createDeferredDwellSender)
local sendGameDwellEvent = require(DiscoveryAnalytics.Events.sendGameDwellEvent)

local FFlagLuaAppSduiGameDwellDeferSend = require(parent.SharedFlags).FFlagLuaAppSduiGameDwellDeferSend

local function itemFromAnalytics(data, cell: number, itemData)
	if type(itemData) ~= "table" then
		return nil
	end

	local universeId = tonumber(itemData.universeId)
	if not universeId or universeId <= 0 or itemData.tileType == "Blank" then
		return nil
	end
	local rowPositionFields = calculateRowPositionFields(cell, data.itemsPerRow, data.startRowNumber)
	local topicContentsIndex = tonumber(itemData.topicContentsIndex)
	local adFlag = itemData.adFlag

	local flag = adFlag == true
		or adFlag == 1
		or type(adFlag) == "string" and (adFlag:lower() == "true" or adFlag:lower() == "t")
	return {
		universeId = universeId,
		cell = cell,
		rank = if topicContentsIndex and topicContentsIndex > 0 and topicContentsIndex % 1 == 0
			then topicContentsIndex
			else -1,
		row = rowPositionFields.rowInSort,
		rowOnPage = rowPositionFields.rowOnPage,
		positionInRow = rowPositionFields.positionInRow,
		componentType = tostring(itemData.itemComponentType or itemData.componentType or "unknown"),
		adFlag = if flag then 1 else 0,
		adId = if flag then tostring(itemData.adId or "0") else "0",
	}
end

local function createGameDwellObserver(data)
	local currentState

	local function detach(value: string?)
		local previousState = currentState
		if not previousState then
			return
		end
		currentState = nil
		for _, connection in previousState.connections do
			connection:Disconnect()
		end
		if FFlagLuaAppSduiGameDwellDeferSend and previousState.scrollConnection then
			previousState.scrollConnection:disconnect()
			previousState.scrollConnection = nil
		end
		previousState.tracker.close(value or "collectionReplaced")
		if FFlagLuaAppSduiGameDwellDeferSend then
			previousState.deferredSender.flushAll()
		end
	end

	local function createTracker(data2, p: number, deferredDwellSender)
		local state = {
			gameSetTypeId = tostring(data2.collectionId),
			sortPos = tonumber(data2.collectionPosition) or -1,
			collectionComponentType = tostring(data2.collectionComponentType or "unknown"),
			measurementVersion = 1,
			scanDebounceMs = math.floor(p * 1000),
		}
		if data.collectionItemSize then
			state.collectionItemSize = data.collectionItemSize
		end
		local HttpService = game:GetService("HttpService")
		local v = {
			now = function(): number
				return math.floor(os.clock() * 1000)
			end,
			wallNow = function()
				return DateTime.now().UnixTimestampMillis
			end,
			newUuid = function(): string
				return HttpService:GenerateGUID(false)
			end,
			getItem = function(cell)
				return itemFromAnalytics(data2, cell, data.getItemData(cell))
			end,
			identity = GameDwellItem.identity,

			sendStarts = if FFlagLuaAppSduiGameDwellDeferSend
				then function(p)
					deferredDwellSender.enqueue(function()
						sendGameDwellEvent(
							"gameDwellStart",
							buildGameDwellEvent.starts(state, p),
							data.pageContext
						)
					end)
				end
				else function(p)
					sendGameDwellEvent("gameDwellStart", buildGameDwellEvent.starts(state, p), data.pageContext)
				end,
			sendEnds = if FFlagLuaAppSduiGameDwellDeferSend
				then function(p)
					deferredDwellSender.enqueue(function()
						sendGameDwellEvent("gameDwellEnd", buildGameDwellEvent.ends(state, p), data.pageContext)
					end)
				end
				else function(p)
					sendGameDwellEvent("gameDwellEnd", buildGameDwellEvent.ends(state, p), data.pageContext)
				end,
		}
		return DwellTracker.new(v)
	end

	return {
		attach = function(callback, p)
			detach()
			local collectionData = data.getCollectionData()
			local collectionId = if type(collectionData) == "table" then collectionData.collectionId else nil

			if collectionId == nil or collectionId == -1 then
				return function() end
			end
			local deferredDwellSender = if FFlagLuaAppSduiGameDwellDeferSend then createDeferredDwellSender() else nil
			local state = {
				blocked = {},
				connections = {},
				scrollConnection = if FFlagLuaAppSduiGameDwellDeferSend and data.scrollViewPositionChangedSignal
					then data.scrollViewPositionChangedSignal:connect(
						deferredDwellSender.recordScrollActivity
					)
					else nil,

				tracker = createTracker(
					table.clone(collectionData),
					p,
					if FFlagLuaAppSduiGameDwellDeferSend then deferredDwellSender else nil
				),
				deferredSender = if FFlagLuaAppSduiGameDwellDeferSend then deferredDwellSender else nil,
			}
			currentState = state
			local function boundary(key: string, flag: boolean) -- 4 equivalent calls inferred from this helper
				if currentState ~= state or (state.blocked[key] == true) == flag then
					return
				end
				state.blocked[key] = if flag then true else nil
				if flag then
					state.tracker.close(key)
					if FFlagLuaAppSduiGameDwellDeferSend then
						state.deferredSender.flushAll()
					end
				elseif next(state.blocked) == nil then
					callback()
				end
			end
			local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
			local ExperienceService = game:GetService("ExperienceService")
			state.connections = {
				AppLifecycleObserverService.OnHide:Connect(function()
					boundary("background", true) -- inferred equivalent call
				end),
				AppLifecycleObserverService.OnUnhide:Connect(function()
					boundary("background", false) -- inferred equivalent call
				end),
				ExperienceService:RegisterForExperienceJoin(function()
					boundary("experience", true) -- inferred equivalent call
				end),
				ExperienceService:RegisterForExperienceLeave(function()
					boundary("experience", false) -- inferred equivalent call
				end),
			}

			return function(value: string?)
				if currentState == state then
					detach(value)
				end
			end
		end,
		sample = function(p, flag)
			local currentState2 = currentState
			if not currentState2 then
				return
			end
			if not flag then
				currentState2.tracker.close("detectorUnavailable")
				if FFlagLuaAppSduiGameDwellDeferSend then
					currentState2.deferredSender.flushAll()
				end
			elseif next(currentState2.blocked) == nil then
				currentState2.tracker.sample(p)
			end
		end,
		focusChanged = function(flag)
			local currentState2 = currentState
			if currentState2 and not flag then
				currentState2.tracker.close("navigation")
				if FFlagLuaAppSduiGameDwellDeferSend then
					currentState2.deferredSender.flushAll()
				end
			end
		end,
	}
end

return createGameDwellObserver