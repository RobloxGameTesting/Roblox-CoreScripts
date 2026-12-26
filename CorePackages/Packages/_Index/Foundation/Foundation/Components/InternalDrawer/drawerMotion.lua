local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Otter = require(parent.Otter)
local React = require(parent.React)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function useDrag()
	local result = React.useState(function()
		local binding, setDrag = React.createBinding(nil)
		return { drag = binding, setDrag = setDrag }
	end)
	return result.drag, result.setDrag
end

local function hold(data)
	data.setPanelGoal(Otter.instant(data.panelProgress:getValue()))
	data.setBackdropGoal(Otter.instant(data.backdropTransparency:getValue()))
end

local function animate(data, flag: boolean, value, flag2: boolean)
	local value2 = data.drag:getValue()
	local startingValue = if value2 ~= nil then 1 - value2 else nil

	if flag2 then
		data.setPanelGoal(Otter.instant(if flag then 1 else 0))
		data.setBackdropGoal(Otter.instant(if flag then 0 else 1))
	elseif flag then
		data.setPanelGoal(Otter.ease(1, {
			easingStyle = value.Ease.StandardOut,
			duration = value.Time.Time_300,
			startingValue = value2,
		}))
		data.setBackdropGoal(Otter.ease(0, {
			duration = value.Time.Time_100,
			startingValue = startingValue,
		}))
	else
		data.setPanelGoal(Otter.ease(0, {
			easingStyle = value.Ease.StandardIn,
			duration = value.Time.Time_100,
			startingValue = value2,
		}))
		data.setBackdropGoal(Otter.ease(1, {
			duration = value.Time.Time_100,
			startingValue = startingValue,
		}))
	end

	if value2 ~= nil then
		data.setDrag(nil)
	end
end

return {
	animate = animate,
	hold = hold,
	useDrag = useDrag,
}