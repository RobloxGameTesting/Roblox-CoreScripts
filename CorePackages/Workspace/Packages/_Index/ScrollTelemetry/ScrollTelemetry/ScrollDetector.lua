local RunService = game:GetService("RunService")
local ScrollTelemetry = script:FindFirstAncestor("ScrollTelemetry")
local parent = ScrollTelemetry.Parent
local React = require(parent.React)

local FFlagLuaAppScrollDetectorLifecycleHardening = require(parent.SharedFlags).FFlagLuaAppScrollDetectorLifecycleHardening

game:DefineFastInt("ScrollDetectorTimeThresholdMillis", 300_000)
game:DefineFastInt("ScrollDetectorDelayMillis", 250)

local function getDelaySeconds() -- 2 equivalent calls inferred from this helper
	return game:GetFastInt("ScrollDetectorDelayMillis") / 1000
end

local function getThresholdSeconds() -- 2 equivalent calls inferred from this helper
	return game:GetFastInt("ScrollDetectorTimeThresholdMillis") / 1000
end

return function(data)
	local ref = React.useRef(0)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(0)
	local ref6 = React.useRef(0)

	local ref7 = React.useRef(nil)

	local ref8 = React.useRef(data.onScrollStart)
	ref8.current = data.onScrollStart

	local ref9 = React.useRef(data.onScrollSettled)
	ref9.current = data.onScrollSettled

	if FFlagLuaAppScrollDetectorLifecycleHardening then
		local ref10 = React.useRef(data.sendScrollEvent)
		ref10.current = data.sendScrollEvent

		React.useEffect(function()
			local function fn(x: number) -- 5 equivalent calls inferred from this helper
				local currentDifference = ref.current - ref2.current
				if currentDifference == 0 then
					return
				end

				if ref10.current then
					ref10.current(
						currentDifference,
						x - ref5.current,
						ref2.current
					)
				end
			end

			local function fn2()
				if not data.scrollingFrameRef or not data.scrollingFrameRef.current then
					fn(ref6.current) -- inferred equivalent call
					if ref3.current then
						ref3.current:Disconnect()
					end
					ref3.current = nil
					return
				end

				local current
				local now = time()
				local elapsed = now - ref5.current

				if data.scrollingFrameRef and data.scrollingFrameRef.current then
					local scrollingDirection = data.scrollingFrameRef.current.ScrollingDirection
					if scrollingDirection == Enum.ScrollingDirection.Y then
						current = data.scrollingFrameRef.current.CanvasPosition.Y
					else
						current = data.scrollingFrameRef.current.CanvasPosition.X
					end
				end

				local currentDifference = ref.current - ref2.current
				local difference = current - ref.current

				if not ref7.current and difference == 0 then
					ref7.current = ref6.current
				elseif ref7.current and difference ~= 0 then
					ref7.current = nil
				end

				if ref7.current and ref7.current + getDelaySeconds() < now then -- inferred equivalent call
					ref.current = current
					fn(ref7.current) -- inferred equivalent call

					if ref9.current then
						local currentDifference2 = ref.current - ref2.current

						ref9.current(currentDifference2)
					end

					ref2.current = current
					local refCurrent = ref3.current
					if refCurrent then
						refCurrent:Disconnect()
					end
					ref3.current = nil
					return
				elseif
					currentDifference ~= 0
					and difference ~= 0
					and math.sign(currentDifference) ~= math.sign(difference)
				then
					fn(ref6.current) -- inferred equivalent call
					ref2.current = ref.current
					ref5.current = ref6.current
				elseif not ref7.current and getThresholdSeconds() <= elapsed then -- inferred equivalent call
					ref.current = current
					fn(now) -- inferred equivalent call
					ref2.current = current
					ref5.current = now
				end

				ref.current = current
				ref6.current = now
			end

			local function fn3()
				if not ref3.current then
					ref5.current = time()
					ref6.current = ref5.current
					ref2.current = ref.current

					ref7.current = nil

					if ref8.current then
						ref8.current()
					end

					ref3.current = RunService.Stepped:Connect(function()
						fn2()
					end)
				end
			end

			local canvasPositionChangedConnection

			if
				data.scrollingFrameRef
				and data.scrollingFrameRef.current
				and ref4.current ~= data.scrollingFrameRef.current
			then
				local scrollingDirection = data.scrollingFrameRef.current.ScrollingDirection
				if scrollingDirection == Enum.ScrollingDirection.Y then
					ref.current = data.scrollingFrameRef.current.CanvasPosition.Y
				else
					ref.current = data.scrollingFrameRef.current.CanvasPosition.X
				end
				canvasPositionChangedConnection = data.scrollingFrameRef.current:GetPropertyChangedSignal("CanvasPosition")
					:Connect(function()
						fn3()
					end)

				ref4.current = data.scrollingFrameRef.current
			end

			return function()
				if ref3.current then
					fn(ref6.current) -- inferred equivalent call
					ref3.current:Disconnect()

					if ref9.current then
						local currentDifference = ref.current - ref2.current
						ref9.current(currentDifference)
					end
				end
				ref3.current = nil

				if canvasPositionChangedConnection then
					canvasPositionChangedConnection:Disconnect()
				end
				canvasPositionChangedConnection = nil

				if not data.scrollingFrameRef or not data.scrollingFrameRef.current then
					ref4.current = nil
				end
			end
		end, { data.scrollingFrameRef })
	else
		local function fn(x: number) -- 5 equivalent calls inferred from this helper
			local currentDifference = ref.current - ref2.current
			if currentDifference == 0 then
				return
			end

			if data.sendScrollEvent then
				data.sendScrollEvent(currentDifference, x - ref5.current, ref2.current)
			end
		end

		local function fn2()
			if not data.scrollingFrameRef or not data.scrollingFrameRef.current then
				fn(ref6.current) -- inferred equivalent call
				if ref3.current then
					ref3.current:Disconnect()
				end
				ref3.current = nil
				return
			end

			local current
			local now = time()
			local elapsed = now - ref5.current

			if data.scrollingFrameRef and data.scrollingFrameRef.current then
				local scrollingDirection = data.scrollingFrameRef.current.ScrollingDirection
				if scrollingDirection == Enum.ScrollingDirection.Y then
					current = data.scrollingFrameRef.current.CanvasPosition.Y
				else
					current = data.scrollingFrameRef.current.CanvasPosition.X
				end
			end

			local currentDifference = ref.current - ref2.current
			local difference = current - ref.current

			if not ref7.current and difference == 0 then
				ref7.current = ref6.current
			elseif ref7.current and difference ~= 0 then
				ref7.current = nil
			end

			if ref7.current and ref7.current + getDelaySeconds() < now then -- inferred equivalent call
				ref.current = current
				fn(ref7.current) -- inferred equivalent call

				if ref9.current then
					local currentDifference2 = ref.current - ref2.current

					ref9.current(currentDifference2)
				end

				ref2.current = current
				local refCurrent = ref3.current
				if refCurrent then
					refCurrent:Disconnect()
				end
				ref3.current = nil
				return
			elseif
				currentDifference ~= 0
				and difference ~= 0
				and math.sign(currentDifference) ~= math.sign(difference)
			then
				fn(ref6.current) -- inferred equivalent call
				ref2.current = ref.current
				ref5.current = ref6.current
			elseif not ref7.current and getThresholdSeconds() <= elapsed then -- inferred equivalent call
				ref.current = current
				fn(now) -- inferred equivalent call
				ref2.current = current
				ref5.current = now
			end

			ref.current = current
			ref6.current = now
		end

		local function fn3()
			if not ref3.current then
				ref5.current = time()
				ref6.current = ref5.current
				ref2.current = ref.current

				ref7.current = nil

				if ref8.current then
					ref8.current()
				end

				ref3.current = RunService.Stepped:Connect(function()
					fn2()
				end)
			end
		end

		React.useEffect(function()
			local canvasPositionChangedConnection

			if
				data.scrollingFrameRef
				and data.scrollingFrameRef.current
				and ref4.current ~= data.scrollingFrameRef.current
			then
				local scrollingDirection = data.scrollingFrameRef.current.ScrollingDirection
				if scrollingDirection == Enum.ScrollingDirection.Y then
					ref.current = data.scrollingFrameRef.current.CanvasPosition.Y
				else
					ref.current = data.scrollingFrameRef.current.CanvasPosition.X
				end
				canvasPositionChangedConnection = data.scrollingFrameRef.current:GetPropertyChangedSignal("CanvasPosition")
					:Connect(function()
						fn3()
					end)

				ref4.current = data.scrollingFrameRef.current
			end

			return function()
				if ref3.current then
					fn(ref6.current) -- inferred equivalent call
					ref3.current:Disconnect()

					if ref9.current then
						local currentDifference = ref.current - ref2.current
						ref9.current(currentDifference)
					end
				end
				ref3.current = nil

				if canvasPositionChangedConnection then
					canvasPositionChangedConnection:Disconnect()
				end
				canvasPositionChangedConnection = nil

				if not data.scrollingFrameRef or not data.scrollingFrameRef.current then
					ref4.current = nil
				end
			end
		end, { data.scrollingFrameRef })
	end

	return nil
end