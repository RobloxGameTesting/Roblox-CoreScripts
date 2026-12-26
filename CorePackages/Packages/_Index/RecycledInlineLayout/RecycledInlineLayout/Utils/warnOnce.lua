local messageSet = {}

local function warnOnce(message: string)
	if not messageSet[message] then
		messageSet[message] = true
		warn(message)
	end
end

return warnOnce