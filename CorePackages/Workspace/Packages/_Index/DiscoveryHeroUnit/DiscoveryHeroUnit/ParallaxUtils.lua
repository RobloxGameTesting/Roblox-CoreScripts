local DiscoveryHeroUnit = script:FindFirstAncestor("DiscoveryHeroUnit")

local parent = DiscoveryHeroUnit.Parent
local React = require(parent.React)

local function getNormalizedTopPosition(scrollingFrame, guiObject)
	if guiObject and scrollingFrame then
		local y = scrollingFrame.AbsolutePosition.Y
		local y2 = scrollingFrame.AbsoluteWindowSize.Y
		local y3 = guiObject.AbsolutePosition.Y + scrollingFrame.CanvasPosition.Y - y

		local y4 = y3 - scrollingFrame.CanvasPosition.Y
		if y2 == 0 then
			return nil
		end
		return y4 / y2
	end
	return nil
end

local function useNormalizedVerticalProgress(p, p2)
	local state, setState = React.useBinding(-1)

	React.useEffect(
		function()
			local connections = {}
			if p and p.current and p2.current then
				local current = p2.current
				local current2 = p.current

				local y = current2.AbsolutePosition.Y
				local y2 = current2.AbsoluteWindowSize.Y

				local function calculateOffset() -- 2 equivalent calls inferred from this helper
					return current.AbsolutePosition.Y + current2.CanvasPosition.Y - y
				end

				local offset = calculateOffset() -- inferred equivalent call

				local function updateBinding() -- 1 equivalent call inferred from this helper
					if y2 == 0 then
						return
					end

					local y = offset - current2.CanvasPosition.Y
					setState(y / y2)
				end

				local function updateWindowParams() -- 1 equivalent call inferred from this helper
					y = current2.AbsolutePosition.Y
					y2 = current2.AbsoluteWindowSize.Y
					offset = calculateOffset() -- inferred equivalent call
					updateBinding() -- inferred equivalent call
				end
				updateWindowParams() -- inferred equivalent call

				connections = {
					current2:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateWindowParams),
					current2:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateWindowParams),
					current2:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateWindowParams),
					current2:GetPropertyChangedSignal("CanvasPosition"):Connect(updateBinding),
				}
			end
			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			p2,
			p,
		}
	)
	return state
end

local function customEasing(t, p, p2, p3, p4) -- 2 equivalent calls inferred from this helper
	return (1 - t) ^ 3 * p + 3 * (1 - t) ^ 2 * t * p2 + 3 * (1 - t) * t ^ 2 * p3 + t ^ 3 * p4
end

local function getYPositionOffsetForMotion(value: number, p: number, p2: number, p3: number)
	local clamped = math.clamp(value, -1, 1)
	if clamped >= 0 then
		local customEasing2 = customEasing(clamped, 0, 0.3, 0.6, 1) -- inferred equivalent call
		return p2 * customEasing2 + p3 * (1 - customEasing2)
	end
	local customEasing2 = customEasing(-clamped, 0, 0.3, 0.6, 1) -- inferred equivalent call
	return p * customEasing2 + p3 * (1 - customEasing2)
end

return {
	useNormalizedVerticalProgress = useNormalizedVerticalProgress,
	getYPositionOffsetForMotion = getYPositionOffsetForMotion,
	getNormalizedTopPosition = getNormalizedTopPosition,
}