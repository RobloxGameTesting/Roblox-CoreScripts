local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)
local Rodux = dependencies.Rodux

local function mockStore(a, b)
	local v = b or function(p)
		return p
	end
	return Rodux.Store.new(v, a or {}, { Rodux.thunkMiddleware })
end

return mockStore