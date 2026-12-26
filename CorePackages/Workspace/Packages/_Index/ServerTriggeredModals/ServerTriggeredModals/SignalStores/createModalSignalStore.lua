local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local Signals = require(parent.Signals)
local ServerDrivenUi = require(parent.ServerDrivenUi)
local EntryPoint = require(ServerTriggeredModals.EntryPoint)

return function()
	local entries = {}

	local function getOrCreateEntry(key)
		local entry = entries[key]
		if entry == nil then
			local signal, set = Signals.createSignal(nil)
			local signal2, set2 = Signals.createSignal(false)
			local signal3, set3 = Signals.createSignal(false)
			entry = {
				metadata = {
					get = signal,
					set = set,
				},
				hasShown = {
					get = signal2,
					set = set2,
				},
				primaryHandlerClaimed = {
					get = signal3,
					set = set3,
				},
			}
			entries[key] = entry
		end
		return entry
	end

	local function getMetadataGetter(p)
		return getOrCreateEntry(p).metadata.get
	end

	local function setMetadata(p, metadata)
		getOrCreateEntry(p).metadata.set(metadata)
	end

	local function getHasShownGetter(p)
		return getOrCreateEntry(p).hasShown.get
	end

	local function setHasShown(p, hasShown: boolean)
		getOrCreateEntry(p).hasShown.set(hasShown)
	end

	local function getPrimaryHandlerClaimedGetter(p)
		return getOrCreateEntry(p).primaryHandlerClaimed.get
	end

	local function tryClaimPrimaryHandler(p): boolean
		local entry = getOrCreateEntry(p)
		if entry.primaryHandlerClaimed.get() then
			return false
		end
		entry.primaryHandlerClaimed.set(true)
		return true
	end

	local function releasePrimaryHandler(p)
		getOrCreateEntry(p).primaryHandlerClaimed.set(false)
	end

	return {
		getMetadataGetter = getMetadataGetter,
		setMetadata = setMetadata,
		getHasShownGetter = getHasShownGetter,
		setHasShown = setHasShown,
		getPrimaryHandlerClaimedGetter = getPrimaryHandlerClaimedGetter,
		tryClaimPrimaryHandler = tryClaimPrimaryHandler,
		releasePrimaryHandler = releasePrimaryHandler,
	}
end