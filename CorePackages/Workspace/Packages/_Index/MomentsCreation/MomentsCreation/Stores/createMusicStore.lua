local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)

local createMusicSource = require(MomentsCreation.Stores.createMusicSource)

local GetFFlagMomentsCreationMusicSearchStateFix = require(MomentsCreation.Flags.GetFFlagMomentsCreationMusicSearchStateFix)
local Music = require(MomentsCreation.Types.Music)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createMusicStore(p)
	local v = p or createMusicSource()

	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal({})
	local signal3, fn3 = createSignal("idle")
	local signal4, fn4 = createSignal(false)
	local signal5, fn5 = createSignal(false)

	local count = 0

	local set = {}

	local v2 = ""
	local value

	local currentCursor

	local computed = createComputed(function(p)
		local result = signal(p)
		local result2 = {}
		for _, key in signal2(p) do
			local entry = result[key]
			if entry ~= nil then
				table.insert(result2, entry)
			end
		end
		return result2
	end)

	local function mergeInfo(list) -- 6 equivalent calls inferred from this helper
		if #list == 0 then
			return
		end
		local clone = table.clone(signal(false))
		for _, item in list do
			clone[item.AssetId] = item
		end
		fn(clone)
	end

	local function extractIds(items) -- 2 equivalent calls inferred from this helper
		local assetIds = {}
		for _, item in items do
			table.insert(assetIds, item.AssetId)
		end
		return assetIds
	end

	local function setCursor(cursor) -- 5 equivalent calls inferred from this helper
		currentCursor = cursor
		fn4(cursor ~= nil and not cursor.isFinished())
		fn5(false)
	end

	local function search(p: string, value2: number?)
		v2 = p
		value = value2
		setCursor(nil) -- inferred equivalent call
		if not GetFFlagMomentsCreationMusicSearchStateFix() then
			task.spawn(function()
				local success, result, cursor = pcall(v.searchMusic, p, value2 or 30)
				if not success then
					return
				end
				mergeInfo(result) -- inferred equivalent call
				fn2(extractIds(result)) -- inferred equivalent call
				setCursor(cursor) -- inferred equivalent call
			end)
			return
		end

		count += 1
		local thisCount = count
		fn3("loading")

		fn2({})
		task.spawn(function()
			local success, result, cursor = pcall(v.searchMusic, p, value2 or 30)

			if thisCount ~= count then
				return
			end
			if not success then
				fn3("error")
				return
			end
			mergeInfo(result) -- inferred equivalent call
			fn2(extractIds(result)) -- inferred equivalent call
			setCursor(cursor) -- inferred equivalent call
			fn3("success")
		end)
	end

	local function fetchInfo(key: number)
		if signal(false)[key] ~= nil then
			return
		end
		if GetFFlagMomentsCreationMusicSearchStateFix() then
			if set[key] then
				return
			end
			set[key] = true
			task.spawn(function()
				local success, result = pcall(v.getMetadata, { key })
				set[key] = nil
				if success then
					mergeInfo(result) -- inferred equivalent call
				end
			end)
			return
		end
		task.spawn(function()
			local success, result = pcall(v.getMetadata, { key })
			if success then
				mergeInfo(result) -- inferred equivalent call
			end
		end)
	end

	local function retry()
		search(v2, value)
	end

	local function fetchLandingMusic(p: number)
		local success, result = pcall(function()
			local music = v.searchMusic("", p)
			return music
		end)
		if not success then
			return {}
		end
		mergeInfo(result) -- inferred equivalent call
		return result
	end

	local function loadMore()
		local thisCursor = currentCursor
		if thisCursor == nil or not signal4(false) or signal5(false) then
			return
		end
		fn5(true)
		task.spawn(function()
			local success, result = pcall(thisCursor.nextPage)
			if currentCursor ~= thisCursor then
				return
			end
			if not success then
				setCursor(nil) -- inferred equivalent call

				return
			end
			mergeInfo(result) -- inferred equivalent call

			local clone = table.clone(signal2(false))
			local set = {}
			for _, key in clone do
				set[key] = true
			end
			for _, v in result do
				if not set[v.AssetId] then
					set[v.AssetId] = true
					table.insert(clone, v.AssetId)
				end
			end
			fn2(clone)
			setCursor(thisCursor) -- inferred equivalent call
		end)
	end

	return {
		getInfoMap = signal,
		getResults = computed,
		getSearchStatus = signal3,
		search = search,
		retry = retry,
		getHasMore = signal4,
		getIsLoadingMore = signal5,
		loadMore = loadMore,
		fetchInfo = fetchInfo,
		fetchLandingMusic = fetchLandingMusic,
	}
end

return createMusicStore