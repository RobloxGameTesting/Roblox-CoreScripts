local CrossExperience = script:FindFirstAncestor("CrossExperience")

local Types = require(CrossExperience.Types)

local Logger = require(CrossExperience.Logger)

local EventQueue = {}
EventQueue.__index = EventQueue

local function getFirstKeyInTable(items)
	local v
	if items then
		for k, _ in pairs(items) do
			return k
		end
	end
	return v
end

function EventQueue.new(requiresEventsInOrder: boolean)
	local self = {
		queues = {},
		requiresEventsInOrder = requiresEventsInOrder,
	}
	setmetatable(self, EventQueue)
	return self
end

function EventQueue:processNextEvent(origin: string, event)
	local queue = self.queues[origin]
	if not queue then
		Logger:error("EventQueue: queue not found for origin {} abort processing", origin)
		return
	elseif queue.nextSequenceNumber == nil then
		local events = queue.events
		local nextSequenceNumber
		if events then
			for k, _ in pairs(events) do
				nextSequenceNumber = k
				break
			end
		end

		if nextSequenceNumber ~= nil then
			Logger:info("EventQueue: sequence for {} at {}", origin, nextSequenceNumber)
			queue.nextSequenceNumber = nextSequenceNumber
		end
	end

	local event2 = queue.events[queue.nextSequenceNumber]
	if event2 then
		Logger:info("EventQueue: processing event {} seq {}", event2.event.NOTIFY, event2.params._seq)
		if not event then
			Logger:info(
				"EventQueue: event originally delayed {} seq {} ",
				event2.event.NOTIFY,
				event2.params._seq
			)
		end
		event2.callback(event2.params)
		queue.events[queue.nextSequenceNumber] = nil
		queue.nextSequenceNumber += 1
		self:processNextEvent(origin)
	elseif event then
		Logger:info(
			"EventQueue: delaying processing event {} seq {} expecting {}",
			event.event.NOTIFY,
			event.params._seq,
			queue.nextSequenceNumber
		)
	end
end

function EventQueue:reset()
	self.queues = {}
end

function EventQueue:process(event, params, callback)
	if not params then
		Logger:error("EventQueue: invalid event {} params missing", event.NOTIFY)
		return
	end

	local origin = params._origin
	local seq = params._seq

	if not origin or not seq or not self.requiresEventsInOrder then
		Logger:info("EventQueue: event {} processing immediately", event.NOTIFY)
		if callback then
			callback(params)
		end
		return
	end

	if not self.queues[origin] then
		Logger:info("EventQueue: initiating queue {}", origin)
		self.queues[origin] = {
			nextSequenceNumber = nil,
			events = {},
		}
	end

	Logger:info(
		"EventQueue: new event {} seq {} current seq {}",
		event.NOTIFY,
		seq,
		self.queues[origin].nextSequenceNumber
	)

	local event2 = {
		event = event,
		params = params,
		callback = callback,
	}
	self.queues[origin].events[seq] = event2
	self:processNextEvent(origin, event2)
end

return EventQueue