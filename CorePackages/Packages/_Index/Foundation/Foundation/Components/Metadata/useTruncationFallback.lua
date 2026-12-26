local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Services = require(Foundation.Utility.Wrappers.Services)
local Types = require(Foundation.Components.Types)
local getTextBoundsAsync = require(Foundation.Utility.getTextBoundsAsync)
local normalizeFontFace = require(Foundation.Utility.normalizeFontFace)
local RunService = Services.RunService

local minWidths = {}

local function useTruncationFallback(key: string, p: number, p2)
	local state, setState = React.useState({ key = key, level = 0 })
	local level = if state.key == key then state.level else 0
	local clamped = math.max(p - 1, 0)
	local text = `{p2.Font}|{p2.FontSize}`
	local minWidth = minWidths[text] or 0
	local ref = React.useRef({})
	local ref2 = React.useRef({})

	React.useEffect(function()
		return function()
			for _, connection in ref.current do
				connection:Disconnect()
			end
			table.clear(ref.current)
			table.clear(ref2.current)
		end
	end, { key })

	local current = React.useCallback(function(p: number, p3: number, flag: boolean)
		local flag2 = not flag and p3 <= minWidth + 1
		local level2 = level
		if p == level and level < clamped and flag2 then
			level2 = level + 1
		elseif p == level - 1 and p3 > minWidth + 4 then
			level2 = level - 1
		end
		if level2 > level and minWidths[text] == nil then
			local fontFace = normalizeFontFace(p2.Font)
			local textBoundsAsync
			if typeof(fontFace) == "Font" then
				textBoundsAsync = getTextBoundsAsync("…", fontFace, p2.FontSize or 0)
			end

			if textBoundsAsync and textBoundsAsync.X > 0 then
				minWidths[text] = math.ceil(textBoundsAsync.X)
			end
		end
		if level2 ~= level then
			setState({ key = key, level = level2 })
		end
	end, { key, level, clamped, minWidth, text, p2 })

	local ref3 = React.useRef(current)
	ref3.current = current

	local onSizeChanged = React.useCallback(function(key: number, data)
		ref2.current[key] = data
		if ref.current[key] then
			return
		end
		local count = 0
		local function check()
			count += 1
			local x = data.AbsoluteSize.X
			if data.TextBounds.X > x + 1 and count < 10 then
				ref.current[key] = RunService.Heartbeat:Once(check)
				return
			end
			ref.current[key] = nil
			ref3.current(key, x, data.TextFits)
		end
		ref.current[key] = RunService.Heartbeat:Once(check)
	end, {})

	React.useEffect(function()
		for _, v in { level - 1, level } do
			local entry = ref2.current[v]
			if entry and entry.Parent then
				onSizeChanged(v, entry)
			end
		end
	end, { level, key, minWidth, onSizeChanged })

	local getShrinkRatio = React.useCallback(function(x: number)
		return if x <= level then 1000 ^ (level - x) else nil
	end, { level })

	local isPinned = React.useCallback(function(x: number)
		return x < level
	end, { level })

	local isDeciding = React.useCallback(function(p: number)
		return p == level or p == level - 1
	end, { level })

	return {
		minWidth = minWidth,
		getShrinkRatio = getShrinkRatio,
		isPinned = isPinned,
		isDeciding = isDeciding,
		onSizeChanged = onSizeChanged,
	}
end

return useTruncationFallback