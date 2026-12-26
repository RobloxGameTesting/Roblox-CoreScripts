local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)

local requestBuildGameCards = require(DataHydration.CreatorAgentChat.BuildGameCards.requestBuildGameCards)
local BuildGameCardsStoreTypes = require(script.Parent.BuildGameCardsStoreTypes)

local BuildGameCardsStatus = BuildGameCardsStoreTypes.BuildGameCardsStatus

local function createBuildGameCardsStore(options)
	local options2 = options or {}
	local gameCards = if options2.requestGameCards ~= nil then options2.requestGameCards else requestBuildGameCards

	local sessionId = 0
	local function createInitialState()
		sessionId += 1
		return {
			sessionId = sessionId,
			cards = {},
			status = BuildGameCardsStatus.Idle,
			isLoadingMore = false,
			seed = nil,
			cursor = nil,
			pageLimit = nil,
		}
	end

	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(createInitialState)

	local computed = Signals.createComputed(function(p)
		return sessionScopedSignal(p).cards
	end)
	local computed2 = Signals.createComputed(function(p)
		return sessionScopedSignal(p).status
	end)
	local computed3 = Signals.createComputed(function(p)
		return sessionScopedSignal(p).isLoadingMore
	end)
	local computed4 = Signals.createComputed(function(p): boolean
		local result = sessionScopedSignal(p)
		return result.cursor ~= nil and result.seed ~= nil
	end)
	local computed5 = Signals.createComputed(function(p)
		return sessionScopedSignal(p).seed
	end)
	local computed6 = Signals.createComputed(function(p)
		return sessionScopedSignal(p).cursor
	end)

	local fn2
	local count = 0

	local function cancel() -- 2 equivalent calls inferred from this helper
		count += 1
		if fn2 ~= nil then
			local fn = fn2
			fn2 = nil
			fn()
		end
	end

	local function startRequest(data, callback)
		cancel() -- inferred equivalent call
		local thisCount = count
		local sessionId = sessionScopedSignal(false).sessionId
		local result = gameCards({
			limit = data.limit,
			seed = data.seed,
			cursor = data.cursor,
			url = options2.url,
			network = options2.network,
			getAuthHeaders = options2.getAuthHeaders,
		})

		local flag = false
		local effect

		local function cleanup() -- 2 equivalent calls inferred from this helper
			if effect ~= nil then
				local previousEffect = effect
				effect = nil
				previousEffect()
			end
			result.dispose()
		end

		local function settle(state) -- 2 equivalent calls inferred from this helper
			if flag or state.status == "pending" then
				return
			end
			flag = true
			if thisCount == count then
				fn2 = nil
			end
			cleanup() -- inferred equivalent call
			if thisCount ~= count or sessionScopedSignal(false).sessionId ~= sessionId then
				return
			end
			callback(state)
		end

		local state = result.state(false)
		if state.status ~= "pending" then
			settle(state) -- inferred equivalent call
			return
		end

		fn2 = function()
			flag = true
			cleanup() -- inferred equivalent call
		end
		effect = Signals.createEffect(function(p)
			settle(result.state(p)) -- inferred equivalent call
		end)
	end

	local function fetchInitialPage(p)
		local limit = if p ~= nil then p.limit else nil
		local onSettled = if p ~= nil then p.onSettled else nil
		local result = sessionScopedSignal(false)

		fn({
			sessionId = result.sessionId,
			cards = {},
			status = BuildGameCardsStatus.Loading,
			isLoadingMore = false,
			seed = nil,
			cursor = nil,
			pageLimit = limit,
		})

		startRequest({ limit = limit }, function(p)
			local result = sessionScopedSignal(false)
			local result2 = p.result
			if p.status == "succeeded" and result2 ~= nil then
				fn({
					sessionId = result.sessionId,
					cards = result2.gameCards,
					status = BuildGameCardsStatus.Succeeded,
					isLoadingMore = false,
					seed = result2.seed,
					cursor = result2.cursor,
					pageLimit = limit,
				})
				if onSettled ~= nil then
					onSettled(true, result2)
				end
			else
				fn({
					sessionId = result.sessionId,
					cards = {},
					status = BuildGameCardsStatus.Failed,
					isLoadingMore = false,
					seed = nil,
					cursor = nil,
					pageLimit = limit,
				})
				if onSettled ~= nil then
					onSettled(false, nil)
				end
			end
		end)
	end

	local function ensureLoaded(p): boolean
		local status = sessionScopedSignal(false).status
		if status == BuildGameCardsStatus.Loading or status == BuildGameCardsStatus.Succeeded then
			return false
		end
		fetchInitialPage(p)
		return true
	end

	local function loadNextPage(p): boolean
		local result = sessionScopedSignal(false)

		if
			result.status ~= BuildGameCardsStatus.Succeeded
			or result.isLoadingMore
			or result.seed == nil
			or result.cursor == nil
		then
			return false
		end

		local limit = if p ~= nil and p.limit ~= nil then p.limit else result.pageLimit
		local onSettled = if p ~= nil then p.onSettled else nil
		local seed = result.seed
		local cursor = result.cursor

		fn({
			sessionId = result.sessionId,
			cards = result.cards,
			status = BuildGameCardsStatus.Succeeded,
			isLoadingMore = true,
			seed = seed,
			cursor = cursor,
			pageLimit = result.pageLimit,
		})

		startRequest({
			limit = limit,
			seed = seed,
			cursor = cursor,
		}, function(data)
			local result = sessionScopedSignal(false)
			local result2 = data.result
			if data.status == "succeeded" and result2 ~= nil then
				local cards = result.cards
				if #result2.gameCards > 0 then
					cards = table.clone(result.cards)
					for _, gameCard in result2.gameCards do
						table.insert(cards, gameCard)
					end
				end
				fn({
					sessionId = result.sessionId,
					cards = cards,
					status = BuildGameCardsStatus.Succeeded,
					isLoadingMore = false,
					seed = result2.seed,
					cursor = result2.cursor,
					pageLimit = result.pageLimit,
				})
				if onSettled ~= nil then
					onSettled(true, result2)
				end
			else
				local statusCode = if data.response ~= nil then data.response.statusCode else nil
				local flag = statusCode ~= nil
					and statusCode >= 400
					and statusCode < 500
					and statusCode ~= 408
					and statusCode ~= 429
				fn({
					sessionId = result.sessionId,
					cards = result.cards,
					status = BuildGameCardsStatus.Succeeded,
					isLoadingMore = false,
					seed = result.seed,
					cursor = if flag then nil else result.cursor,
					pageLimit = result.pageLimit,
				})
				if onSettled ~= nil then
					onSettled(false, nil)
				end
			end
		end)

		return true
	end

	local function reset()
		cancel() -- inferred equivalent call
		local result = sessionScopedSignal(false)
		fn({
			sessionId = result.sessionId,
			cards = {},
			status = BuildGameCardsStatus.Idle,
			isLoadingMore = false,
			seed = nil,
			cursor = nil,
			pageLimit = nil,
		})
	end

	return {
		getCards = computed,
		getStatus = computed2,
		getIsLoadingMore = computed3,
		getHasMore = computed4,
		getSeed = computed5,
		getCursor = computed6,
		ensureLoaded = ensureLoaded,
		fetchInitialPage = fetchInitialPage,
		loadNextPage = loadNextPage,
		reset = reset,
		dispose = reset,
	}
end

return createBuildGameCardsStore