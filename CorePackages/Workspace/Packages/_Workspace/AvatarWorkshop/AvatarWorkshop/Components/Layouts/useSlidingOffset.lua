local TweenService = game:GetService("TweenService")

local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local usePreferences = Foundation.Hooks.usePreferences

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function useSlidingOffset(p, yOffset: number, current: boolean)
	local reducedMotion = usePreferences().reducedMotion
	local ref = React.useRef(current)

	React.useEffect(function()
		local current2 = p.current
		if current2 == nil then
			return
		end

		local udim = UDim2.fromOffset(0, yOffset)
		local flag = ref.current ~= current and not reducedMotion
		ref.current = current
		if not flag then
			current2.Position = udim
			return
		end

		local tween = TweenService:Create(current2, tweenInfo, { Position = udim })
		tween:Play()

		return function()
			tween:Cancel()
		end
	end, { p, yOffset, current, reducedMotion })
end

return useSlidingOffset