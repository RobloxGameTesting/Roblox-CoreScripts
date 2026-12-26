local StartupStore = script:FindFirstAncestor("StartupStore")
local parent = StartupStore.Parent

local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local retrievalStatus = require(parent.Http).Enum.RetrievalStatus

local function isRetrievalStatus(p): boolean -- 2 equivalent calls inferred from this helper
	return p == retrievalStatus.NotStarted
		or p == retrievalStatus.Fetching
		or p == retrievalStatus.Failed
		or p == retrievalStatus.Done
end

local function joinRetrievalStatus(status: string?, p: string?)
	if not isRetrievalStatus(status) then -- inferred equivalent call
		status = nil
	end
	if not isRetrievalStatus(p) then -- inferred equivalent call
		p = nil
	end
	if status == nil then
		return p
	end
	if p == nil then
		return status
	end
	if status == retrievalStatus.Failed or p == retrievalStatus.Failed then
		return retrievalStatus.Failed
	end
	if status == retrievalStatus.NotStarted and p == retrievalStatus.NotStarted then
		return retrievalStatus.NotStarted
	end
	if status == retrievalStatus.Done and p == retrievalStatus.Done then
		return retrievalStatus.Done
	end
	return retrievalStatus.Fetching
end

local function defaultGamesPageDataStatus() -- 2 equivalent calls inferred from this helper
	return {
		status = retrievalStatus.NotStarted,
		isRefreshFetch = false,
	}
end

return Signals.createComputed(function()
	local signal, setPreloading = Signals.createSignal(true)

	local signal2, setHomePageDataStatus = Signals.createSignal(retrievalStatus.NotStarted)

	local signal3, fn = Signals.createSignal(defaultGamesPageDataStatus()) -- inferred equivalent call

	local signal4, setFetchHomePageDataStatusAll = Signals.createSignal(retrievalStatus.NotStarted)

	local function setGamesPageDataStatus(status: string, isRefreshFetch: boolean?)
		fn({
			status = status,
			isRefreshFetch = isRefreshFetch or false,
		})
	end

	local computed = Signals.createComputed(function(p): boolean
		local result = signal3(p)
		local status = result.status
		local result2 = signal2(p)
		local result3 = signal4(p)

		local joinedRetrievalStatus = joinRetrievalStatus(joinRetrievalStatus(status, result2), result3)
		return joinedRetrievalStatus ~= retrievalStatus.NotStarted
	end)

	local function reset()
		SignalsExperimental.batch(function()
			setPreloading(true)
			setHomePageDataStatus(retrievalStatus.NotStarted)
			fn(defaultGamesPageDataStatus()) -- inferred equivalent call
			setFetchHomePageDataStatusAll(retrievalStatus.NotStarted)
		end)
	end

	return {
		getPreloading = signal,
		getHomePageDataStatus = signal2,
		getGamesPageDataStatus = signal3,
		getFetchHomePageDataStatusAll = signal4,
		getAppLoadingStarted = computed,
		setPreloading = setPreloading,
		setHomePageDataStatus = setHomePageDataStatus,
		setGamesPageDataStatus = setGamesPageDataStatus,
		setFetchHomePageDataStatusAll = setFetchHomePageDataStatusAll,
		reset = reset,
	}
end)