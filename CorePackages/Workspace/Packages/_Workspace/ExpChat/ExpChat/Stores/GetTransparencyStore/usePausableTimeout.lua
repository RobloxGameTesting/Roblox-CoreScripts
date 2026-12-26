local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local function usePausableTimeout(flag: boolean, seconds: number, callback)
	local ref = React.useRef(0)
	React.useEffect(function()
		if seconds <= 0 or not flag then
			return nil
		end
		local startTime = os.clock()
		local duration = math.max(0, seconds - ref.current)
		local thread = task.delay(duration, callback)
		return function()
			ref.current += os.clock() - startTime
			pcall(task.cancel, thread)
		end
	end, { flag, seconds, callback })
end

return usePausableTimeout