local HttpClient = script:FindFirstAncestor("HttpClient")
local parent = HttpClient.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local types = require(script.Parent.types)

local effects = {}

local function asPromise(p)
	local key = {}
	return Promise.new(function(resolve, reject, onCancel)
		local flag = false
		local done = false

		local function cleanupEffect() -- 2 equivalent calls inferred from this helper
			if done then
				return
			end
			done = true
			local effect = effects[key]
			effects[key] = nil
			if effect ~= nil then
				effect()
			end

			p.dispose()
		end

		local function settle(data)
			if flag then
				return
			end
			flag = true
			cleanupEffect() -- inferred equivalent call
			if data.status == "succeeded" then
				resolve(data.result)
			else
				reject({ responseCode = data.errorCode, errorMessage = data.error, response = data.response })
			end
		end

		local state = p.state(false)
		if state.status ~= "pending" then
			settle(state)
			return
		end

		local effect = Signals.createEffect(function(p2)
			local state = p.state(p2)
			if state.status == "pending" then
				return
			end
			settle(state)
		end)
		if done then
			effect()
		else
			effects[key] = effect
		end

		onCancel(function()
			if flag then
				return
			end
			flag = true
			cleanupEffect() -- inferred equivalent call
		end)
	end)
end

return asPromise