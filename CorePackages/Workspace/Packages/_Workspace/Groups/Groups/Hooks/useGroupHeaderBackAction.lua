local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local v = Enum.ContextActionPriority.High.Value + 1

local function useGroupHeaderBackAction(p: string, flag: boolean, callback, p2)
	local ref = React.useRef(nil)
	React.useEffect(function()
		if not flag then
			return nil
		end
		ContextActionService:BindCoreActionAtPriority(
			p,
			function(_, userInputState)
				if userInputState == Enum.UserInputState.End then
					local selectedCoreObject = GuiService.SelectedCoreObject
					local current = ref.current
					if
						selectedCoreObject == nil
						or current ~= nil
							and (selectedCoreObject == current or selectedCoreObject:IsDescendantOf(current))
					then
						callback()
					end
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			v,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Escape
		)
		return function()
			ContextActionService:UnbindCoreAction(p)
		end
	end, { p, flag, callback })
	return ReactUtils.useComposedRef(ref, p2)
end

return useGroupHeaderBackAction