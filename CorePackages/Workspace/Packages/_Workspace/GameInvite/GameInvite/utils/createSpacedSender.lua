local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Promise = require(parent.Promise)

return function(options)
	local v = 0

	local function send(callback)
		return Promise.new(function(resolve, reject)
			local now = options.now()
			local max = math.max(now, v)
			v = max + options.minIntervalSeconds

			local function dispatch() -- 1 equivalent call inferred from this helper
				Promise.try(callback):andThen(resolve, reject)
			end

			local timeLeft = max - now
			if timeLeft <= 0 then
				dispatch() -- inferred equivalent call
			else
				options.delay(timeLeft, dispatch)
			end
		end)
	end

	return {
		send = send,
		options = options,
	}
end