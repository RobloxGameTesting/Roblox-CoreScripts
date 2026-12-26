local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DateTime = require(parent.Time).DateTime
local getConversationTimestamp = require(AppChat.Utils.getConversationTimestamp)

local function computeTimestamp(p: number?)
	if p == nil then
		return ""
	end
	return getConversationTimestamp(DateTime.fromUnixTimestamp(p))
end

local function useRelativeTimestampSignalBinding(callback, callback2)
	local result = React.useState(function()
		local signal, setSignal = Signals.createSignal(0)
		return {
			signal = signal,
			setSignal = setSignal,
		}
	end)

	React.useEffect(function()
		local flag = false
		local signal = 0

		local function scheduleUpdate() -- 1 equivalent call inferred from this helper
			task.delay(30, function()
				if flag then
					return
				end
				signal += 1
				result.setSignal(signal)
				scheduleUpdate()
			end)
		end
		scheduleUpdate() -- inferred equivalent call

		return function()
			flag = true
		end
	end, { result })

	local callback3 = React.useCallback(function(p, p2)
		result.signal(p2)
		return computeTimestamp(callback2(p, p2))
	end, { result, callback2 })

	return SignalsReact.useSignalBinding(function(p)
		return callback3(callback(p), p)
	end)
end

return useRelativeTimestampSignalBinding