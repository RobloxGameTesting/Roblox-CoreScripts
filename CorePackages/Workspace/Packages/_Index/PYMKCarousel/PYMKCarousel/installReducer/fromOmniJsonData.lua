local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)
local Result = dependencies.Result

return function(p)
	return Result.success(p)
end