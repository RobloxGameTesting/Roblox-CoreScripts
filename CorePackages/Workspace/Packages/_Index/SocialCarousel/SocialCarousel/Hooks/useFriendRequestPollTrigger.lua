local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)

local defineFastInt = game:DefineFastInt("SocialCarouselFriendRequestPresencePollInterval", 60)

local clamped = math.max(defineFastInt, 1)

local function useFriendRequestPollTrigger(callback, callback2, event, event2)
	local ref = React.useRef(nil)
	local callback3 = React.useCallback(function()
		ref.current = os.clock()
		callback2()
	end, { callback2 })

	local callback4 = React.useCallback(function()
		if not callback() then
			return
		end
		local current = ref.current
		if current and os.clock() - current < clamped then
			return
		end
		callback3()
	end, { callback, callback3 })

	React.useEffect(function()
		callback4()

		local thread
		local function schedulePoll()
			local current = ref.current
			local v = if current then clamped - (os.clock() - current) else 0
			thread = task.delay(if v > 0 then v else clamped, function()
				callback4()
				schedulePoll()
			end)
		end
		schedulePoll()

		return function()
			task.cancel(thread)
		end
	end, { callback4 })

	React.useEffect(function()
		local function onRefreshRequested()
			if callback() then
				callback3()
			end
		end

		local connection = if event then event:connect(onRefreshRequested) else nil

		local connection2 = if event2 then event2:connect(callback4) else nil

		return function()
			if connection then
				connection:disconnect()
			end
			if connection2 then
				connection2:disconnect()
			end
		end
	end, { callback, callback3, callback4, event, event2 })
end

return useFriendRequestPollTrigger