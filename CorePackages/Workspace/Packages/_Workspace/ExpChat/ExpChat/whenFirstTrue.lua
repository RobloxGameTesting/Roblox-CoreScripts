local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)

local function whenFirstTrue(callback, callback2)
	local done = false
	return Signals.createEffect(function(p)
		if done or not callback(p) then
			return
		end

		done = true
		callback2()
	end)
end

return whenFirstTrue