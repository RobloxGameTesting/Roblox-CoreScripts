local AppStorageService = game:GetService("AppStorageService")

local __DEV__ = _G.__DEV__ or false

local options = {}

local function _resetMemStorageForTesting(options2)
	options = options2 or {}
end

local function getItem(key: string, flag: boolean?)
	if __DEV__ or flag then
		return options[key] or ""
	end

	local success, result = pcall(function()
		return AppStorageService:GetItem(key)
	end)
	if success then
		return result
	end

	return options[key] or ""
end

local function setItem(key: string, option: string, flag: boolean?)
	if __DEV__ or flag then
		options[key] = option
		return
	end

	local success = pcall(function()
		AppStorageService:SetItem(key, option)
	end)
	if not success then
		options[key] = option
	end
end

local function flush()
	pcall(function()
		AppStorageService:Flush()
	end)
end

return {
	getItem = getItem,
	setItem = setItem,
	flush = flush,
	_resetMemStorageForTesting = _resetMemStorageForTesting,
}