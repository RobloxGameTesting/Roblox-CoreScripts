local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local React = require(parent.React)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)

local function useSecondsLeft(object, seconds: number?)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not object or not seconds or seconds <= 0 then
			setState(nil)
			return nil
		end

		local timeDifference = os.clock() + seconds - object:GetSessionElapsedTime()
		local thread
		local function tick() -- 1 equivalent call inferred from this helper
			local timeLeft = timeDifference - os.clock()
			local roundedTimeLeft = math.max(0, math.ceil(timeLeft))
			setState(roundedTimeLeft)
			thread = if roundedTimeLeft > 0 then task.delay(timeLeft - (roundedTimeLeft - 1), tick) else nil
		end
		tick() -- inferred equivalent call
		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { object, seconds })

	return state
end

return useSecondsLeft