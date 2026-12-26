local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local NotInterestedSheetView = require(script.Parent.NotInterestedSheetView)
local useNotInterestedSheetViewModel = require(script.Parent.useNotInterestedSheetViewModel)

local function NotInterestedSheetContainer(p)
	local notInterestedSheetViewModel = useNotInterestedSheetViewModel(p)
	if notInterestedSheetViewModel ~= nil then
		return (React.createElement(NotInterestedSheetView, notInterestedSheetViewModel))
	end
	return nil
end

return React.memo(NotInterestedSheetContainer)