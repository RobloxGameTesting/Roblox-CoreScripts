local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local ExperienceService = require(parent.ExperienceService).ExperienceService
local React = require(parent.React)

local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)
local sendrPostOutcomeToast = require(script.Parent.sendrPostOutcomeToast)

local function PostOutcomeToastEventReceiver()
	local ref = React.useRef(false)
	ref.current = useMomentsTabIsVisible()

	React.useEffect(function()
		local flag = false
		local connection = ExperienceService:RegisterForExperienceJoin(function()
			flag = true
		end)
		local connection2 = ExperienceService:RegisterForExperienceLeave(function()
			flag = false
		end)

		local fn = sendrPostOutcomeToast.listen(function(data)
			local handlePostOutcomeToast = require(script.Parent.handlePostOutcomeToast)
			handlePostOutcomeToast(data, function(): string?
				if flag then
					return "in_experience"
				elseif not ref.current then
					return "off_tab"
				end
				return nil
			end)
		end)

		return function()
			fn()
			if connection then
				connection:Disconnect()
			end
			if connection2 then
				connection2:Disconnect()
			end
		end
	end, {})

	return nil
end

return PostOutcomeToastEventReceiver