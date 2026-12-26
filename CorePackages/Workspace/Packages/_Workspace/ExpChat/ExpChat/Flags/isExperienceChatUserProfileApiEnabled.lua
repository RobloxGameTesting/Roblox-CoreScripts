local AppStorageService = game:GetService("AppStorageService")

game:DefineFastInt("ExperienceChatUserProfileApiRollout_v1", 0)
game:DefineFastFlag("ExperienceChatUserProfileApiEnabledForAll_v1", false)

local function fn(p) -- 2 equivalent calls inferred from this helper
	local v = AppStorageService
	if p then
		v = p
	end
	local appInstallationId = v:GetItem("AppInstallationId")

	local typeName = typeof(appInstallationId)

	if typeName == "number" then
		return appInstallationId
	end

	if typeName == "string" then
		if string.len(appInstallationId) <= 0 then
			return nil
		end

		return tonumber(string.sub(appInstallationId, -2))
	end

	return nil
end

local function fn2(callback, p): boolean -- 1 equivalent call inferred from this helper
	local result = callback()
	local result2 = fn(p) -- inferred equivalent call
	if result2 == nil then
		return result >= 100
	end

	local v = result2 % 100 + 1
	return result >= v
end

local function _(callback, p)
	local result = fn2(callback, p) -- inferred equivalent call
	return function()
		return result
	end
end

local function fn3() -- 1 equivalent call inferred from this helper
	return game:GetFastInt("ExperienceChatUserProfileApiRollout_v1")
end

local function fn4() -- 1 equivalent call inferred from this helper
	return game:GetFastFlag("ExperienceChatUserProfileApiEnabledForAll_v1")
end

local result = fn3() -- inferred equivalent call
local result2 = fn() -- inferred equivalent call
local v = if result2 == nil then result >= 100 else result >= result2 % 100 + 1

local function fn5(): boolean
	return v
end

return function()
	return fn4() or fn5() -- inferred equivalent call
end