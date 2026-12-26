local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local React = require(RealtimeDelivery.Parent.React)

local TopicEventReceiver = require(script.Parent.TopicEventReceiver)
local TopicRealtimeContext = require(script.Parent.TopicRealtimeContext)

local function useTopicNotification(p: string?, current, p2)
	local topicRealtime = React.useContext(TopicRealtimeContext)
	local ref = React.useRef(current)
	local onError = if p2 then p2.onError else nil
	local ref2 = React.useRef(onError)
	local ref3 = React.useRef(nil)

	React.useEffect(function()
		ref.current = current
	end, { current })

	React.useEffect(function()
		ref2.current = onError
	end, { onError or false })

	React.useEffect(function()
		local current = ref3.current
		if p then
			ref3.current = topicRealtime:observeTopic(p, function(p)
				ref.current(p)
			end, {
				onError = function(message)
					local current = ref2.current
					if current then
						current(message)
					end
				end,
			})
		else
			ref3.current = nil
		end

		if current then
			current:disconnect()
		end
	end, { p or false, topicRealtime })

	React.useEffect(function()
		return function()
			local current = ref3.current
			ref3.current = nil
			if current then
				current:disconnect()
			end
		end
	end, {})
end

return useTopicNotification