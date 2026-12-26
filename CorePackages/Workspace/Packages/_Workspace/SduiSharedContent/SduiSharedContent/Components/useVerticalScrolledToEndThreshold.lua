local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)

local defineFastFlag = game:DefineFastFlag("SduiFeedCacheScrollExtents", false)

local function useVerticalScrolledToEndThreshold(p, p2: number?, current)
	local ref = React.useRef(false)
	local ref2 = React.useRef(current)
	ref2.current = current
	if current == nil then
		p2 = nil
	end

	React.useEffect(
		function()
			if p2 == nil or p.current == nil then
				return nil
			end

			local connections = {}
			local current = p.current

			local fn

			if defineFastFlag then
				local y = current.AbsoluteCanvasSize.Y
				local y2 = current.AbsoluteWindowSize.Y

				local function refreshSizes() -- 1 equivalent call inferred from this helper
					y = current.AbsoluteCanvasSize.Y
					y2 = current.AbsoluteWindowSize.Y
				end

				local function evaluateThreshold() -- 1 equivalent call inferred from this helper
					local difference = y - y2 - p2
					local y3 = current.CanvasPosition.Y
					if difference > y3 and ref.current then
						ref.current = false
					elseif difference < y3 and not ref.current then
						ref.current = true
						if ref2.current then
							ref2.current()
						end
					end
				end

				local function refreshSizesAndEvaluate()
					refreshSizes() -- inferred equivalent call
					evaluateThreshold() -- inferred equivalent call
				end
				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refreshSizesAndEvaluate)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(refreshSizesAndEvaluate)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("CanvasPosition"):Connect(evaluateThreshold)
				)

				fn = refreshSizesAndEvaluate
			else
				local function checkThreshold()
					local y = current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y - p2
					local y2 = current.CanvasPosition.Y
					if y > y2 and ref.current then
						ref.current = false
					elseif y < y2 and not ref.current then
						ref.current = true
						if ref2.current then
							ref2.current()
						end
					end
				end
				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(checkThreshold)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(checkThreshold)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("CanvasPosition"):Connect(checkThreshold)
				)

				fn = checkThreshold
			end

			local flag = false
			task.defer(function()
				if not flag then
					fn()
				end
			end)

			return function()
				flag = true
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			p,
			p2,
		}
	)
end

return useVerticalScrolledToEndThreshold