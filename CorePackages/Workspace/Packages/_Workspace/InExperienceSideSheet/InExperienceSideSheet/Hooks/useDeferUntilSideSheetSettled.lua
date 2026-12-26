local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)

local getSideSheetAnimationDuration = require(InExperienceSideSheet.Utils.getSideSheetAnimationDuration)

return function(flag: boolean, current: boolean)
	local ref = React.useRef(nil)
	if not flag then
		ref.current = nil
	elseif ref.current == nil then
		ref.current = current
	end
	local current2 = ref.current == true

	local state, setState = React.useState(false)

	React.useEffect(function()
		if not flag then
			setState(false)
			return nil
		end
		if state or not current2 then
			return nil
		end

		local flag2 = false
		task.delay(getSideSheetAnimationDuration(), function()
			if not flag2 then
				setState(true)
			end
		end)
		return function()
			flag2 = true
		end
	end, { flag, current2, state })

	return not flag or state or not current2
end