local Players = game:GetService("Players")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local FIntShopFetchOnGameJoinFallbackDelayMs = require(InExperienceShop.Flags.FIntShopFetchOnGameJoinFallbackDelayMs)
local scheduleFallback = require(script.Parent.scheduleFallback)
local ShopDebugLogger = require(script.Parent.ShopDebugLogger)

local v = FIntShopFetchOnGameJoinFallbackDelayMs / 1000

local function whenJoinSettles(callback)
	local done = false
	local function fire(p: string) -- 3 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		ShopDebugLogger.logLazy(function()
			return "whenJoinSettles: settled path=" .. p
		end)
		callback(p)
	end

	task.spawn(function()
		xpcall(function()
			while not Players.LocalPlayer do
				Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
				if done then
					return
				end
			end

			local localPlayer = Players.LocalPlayer
			assert(localPlayer ~= nil, "LocalPlayer must be non-nil after the wait loop")

			if localPlayer.Character and localPlayer:HasAppearanceLoaded() then
				fire("primary") -- inferred equivalent call
			else
				if done then
					return
				end
				localPlayer.CharacterAppearanceLoaded:Once(function()
					fire("primary") -- inferred equivalent call
				end)
			end
		end, function(err)
			warn("[InExperienceShop] whenJoinSettles path 1 errored: " .. tostring(err))
		end)
	end)

	ShopDebugLogger.logLazy(function()
		return "whenJoinSettles: scheduled fallback delaySeconds=" .. v
	end)
	scheduleFallback(v, function()
		fire("fallback") -- inferred equivalent call
	end)
end

return whenJoinSettles