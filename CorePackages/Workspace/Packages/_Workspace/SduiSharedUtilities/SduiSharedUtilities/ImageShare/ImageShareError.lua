local reason = table.freeze({
	Cancelled = "Cancelled",
	AlreadyInProgress = "AlreadyInProgress",
	NoHost = "NoHost",
	RenderTimeout = "RenderTimeout",
	CaptureError = "CaptureError",
})

local class = {
	__tostring = function(self)
		return self.message
	end,
}

local function new(reason: string, message: string)
	return setmetatable({ reason = reason, message = message }, class)
end

local function getReason(p)
	if typeof(p) == "table" then
		local reason2 = p.reason
		if
			reason2 == "Cancelled"
			or reason2 == "AlreadyInProgress"
			or reason2 == "NoHost"
			or reason2 == "RenderTimeout"
			or reason2 == "CaptureError"
		then
			return reason2
		end
	end

	return reason.CaptureError
end

return {
	Reason = reason,
	new = new,
	getReason = getReason,
}