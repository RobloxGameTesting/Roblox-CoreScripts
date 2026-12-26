local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)

local getRemainingTime = require(script.Parent.getRemainingTime)

local byUnit = {
	days = 86400,
	hours = 3600,
	minutes = 60,
	seconds = 1,
}

local function getNextTickInterval(remainingTime): number -- 1 equivalent call inferred from this helper
	local entry = byUnit[remainingTime.unit]
	local v = remainingTime.secondsRemaining - remainingTime.value * entry + 1
	return math.max(v, 0.05)
end

local function useRemainingTime(p: string?)
	local state, setState = React.useState(function()
		return getRemainingTime(p)
	end)

	React.useEffect(function()
		if not p then
			setState(nil)
			return
		end

		local flag = false
		local thread

		local function tick() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			local remainingTime = getRemainingTime(p)
			setState(remainingTime)
			if not remainingTime or remainingTime.value < 0 then
				return
			end
			thread = task.delay(getNextTickInterval(remainingTime), tick) -- inferred equivalent call
		end
		tick() -- inferred equivalent call

		return function()
			flag = true
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end
	end, { p })

	return state
end

return useRemainingTime