local SharedSink = {}
SharedSink.__index = SharedSink

function SharedSink.new(log)
	local self = {
		log = log,
		lastContext = nil,
	}
	setmetatable(self, SharedSink)
	return self
end

function SharedSink:newSink(maxLevel)
	return {
		maxLevel = maxLevel,
		log = function(p, p2, lastContext)
			if lastContext ~= self.lastContext then
				self.lastContext = lastContext
				self.log(p, p2, lastContext)
			end
		end,
	}
end

return SharedSink