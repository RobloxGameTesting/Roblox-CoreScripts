local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local GoodSignal = require(parent.GoodSignal)

local useEventConnection = require(script.Parent.useEventConnection)

local function EventConnection(p)
	useEventConnection(p.event, p.callback, { p.event, p.callback })
end

return EventConnection