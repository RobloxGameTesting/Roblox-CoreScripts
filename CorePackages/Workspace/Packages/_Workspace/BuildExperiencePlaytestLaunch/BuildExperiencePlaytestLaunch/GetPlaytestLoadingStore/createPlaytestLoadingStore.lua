local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent

local Signals = require(parent.Signals)

local function createPlaytestLoadingStore()
	local loadingSignals = {}

	local function getLoadingSignal(key: number)
		local loadingSignal = loadingSignals[key]
		if loadingSignal == nil then
			local signal, setAgentStatus = Signals.createSignal("Idle")
			local signal2, setPlaytestStatus = Signals.createSignal("Idle")

			local computed = Signals.createComputed(function(p): string
				if signal(p) == "Loading" or signal2(p) == "Loading" then
					return "Loading"
				end
				if signal(p) == "Completed" or signal2(p) == "Completed" then
					return "Completed"
				end
				return "Idle"
			end)

			local computed2 = Signals.createComputed(function(p)
				return signal2(p) == "Loading"
			end)
			loadingSignal = {
				getAgentStatus = signal,
				setAgentStatus = setAgentStatus,
				getPlaytestStatus = signal2,
				setPlaytestStatus = setPlaytestStatus,
				getStatus = computed,
				getIsPlaytestLoading = computed2,
			}
			loadingSignals[key] = loadingSignal
		end
		return loadingSignal
	end

	local function getAgentStatusForPlaceId(p: number)
		return getLoadingSignal(p).getAgentStatus
	end

	local function getPlaytestStatusForPlaceId(p: number)
		return getLoadingSignal(p).getPlaytestStatus
	end

	local function getStatusForPlaceId(p: number)
		return getLoadingSignal(p).getStatus
	end

	local function getIsPlaytestLoadingForPlaceId(p: number)
		return getLoadingSignal(p).getIsPlaytestLoading
	end

	local function setAgentStatusForPlaceId(p: number, agentStatus: string)
		getLoadingSignal(p).setAgentStatus(agentStatus)
	end

	local function setPlaytestStatusForPlaceId(p: number, playtestStatus: string)
		getLoadingSignal(p).setPlaytestStatus(playtestStatus)
	end

	local function clearCompletedStatusForPlaceId(p: number)
		local loadingSignal = getLoadingSignal(p)
		if loadingSignal.getStatus() ~= "Completed" then
			return
		end

		loadingSignal.setAgentStatus("Idle")
		loadingSignal.setPlaytestStatus("Idle")
	end

	return {
		getAgentStatusForPlaceId = getAgentStatusForPlaceId,
		getPlaytestStatusForPlaceId = getPlaytestStatusForPlaceId,
		getStatusForPlaceId = getStatusForPlaceId,
		getIsPlaytestLoadingForPlaceId = getIsPlaytestLoadingForPlaceId,
		setAgentStatusForPlaceId = setAgentStatusForPlaceId,
		setPlaytestStatusForPlaceId = setPlaytestStatusForPlaceId,
		clearCompletedStatusForPlaceId = clearCompletedStatusForPlaceId,
	}
end

return createPlaytestLoadingStore