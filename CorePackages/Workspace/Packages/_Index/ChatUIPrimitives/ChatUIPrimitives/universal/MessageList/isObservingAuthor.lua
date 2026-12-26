local Types = require(script.Parent.Parent.Types)

local function isObservingAuthor(p, userId: string?): boolean
	if p == nil or userId == nil then
		return false
	end
	return p.userId == userId
end

return isObservingAuthor