local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

local useScreenSize = require(MomentsCommon.Hooks.useScreenSize)

local FormFactor = require(MomentsCommon.Enums.FormFactor)

local function useFormFactor()
	local screenSize = useScreenSize()

	local result = React.useMemo(function()
		if screenSize.X < 600 then
			return FormFactor.MobilePortrait
		elseif screenSize.Y < 480 then
			return FormFactor.MobileLandscape
		end
		return FormFactor.Wide
	end, { screenSize })

	return result
end

return useFormFactor