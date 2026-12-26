local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)

local function useHasPresentedFrame(p, flag: boolean?)
	local state, setState = React.useState(false)
	React.useEffect(function()
		if not flag or p == nil then
			return
		end
		setState(false)
		local flag2 = false
		local effect
		effect = Signals.createEffect(function(p2)
			if p.getPosition(p2) > 0 and not flag2 then
				flag2 = true
				setState(true)

				task.defer(function()
					if effect ~= nil then
						effect()
					end
				end)
			end
		end)
		return function()
			flag2 = true
			if effect ~= nil then
				effect()
			end
		end
	end, { p, flag })
	return state
end

return useHasPresentedFrame