local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local uiScale = require(RecycledInlineLayout.Utils.uiScale)
local useReportedSize = require(RecycledInlineLayout.Hooks.useReportedSize)

local function offsetSize(guiObject): Vector2? -- 1 equivalent call inferred from this helper
	local result = uiScale(guiObject)
	if result == 0 then
		return nil
	end
	local vector = guiObject.AbsoluteSize / result
	return Vector2.new(math.round(vector.X * 100) / 100, math.round(vector.Y * 100) / 100)
end

local function useReportedFrameSize()
	local result = React.useState(function()
		local signal, setSize = Signals.createSignal(nil)
		return { size = signal, setSize = setSize }
	end)
	useReportedSize(result.size)
	return React.useCallback(function(guiObject)
		local size = offsetSize(guiObject) -- inferred equivalent call
		if size ~= nil then
			result.setSize(size)
		end
	end, { result })
end

return useReportedFrameSize