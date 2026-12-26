local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local DateTime = require(parent.Time).DateTime
local getConversationTimestamp = require(AppChat.Utils.getConversationTimestamp)

local function computeTimestamp(p: number?)
	if p == nil then
		return ""
	end
	return getConversationTimestamp(DateTime.fromUnixTimestamp(p))
end

local function useRelativeTimestampBinding(p: number?)
	local state, setState = React.useBinding(computeTimestamp(p))

	React.useEffect(function()
		setState(computeTimestamp(p))

		if p == nil then
			return function() end
		end

		local flag = false

		local function scheduleUpdate() -- 1 equivalent call inferred from this helper
			task.delay(30, function()
				if flag then
					return
				end
				setState(computeTimestamp(p))
				scheduleUpdate()
			end)
		end
		scheduleUpdate() -- inferred equivalent call

		return function()
			flag = true
		end
	end, { p })

	return state
end

return useRelativeTimestampBinding