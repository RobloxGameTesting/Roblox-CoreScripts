local Package = script.Parent.Parent

local CarouselIndexSelected = require(Package.Actions.CarouselIndexSelected)
local Constants = require(Package.Constants)

return function(value: number)
	return function(object)
		local captures = object:getState()[Constants.RoduxKey].Captures

		local clamped = math.clamp(value, 1, #captures)
		object:dispatch(CarouselIndexSelected(clamped))
	end
end