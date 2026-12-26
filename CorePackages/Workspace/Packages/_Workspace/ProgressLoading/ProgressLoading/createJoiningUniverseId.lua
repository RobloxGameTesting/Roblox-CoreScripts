local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Signals = require(parent.Signals)
local PlaceDetails = require(parent.DataHydration.PlaceDetails)

local FFlagDataHydrationAccountResetGeneration = require(parent.DataHydration.FFlagDataHydrationAccountResetGeneration)

local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)

local function createJoiningUniverseId(p: number, p2: number?, p3)
	local instance = if p3 and p3.dataModel then p3.dataModel else game

	local placeDetailsStore = p3 and p3.placeDetailsStore

	local v = if p2 and p2 > 0 then p2 else nil
	local v2 = if instance.GameId > 0 then instance.GameId else v or 0
	local signal, fn = Signals.createSignal(v2)
	local flag = instance.GameId > 0
	local v3 = if p > 0 then p else math.max(instance.PlaceId, 0)

	local gameIdChangedConnection
	local placeIdChangedConnection
	local thread
	local effect
	local done = false

	local function resolveUniverseId(id: number) -- 2 equivalent calls inferred from this helper
		if flag or id <= 0 then
			return
		end
		flag = true
		if gameIdChangedConnection then
			gameIdChangedConnection:Disconnect()
			gameIdChangedConnection = nil
		end
		if v and id ~= v then
			LoadingScreenTelemetry.countJoiningUniverseIdHintMismatch()
		end
		fn(id)
	end

	local function startLookup(p: number) -- 2 equivalent calls inferred from this helper
		if done or p <= 0 or flag then
			return
		end
		done = true
		local text = tostring(p)
		thread = task.defer(function()
			thread = nil

			local v = placeDetailsStore or PlaceDetails.getPlaceDetailsStore(false)
			local getAccountResetGeneration = v.getAccountResetGeneration
			effect = Signals.createEffect(function(p)
				if flag then
					return
				end

				if FFlagDataHydrationAccountResetGeneration and getAccountResetGeneration then
					getAccountResetGeneration(p)
				end
				local data = v.getAndFetchPlaceDetails(text).data(p)
				local universeId = if data and data.universeId then tonumber(data.universeId) else nil
				if universeId then
					resolveUniverseId(universeId) -- inferred equivalent call
				end
			end)
		end)
	end

	local function onGameId()
		resolveUniverseId(instance.GameId) -- inferred equivalent call
	end

	local function onPlaceId()
		local placeId = instance.PlaceId
		if placeId <= 0 then
			return
		end
		if placeIdChangedConnection then
			placeIdChangedConnection:Disconnect()
			placeIdChangedConnection = nil
		end
		startLookup(placeId) -- inferred equivalent call
	end

	if instance.GameId <= 0 then
		gameIdChangedConnection = instance:GetPropertyChangedSignal("GameId"):Connect(onGameId)
	end
	if v3 <= 0 then
		placeIdChangedConnection = instance:GetPropertyChangedSignal("PlaceId"):Connect(onPlaceId)
	end
	startLookup(v3) -- inferred equivalent call

	return {
		getUniverseId = signal,
		destroy = function()
			if gameIdChangedConnection then
				gameIdChangedConnection:Disconnect()
				gameIdChangedConnection = nil
			end
			if placeIdChangedConnection then
				placeIdChangedConnection:Disconnect()
				placeIdChangedConnection = nil
			end
			if thread then
				task.cancel(thread)
				thread = nil
			end
			if effect then
				effect()
				effect = nil
			end
		end,
	}
end

return createJoiningUniverseId