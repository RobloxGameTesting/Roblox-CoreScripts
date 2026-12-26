local parent = script:FindFirstAncestor("RobloxAppHooks").Parent
local React = require(parent.React)

local userScrollInput = require(script.Parent.userScrollInput)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function useScrollToTargetOnce(data)
	local enabled, ready, scrollTo = data.enabled, data.ready, data.scrollTo
	local scrollingFrameRef, targetRef = data.scrollingFrameRef, data.targetRef
	local isScrollingDirectionX = data.scrollingDirection == Enum.ScrollingDirection.X
	local timeout = data.timeout or 10
	local requestKey = data.requestKey
	local ref = React.useRef(enabled)
	local ref2 = React.useRef(requestKey)

	React.useEffect(function()
		if requestKey ~= ref2.current then
			ref2.current = requestKey
			ref.current = true
		end
		if not enabled then
			ref.current = false
		end
		if not ref.current then
			return nil
		end

		local connections = {}
		local thread
		local function cleanup() -- 1 equivalent call inferred from this helper
			for _, connection in connections do
				connection:Disconnect()
			end
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end
		local function finish() -- 4 equivalent calls inferred from this helper
			ref.current = false
			cleanup() -- inferred equivalent call
		end

		table.insert(
			connections,
			UserInputService.InputBegan:Connect(function(input)
				if userScrollInput.isUserInput(input) then
					finish() -- inferred equivalent call
				end
			end)
		)

		table.insert(
			connections,
			UserInputService.InputChanged:Connect(function(input)
				if userScrollInput.isUserScroll(input) then
					finish() -- inferred equivalent call
				end
			end)
		)

		if ready then
			local function getAxis(vector: Vector2): number -- 6 equivalent calls inferred from this helper
				return if isScrollingDirectionX then vector.X else vector.Y
			end
			thread = task.spawn(function()
				local lastValue, lastAxis, lastAxis2
				local sum = 0
				while sum < timeout do
					sum += RunService.Heartbeat:Wait()
					local current = scrollingFrameRef.current
					local targetRefCurrent = targetRef.current
					if not current or not targetRefCurrent then
						lastValue = nil
						lastAxis = nil
						lastAxis2 = nil
					else
						local sum2 = getAxis(targetRefCurrent.AbsolutePosition) -- inferred equivalent call
							- getAxis(current.AbsolutePosition) -- inferred equivalent call
							+ getAxis(current.CanvasPosition) -- inferred equivalent call
						local axis = getAxis(targetRefCurrent.AbsoluteSize) -- inferred equivalent call
						local axis2 = getAxis(current.AbsoluteCanvasSize) -- inferred equivalent call
						local flag = axis > 0 and getAxis(current.AbsoluteWindowSize) > 0 and axis2 + 1 >= sum2 + axis -- inferred equivalent call

						if flag and sum2 == lastValue and axis == lastAxis and axis2 == lastAxis2 then
							thread = nil
							finish() -- inferred equivalent call
							scrollTo(current, targetRefCurrent)
							return
						end
						if flag then
							lastValue = sum2
							lastAxis = axis
							lastAxis2 = axis2
						else
							lastValue = nil
							lastAxis = nil
							lastAxis2 = nil
						end
					end
				end
				thread = nil
				finish() -- inferred equivalent call
			end)
		end
		return cleanup
	end, { enabled, ready, scrollTo, isScrollingDirectionX, timeout, requestKey })
end

return useScrollToTargetOnce