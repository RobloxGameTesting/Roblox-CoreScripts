local v

local PendingActivationOnFocus = {}

function PendingActivationOnFocus.get()
	return v
end

function PendingActivationOnFocus.set(value)
	v = value
end

function PendingActivationOnFocus.cancel()
	local v2 = v
	if v2 == nil then
		return
	end
	v = nil
	pcall(task.cancel, v2.thread)
end

function PendingActivationOnFocus.flush()
	local v2 = v
	if v2 == nil then
		return nil
	end
	PendingActivationOnFocus.cancel()
	return v2.activate()
end

return PendingActivationOnFocus