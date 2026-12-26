local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)

local RunService = game:GetService("RunService")

local function withVisibility(list)
	return 1 - (1 - list[1]) * list[2]
end

local function approach(p: number, p2: number, p3: number, dt: number): number -- 2 equivalent calls inferred from this helper
	if p < p2 then
		return math.min(p2, p + dt / p3)
	end
	return math.max(p2, p - dt / p3)
end

local function useStandInSwap(data)
	local userId = data.userId
	local state, setState = React.useBinding(if userId then 0 else 1)
	local state2, setState2 = React.useBinding(0)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		if userId == nil then
			setState(1)
			return nil
		end
		local v = 0
		local v2 = 0
		local elapsed = 0
		local renderSteppedConnection
		renderSteppedConnection = (data.runService or RunService).RenderStepped:Connect(function(dt: number)
			elapsed += dt
			local flag = ref.current == userId
			local flag2 = ref2.current == userId
			local v3 = if not flag and (flag2 or elapsed >= 0.6) then 1 else 0
			local v4 = if flag and v <= 0 then 1 else 0
			if data.isReducedMotion or data.transparency:getValue() >= 1 then
				v = v3
				v2 = if flag then 1 else 0
			else
				v = approach(v, v3, if v3 > v then 0.15 else 0.1, dt) -- inferred equivalent call

				v2 = approach(v2, v4, 0.15, dt) -- inferred equivalent call
			end
			setState(v)
			setState2(v2)
			local v5 = if flag then v <= 0 and v2 >= 1 else flag2 and v >= 1
			if v5 and renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end)
		return function()
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
			ref.current = nil
			ref2.current = nil
		end
	end, { userId })

	return {
		genericTransparency = React.joinBindings({ data.transparency, state }):map(withVisibility),
		bodyShapeTransparency = React.joinBindings({ data.transparency, state2 }):map(withVisibility),
		onBodyShapePlaced = function()
			ref.current = userId
		end,
		onBodyShapeMissing = function()
			ref2.current = userId
		end,
	}
end

return useStandInSwap