local Package = script.Parent.Parent

local SetWindowState = require(Package.Actions.SetWindowState)
local WindowState = require(Package.Enums.WindowState)
local Thunk = require(Package.Thunk)

local function hideWindow()
	return Thunk.new(script.Name, {}, function(object, _)
		return object:dispatch(SetWindowState(WindowState.Hidden))
	end)
end

return hideWindow