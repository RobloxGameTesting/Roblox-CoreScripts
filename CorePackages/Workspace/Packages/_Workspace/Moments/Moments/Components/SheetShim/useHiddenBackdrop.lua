local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local getSheetStructure = require(script.Parent.getSheetStructure)

local function useHiddenBackdrop(p, flag: boolean)
	React.useLayoutEffect(function()
		local backdrop = if p ~= nil and flag then p.backdrop else nil
		if backdrop == nil then
			return nil
		end

		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new(1)
		uiGradient.Parent = backdrop
		return function()
			uiGradient:Destroy()
		end
	end, { p, flag })
end

return useHiddenBackdrop