local ExpChat = script:FindFirstAncestor("ExpChat")
local DispatchBindableEvent = require(ExpChat.DispatchBindableEvent)

local BindableEventQueue = { queue = {} }

function BindableEventQueue:add(p)
	self.queue[#self.queue + 1] = p
end

function BindableEventQueue:flush()
	if #self.queue then
		for _, v in pairs(self.queue) do
			DispatchBindableEvent:Fire(v)
		end
	end
end

return BindableEventQueue