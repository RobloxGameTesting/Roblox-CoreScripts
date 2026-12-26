local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Promise = require(parent3.Promise)

local function isPromise(p)
	return Promise.is(p)
end

return { isPromise = isPromise }