local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)

local function useProgressiveRowCap(p: number, p2: number?, value: number?, p3: number?): (number, boolean)
	local flag = p2 ~= nil
	local clamped = math.max(1, value or 1)

	local state, setState = React.useState(function(): number
		if not flag then
			return p
		end
		return math.min(math.max(0, p2), p)
	end)

	local v = if flag then math.min(state, p) else p
	local v2 = flag and v < p

	React.useEffect(function()
		if not v2 then
			return nil
		end
		local flag
		local function advance()
			if flag then
				return
			end
			setState(function(x: number)
				return x + clamped
			end)
		end

		if p3 and p3 > 0 then
			task.delay(p3 / 1000, advance)
		else
			task.defer(advance)
		end

		return function()
			flag = true
		end
	end, { v2, clamped, state, p3 })

	return v, v2
end

return useProgressiveRowCap