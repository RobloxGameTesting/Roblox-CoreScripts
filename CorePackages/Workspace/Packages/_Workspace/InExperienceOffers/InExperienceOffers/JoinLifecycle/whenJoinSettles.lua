local Players = game:GetService("Players")

local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local FIntOffersPrefetchOnGameJoinFallbackDelayMs = require(InExperienceOffers.Flags.FIntOffersPrefetchOnGameJoinFallbackDelayMs)
local scheduleFallback = require(script.Parent.scheduleFallback)
local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)

local v = FIntOffersPrefetchOnGameJoinFallbackDelayMs / 1000

local function whenJoinSettles(callback)
	local done = false
	local function fire(p: string) -- 3 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		OffersDebugLogger.logLazy(function()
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
			warn("[InExperienceOffers] whenJoinSettles path 1 errored: " .. tostring(err))
		end)
	end)

	OffersDebugLogger.logLazy(function()
		return "whenJoinSettles: scheduled fallback delaySeconds=" .. v
	end)
	scheduleFallback(v, function()
		fire("fallback") -- inferred equivalent call
	end)
end

return whenJoinSettles