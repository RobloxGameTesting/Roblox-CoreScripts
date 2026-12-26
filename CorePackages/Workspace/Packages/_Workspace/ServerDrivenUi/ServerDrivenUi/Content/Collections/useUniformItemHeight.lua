local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)

local function useUniformItemHeight(flag: boolean)
	local ref = React.useRef({})
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(0)

	local state, setState = React.useState(nil)
	local state2, setState2 = React.useBinding(nil)

	local callback = React.useCallback(function(key: number, guiObject)
		if not flag then
			return
		end

		local x = guiObject.AbsoluteSize.X
		local y = guiObject.AbsoluteSize.Y

		if ref3.current > 0 and math.abs(x - ref3.current) > 1 then
			ref3.current = x
			ref.current = {}
			setState(nil)
			setState2(nil)
			return
		end
		ref3.current = x

		if y <= 0 or ref.current[key] == y then
			return
		end
		ref.current[key] = y

		if not ref2.current then
			ref2.current = true
			task.defer(function()
				ref2.current = false
				local maxValue = 0
				for _, value in ref.current do
					maxValue = math.max(maxValue, value)
				end
				if maxValue > 0 then
					setState2(maxValue)
					setState(maxValue)
				end
			end)
		end
	end, { flag })

	return {
		measuredMaxHeight = if flag then state else nil,
		measuredMaxHeightBinding = if flag then state2 else nil,
		onItemSizeChanged = if flag then callback else nil,
	}
end

return useUniformItemHeight