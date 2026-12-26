local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local AppStorageJsonCacheUtils = {}

AppStorageJsonCacheUtils.__index = AppStorageJsonCacheUtils

function AppStorageJsonCacheUtils.new(appStorageService)
	local self = {
		_appStorageService = appStorageService or AppStorageService,
		_httpService = HttpService,
		_jsonDecodeCache = {},
	}
	setmetatable(self, AppStorageJsonCacheUtils)
	return self
end

function AppStorageJsonCacheUtils:getCachedJsonForKey(key: string, flag: boolean?)
	local v

	if self._jsonDecodeCache[key] == nil or flag then
		v = self:decodeInternal(key)
		self._jsonDecodeCache[key] = v
	else
		v = self._jsonDecodeCache[key]
	end
	return v.result
end

function AppStorageJsonCacheUtils:decodeInternal(key: string)
	local success, result = pcall(function()
		return self._appStorageService:GetItem(key)
	end)
	if not success then
		return { result = nil }
	end

	local success2, result2 = pcall(function()
		return self._httpService:JSONDecode(result)
	end)

	if not success2 then
		return { result = nil }
	end

	return { result = result2 }
end

AppStorageJsonCacheUtils.default = AppStorageJsonCacheUtils.new(nil)
return AppStorageJsonCacheUtils