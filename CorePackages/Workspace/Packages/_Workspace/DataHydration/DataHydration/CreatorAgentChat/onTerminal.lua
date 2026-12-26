local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local createEffect = Signals.createEffect

local types = require(script.Parent.types)

local effects = {}

local function onTerminal(callback, callback2, callback3)
	local key = {}
	local done = false
	local done2 = false

	local function cleanupEffect() -- 1 equivalent call inferred from this helper
		if done2 then
			return
		end
		done2 = true
		local effect = effects[key]
		effects[key] = nil
		if effect ~= nil then
			effect()
		end
	end

	local function settle(data) -- 2 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		cleanupEffect() -- inferred equivalent call
		if data.status == "succeeded" and callback2 then
			callback2(data.result)
		elseif data.status == "failed" and callback3 then
			callback3(data.error or "request failed", data.errorCode)
		end
	end

	local data = callback(false)
	if data.status ~= "pending" then
		settle(data) -- inferred equivalent call
		return
	end

	local effect = createEffect(function(p)
		local data = callback(p)
		if data.status == "pending" then
			return
		end
		settle(data) -- inferred equivalent call
	end)
	if done2 then
		effect()
	else
		effects[key] = effect
	end
end

return onTerminal