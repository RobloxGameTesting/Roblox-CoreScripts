local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local function createAgentRollbackRequestStore()
	local count = 0
	local requestSignals = {}
	local v
	local v2

	local function getRequestSignal(key: number) -- 3 equivalent calls inferred from this helper
		local requestSignal = requestSignals[key]
		if requestSignal == nil then
			local signal, setIsPending = Signals.createSignal(false)
			requestSignal = {
				getIsPending = signal,
				setIsPending = setIsPending,
			}
			requestSignals[key] = requestSignal
		end
		return requestSignal
	end

	local function getIsPendingForPlaceId(p: number)
		return getRequestSignal(p).getIsPending -- inferred equivalent call
	end

	local function turnStarterMatchesTarget(p): boolean -- 2 equivalent calls inferred from this helper
		return v ~= nil
			and v.target.placeId == p.placeId
			and (p.universeId == nil or v.target.universeId == p.universeId)
	end

	local function finishRequest(data, err: string?) -- 10 equivalent calls inferred from this helper
		if v2 ~= data then
			return
		end
		v2 = nil
		getRequestSignal(data.target.placeId).setIsPending(false) -- inferred equivalent call
		if err == nil then
			data.resolve()
		else
			data.reject(err)
		end
	end

	local function registerTurnStarter(target, registration, startTurn): boolean
		if v ~= nil and v.registration ~= registration then
			return false
		end
		local data = v2
		if data ~= nil and (data.target.placeId ~= target.placeId or data.target.universeId ~= target.universeId) then
			finishRequest(data, "agent_rollback_start_failed") -- inferred equivalent call
		end

		v = {
			target = target,
			registration = registration,
			startTurn = startTurn,
		}
		return true
	end

	local function unregisterTurnStarter(registration)
		if v == nil or v.registration ~= registration then
			return
		end
		v = nil
		local data = v2
		if data ~= nil then
			finishRequest(data, "agent_rollback_start_failed") -- inferred equivalent call
		end
	end

	local function beginRequest(p)
		if v2 ~= nil then
			return nil, Promise.reject("agent_rollback_busy")
		elseif not turnStarterMatchesTarget(p) then -- inferred equivalent call
			return nil, Promise.reject("agent_rollback_no_turn_starter")
		end

		count += 1
		local id = count
		local v3 = v
		local promise = Promise.new(function(resolve, reject)
			v2 = {
				id = id,
				target = {
					universeId = if p.universeId ~= nil then p.universeId else v3.target.universeId,
					placeId = p.placeId,
				},
				resolve = resolve,
				reject = reject,
			}
			getRequestSignal(p.placeId).setIsPending(true) -- inferred equivalent call
		end)
		return id, promise
	end

	local function setRequestData(id: number, data)
		local data2 = v2
		if data2 == nil or data2.id ~= id then
			return false
		end
		if not turnStarterMatchesTarget(data2.target) then -- inferred equivalent call
			finishRequest(data2, "agent_rollback_start_failed") -- inferred equivalent call
			return false
		end
		local v3 = v
		if v3 == nil then
			finishRequest(data2, "agent_rollback_start_failed") -- inferred equivalent call
			return false
		end
		local v4 = {
			id = id,
			universeId = data2.target.universeId,
			placeId = data2.target.placeId,
			versionNumber = data.versionNumber,
			noteTitle = data.noteTitle,
			noteDescription = data.noteDescription,
		}
		local success, result = pcall(v3.startTurn, v4, function()
			finishRequest(data2) -- inferred equivalent call
		end, function()
			finishRequest(data2, "agent_rollback_start_failed") -- inferred equivalent call
		end)
		if not success or not result then
			finishRequest(data2, "agent_rollback_start_failed") -- inferred equivalent call
		end
		return success and result
	end

	local function failRequest(id: number): boolean
		local data = v2
		if data == nil or data.id ~= id then
			return false
		end
		finishRequest(data, "agent_rollback_start_failed") -- inferred equivalent call
		return true
	end

	local function cancelRequestForPlaceId(placeId: number): boolean
		local data = v2
		if data == nil or data.target.placeId ~= placeId then
			return false
		end
		finishRequest(data, "agent_rollback_cancelled") -- inferred equivalent call
		return true
	end

	local function request(p, data)
		local id, v = beginRequest(p)
		if id ~= nil then
			setRequestData(id, data)
		end
		return v
	end

	local function reset()
		local data = v2
		if data ~= nil then
			finishRequest(data, "agent_rollback_start_failed") -- inferred equivalent call
		end
		v = nil
	end

	return {
		getIsPendingForPlaceId = getIsPendingForPlaceId,
		registerTurnStarter = registerTurnStarter,
		unregisterTurnStarter = unregisterTurnStarter,
		beginRequest = beginRequest,
		setRequestData = setRequestData,
		failRequest = failRequest,
		cancelRequestForPlaceId = cancelRequestForPlaceId,
		request = request,
		reset = reset,
	}
end

return createAgentRollbackRequestStore