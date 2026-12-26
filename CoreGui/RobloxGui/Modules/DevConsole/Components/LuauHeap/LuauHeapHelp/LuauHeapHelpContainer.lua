local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)

local LuauHeapHelpView = require(script.Parent.LuauHeapHelpView)
local useLuauHeapHelpViewModel = require(script.Parent.useLuauHeapHelpViewModel)

local function LuauHeapHelpContainer(p)
	local luauHeapHelpViewModel = useLuauHeapHelpViewModel(p)
	return React.createElement(LuauHeapHelpView, luauHeapHelpViewModel)
end

return LuauHeapHelpContainer