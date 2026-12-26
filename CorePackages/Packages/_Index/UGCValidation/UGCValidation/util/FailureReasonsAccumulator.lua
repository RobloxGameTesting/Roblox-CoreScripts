local FailureReasonsAccumulator = {}
FailureReasonsAccumulator.__index = FailureReasonsAccumulator

function FailureReasonsAccumulator.new()
	local self = {
		passed = true,
		reasons = {},
	}
	return setmetatable(self, FailureReasonsAccumulator)
end

function FailureReasonsAccumulator:updateReasons(flag: boolean, list)
	if flag then
		return
	end

	table.insert(self.reasons, table.concat(list, "\n"))
	self.passed = false
end

function FailureReasonsAccumulator:getFinalResults()
	if self.passed then
		return true
	end
	return false, self.reasons
end

return FailureReasonsAccumulator