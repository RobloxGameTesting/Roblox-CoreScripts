local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local SharedFlags = script:FindFirstAncestor("SharedFlags")
local parent = SharedFlags.Parent
local Utils = require(parent.AppCommonLib).Utils
local AppStorageJsonCacheUtils = Utils.AppStorageJsonCacheUtils

local GetFFlagEnableAppStorageJsonCacheInABTest = require(script.Parent.GetFFlagEnableAppStorageJsonCacheInABTest)

local defineFastString = game:DefineFastString("ExperienceReactDeferredScheduler_LayerName", "UIEcosystem.User")

return function()
	if GetFFlagEnableAppStorageJsonCacheInABTest() then
		local cachedJson = AppStorageJsonCacheUtils.default:getCachedJsonForKey("ExperimentCache")
		if cachedJson then
			return cachedJson[defineFastString]
		end
	else
		local success, result = pcall(function()
			return AppStorageService:GetItem("ExperimentCache")
		end)
		if success then
			local success2, result2 = pcall(function()
				return HttpService:JSONDecode(result)
			end)

			if success2 and result2 then
				return result2[defineFastString]
			end
		end
	end
	return nil
end