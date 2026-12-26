local Package = script.Parent.Parent

local UpdateSelectedCaptures = require(Package.Actions.UpdateSelectedCaptures)
local getUpdatedSelectedCapturesArray = require(Package.Utils.getUpdatedSelectedCapturesArray)

local Constants = require(Package.Constants)
local Types = require(Package.Types)

return function(p)
	return function(object)
		local selectedCaptures = object:getState()[Constants.RoduxKey].CaptureManager.SelectedCaptures
		object:dispatch(UpdateSelectedCaptures(getUpdatedSelectedCapturesArray(selectedCaptures, p)))
	end
end