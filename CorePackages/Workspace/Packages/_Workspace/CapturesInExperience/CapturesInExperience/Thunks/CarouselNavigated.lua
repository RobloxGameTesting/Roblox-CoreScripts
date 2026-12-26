local Package = script.Parent.Parent

local CarouselIndexSelected = require(Package.Actions.CarouselIndexSelected)
local Constants = require(Package.Constants)

return function(p)
	return function(object)
		local captures = object:getState()[Constants.RoduxKey].Captures
		local selectedCaptureIndex = object:getState()[Constants.RoduxKey].Carousel.SelectedCaptureIndex

		local sign = if p == Constants.CarouselDirection.Left then -1 else 1
		local clamped = math.clamp(selectedCaptureIndex + sign, 1, #captures)
		object:dispatch(CarouselIndexSelected(clamped))
	end
end