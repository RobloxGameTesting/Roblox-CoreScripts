local StarterGui = game:GetService("StarterGui")
local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")
local parent = InExperienceTopBar.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, fn = createSignal(true)

	StarterGui:RegisterSetCore("TopbarEnabled", function(p)
		if type(p) == "boolean" then
			fn(p)
		else
			error("SetCore TopbarEnabled argument must be a boolean", 2)
		end
	end)

	StarterGui:RegisterGetCore("TopbarEnabled", function()
		return signal(false)
	end)

	return { getTopBarCoreGuiEnabled = signal }
end