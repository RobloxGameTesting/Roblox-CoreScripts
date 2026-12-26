local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local SheetShimTypes = require(script.Parent.SheetShimTypes)
local getSheetStructure = require(script.Parent.getSheetStructure)
local readSheetContentInsets = require(script.Parent.readSheetContentInsets)

local RunService = game:GetService("RunService")

local options = table.freeze({
	bottom = 0,
	right = 0,
})

local function useSheetContentInsets(p, current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)

	local callback = React.useCallback(function(current)
		local refCurrent = ref2.current
		if refCurrent ~= nil and refCurrent.bottom == current.bottom and refCurrent.right == current.right then
			return
		end
		ref2.current = current

		if ref.current ~= nil then
			ref.current(current)
		end
	end, {})

	local flag = current ~= nil
	React.useLayoutEffect(function()
		if p == nil or not flag then
			return nil
		end
		ref3.current = false

		local function sample() -- 1 equivalent call inferred from this helper
			if not ref3.current then
				callback(readSheetContentInsets(p))
			end
		end
		sample() -- inferred equivalent call

		local position
		if p.scroller ~= nil then
			position = p.scroller:GetPropertyChangedSignal("CanvasPosition")
		else
			position = p.sheet:GetPropertyChangedSignal("Position")
		end
		local connections = {
			position:Connect(sample),
			RunService.RenderStepped:Connect(sample),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			callback(options)
		end
	end, { p, flag, callback })

	return React.useCallback(function()
		ref3.current = true
		callback(options)
	end, { callback })
end

return useSheetContentInsets