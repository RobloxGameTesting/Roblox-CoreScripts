local findLocalTextSource = require(script.Parent.findLocalTextSource)

local function isLocalUserInTextChannel(p, userId: string): boolean
	return findLocalTextSource(p, userId) ~= nil
end

return isLocalUserInTextChannel