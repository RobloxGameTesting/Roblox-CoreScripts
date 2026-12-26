local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)
local result = require(AppChat.Logger):new(script.Name)

local DataStatus = DataHydration.DataStatus

local function resolveLocalUserId(p) -- 1 equivalent call inferred from this helper
	return LocalUserIdStore.getCurrentUserId(p)
end

local function createSessionFriendsChatMetadataStore()
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(DataStatus.NotReady)
	local signal3, fn3 = Signals.createSignal(0)
	local friendsChatMetadata = {
		data = signal,
		status = signal2,
	}
	local count = 0
	local flag = false

	local function setResult(p, ready) -- 3 equivalent calls inferred from this helper
		SignalsExperimental.batch(function()
			fn(p)
			fn2(ready)
		end)
	end

	local function ignorePendingResponse() -- 4 equivalent calls inferred from this helper
		count += 1
		flag = false
	end

	local function startFetch()
		ignorePendingResponse() -- inferred equivalent call
		local thisCount = count
		flag = true
		if signal2(false) == DataStatus.Failed then
			fn2(DataStatus.NotReady)
		end

		local function onFetchFailed(metadata) -- 2 equivalent calls inferred from this helper
			if thisCount ~= count then
				return
			end
			flag = false
			result:warning(`Failed to fetch Friends Chat metadata: {tostring(metadata)}`)
			fn2(DataStatus.Failed)
		end

		local success, metadata = pcall(AppChatNetworking.http.GetMetadata)
		if success then
			metadata:andThen(function(p)
				if thisCount ~= count then
					return
				end
				if p == nil or p.responseBody == nil then
					onFetchFailed("Missing Friends Chat metadata response body") -- inferred equivalent call
				else
					flag = false
					setResult(p.responseBody, DataStatus.Ready) -- inferred equivalent call
				end
			end)
				:catch(onFetchFailed)
				:finally(function()
					if thisCount == count then
						flag = false
					end
				end)
		else
			onFetchFailed(metadata) -- inferred equivalent call
		end
	end

	local function getFriendsChatMetadata(path)
		signal3(path)
		if not flag and signal(false) == nil and signal2(false) == DataStatus.NotReady then
			startFetch()
		end
		return friendsChatMetadata
	end

	local function getCachedFriendsChatMetadata(_)
		return friendsChatMetadata
	end

	local function fetchFriendsChatMetadata()
		startFetch()
		return friendsChatMetadata
	end

	local function updateFriendsChatMetadata(path)
		ignorePendingResponse() -- inferred equivalent call
		setResult(path, DataStatus.Ready) -- inferred equivalent call
	end

	local function clear()
		ignorePendingResponse() -- inferred equivalent call
		SignalsExperimental.batch(function()
			fn(nil)
			fn2(DataStatus.NotReady)
			fn3(function(x)
				return x + 1
			end)
		end)
	end

	local function dispose()
		ignorePendingResponse() -- inferred equivalent call
		setResult(nil, DataStatus.NotReady) -- inferred equivalent call
	end

	return {
		getFriendsChatMetadata = getFriendsChatMetadata,
		getCachedFriendsChatMetadata = getCachedFriendsChatMetadata,
		fetchFriendsChatMetadata = fetchFriendsChatMetadata,
		updateFriendsChatMetadata = updateFriendsChatMetadata,
		clear = clear,
		dispose = dispose,
	}
end

local function createFriendsChatMetadataStore()
	if FFlagAppChatUseSignalsForChatSettings then
		return createSessionFriendsChatMetadataStore()
	end

	local dataCache = DataHydration.createDataCache()
	local dataResolver = DataHydration.createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(_: string)
			return AppChatNetworking.http.GetMetadata():andThen(function(p)
				return p.responseBody
			end)
		end,
		logError = function(message)
			result:warning(`Failed to fetch Friends Chat metadata: {tostring(message)}`)
		end,
	})

	local function getFriendsChatMetadata(path)
		return dataResolver.getAndFetchItem(resolveLocalUserId(path))
	end

	local function getCachedFriendsChatMetadata(path)
		return dataResolver.getCachedItem(resolveLocalUserId(path))
	end

	local function fetchFriendsChatMetadata()
		return dataResolver.fetchItem(resolveLocalUserId(false))
	end

	local function updateFriendsChatMetadata(path)
		dataCache.replaceItem(resolveLocalUserId(false), path) -- inferred equivalent call
	end

	return {
		getFriendsChatMetadata = getFriendsChatMetadata,
		getCachedFriendsChatMetadata = getCachedFriendsChatMetadata,
		fetchFriendsChatMetadata = fetchFriendsChatMetadata,
		updateFriendsChatMetadata = updateFriendsChatMetadata,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createFriendsChatMetadataStore