local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local React = require(parent.React)

local function fill(items, p: number) -- 4 equivalent calls inferred from this helper
	local result = {}
	for _, item in items do
		result[item] = p
	end
	return result
end

local function useRevealProgress(data)
	local runService = data.runService or RunService
	local isShown = data.isShown
	local isInstant = data.isInstant == true
	local staggerSeconds = data.staggerSeconds or 0
	local text = table.concat(data.ids, "\0")

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = fill(data.ids, if isShown and isInstant then 1 else 0) -- inferred equivalent call
	end
	local progress, setProgress = React.useBinding(ref.current)
	local settled, setSettled = React.useState(function()
		if not isShown then
			return fill(data.ids, 0) -- inferred equivalent call
		elseif isInstant then
			return fill(data.ids, 1) -- inferred equivalent call
		end
		return {}
	end)

	React.useEffect(function()
		local parts = if text == "" then {} else string.split(text, "\0")
		local v = if isShown then 1 else 0
		local current = ref.current
		local current2 = {}
		local byId = {}
		local list = {}
		for i, id in parts do
			local from = current[id] or 0
			if isInstant or from == v then
				current2[id] = v
				byId[id] = v
			else
				current2[id] = from

				table.insert(list, {
					id = id,
					from = from,
					delay = if isShown then (i - 1) * staggerSeconds else 0,
					duration = math.abs(v - from) * (isShown and 0.18 or 0.12),
				})
			end
		end
		ref.current = current2
		setProgress(current2)
		setSettled(byId)
		if #list == 0 then
			return nil
		end

		local elapsed = 0
		local renderSteppedConnection
		renderSteppedConnection = runService.RenderStepped:Connect(function(dt: number)
			elapsed += dt
			local clone = table.clone(ref.current)
			local renderStepped = true
			for _, item in list do
				local clamped = math.clamp((elapsed - item.delay) / item.duration, 0, 1)
				if clamped < 1 then
					renderStepped = false
				end
				local value = TweenService:GetValue(clamped, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
				clone[item.id] = item.from + (v - item.from) * value
			end
			ref.current = clone
			setProgress(clone)
			if renderStepped then
				renderSteppedConnection:Disconnect()
				setSettled(fill(parts, v)) -- inferred equivalent call
			end
		end)
		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { text, isShown, isInstant, staggerSeconds, runService })

	return {
		progress = progress,
		settled = settled,
	}
end

return useRevealProgress