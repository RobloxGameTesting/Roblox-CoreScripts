local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local FreeTrialChipHostView = require(script.Parent.FreeTrialChipHostView)
local useFreeTrialChipHostViewModel = require(script.Parent.useFreeTrialChipHostViewModel)

local function FreeTrialChipHost(p)
	local freeTrialChipHostViewModel = useFreeTrialChipHostViewModel(p)
	if freeTrialChipHostViewModel == nil then
		return nil
	end

	return (React.createElement(FreeTrialChipHostView, freeTrialChipHostViewModel))
end

return FreeTrialChipHost