local AuthCommon = script:FindFirstAncestor("AuthCommon")
local HttpService = game:GetService("HttpService")

local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)

local providerSet = {
	google = true,
	apple = true,
}

local function isStringKeyed(items): boolean -- 1 equivalent call inferred from this helper
	for k in items do
		if type(k) ~= "string" then
			return false
		end
	end
	return true
end

local function readMetadataMap() -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			return {}
		end
		return HttpService:JSONDecode(accountSwitcherMetadataMap)
	end)
	if success and type(result) == "table" and isStringKeyed(result) then -- inferred equivalent call
		return result
	end
	return nil
end

local function writeMetadataMap(metadataMap) -- 2 equivalent calls inferred from this helper
	pcall(function()
		AppStorageUtilities.setAccountSwitcherMetadataMap(
			next(metadataMap) == nil and "" or HttpService:JSONEncode(metadataMap)
		)
		AppStorageUtilities.flush()
	end)
end

local function queue(provider: string)
	local metadataMap = readMetadataMap() -- inferred equivalent call
	if metadataMap == nil then
		return
	end
	metadataMap.PendingSsoLinkedToast = { provider = provider, queuedAt = os.time() }
	writeMetadataMap(metadataMap) -- inferred equivalent call
end

local function clear() -- 1 equivalent call inferred from this helper
	local metadataMap = readMetadataMap() -- inferred equivalent call
	if metadataMap == nil or metadataMap.PendingSsoLinkedToast == nil then
		return
	end
	metadataMap.PendingSsoLinkedToast = nil
	writeMetadataMap(metadataMap) -- inferred equivalent call
end

local function toFreshProvider(pendingSsoLinkedToast) -- 1 equivalent call inferred from this helper
	if type(pendingSsoLinkedToast) ~= "table" then
		return nil
	end
	local provider = pendingSsoLinkedToast.provider
	local queuedAt = pendingSsoLinkedToast.queuedAt
	if type(provider) ~= "string" or not providerSet[provider] or type(queuedAt) ~= "number" then
		return nil
	end
	local elapsed = os.time() - queuedAt
	if elapsed < 0 or elapsed > 600 then
		return nil
	end
	return provider
end

local function consume()
	local metadataMap = readMetadataMap() -- inferred equivalent call
	local pendingSsoLinkedToast = if metadataMap then metadataMap.PendingSsoLinkedToast else nil
	if pendingSsoLinkedToast == nil then
		return nil
	end
	clear() -- inferred equivalent call
	return toFreshProvider(pendingSsoLinkedToast) -- inferred equivalent call
end

return {
	queue = queue,
	clear = clear,
	consume = consume,
}