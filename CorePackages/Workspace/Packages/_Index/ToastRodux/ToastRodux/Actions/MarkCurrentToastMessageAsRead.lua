local ToastRodux = script:FindFirstAncestor("ToastRodux")
local parent = ToastRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function()
	return {}
end)